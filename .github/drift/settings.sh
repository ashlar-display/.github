#!/usr/bin/env bash
# Compares what the GitHub provider cannot check with a read-only App with tf/org's
# `settings_check` output: merge settings, each ruleset's number of bypass actors, rulesets
# created outside tf/org, repositories tf/org does not declare, and the settings set by
# hand (the pull request rule's extra approval for unattributed changes, private
# vulnerability reporting, each crate's trusted publishing on crates.io, each crate's
# listing on the website and in the organization profile), and the files each repository
# relies on. One GraphQL query, plus one REST call per repository for private
# vulnerability reporting, which GraphQL does not have, one crates.io request per crate,
# one request per listing page, and one per expected file. Reads the expected values on
# stdin; prints one line per difference, and one line starting "Settings check:" for
# anything it could not read.
#
#   tofu -chdir=tf/org output -json settings_check | .github/drift/settings.sh
#   jq '.planned_values.outputs.settings_check.value' plan.json | .github/drift/settings.sh
#
# Authenticates through gh: GH_TOKEN if set, otherwise gh's own login.
# Exit status: 0 no differences, 1 differences, 2 something could not be checked.
set -euo pipefail

# Differences and unreadable settings are collected as the phases run and printed at the
# end. Should the script stop anywhere else (set -e), the trap prints what was collected
# and says where it stopped, so a crash cannot look like a clean run.
problems=""
unchecked=""
reported=0
stopped_at=""
err=$(mktemp)
body=$(mktemp)
on_exit() {
  local status=$?
  rm -f -- "$err" "$body"
  if [ "$reported" = 0 ]; then
    if [ -n "$problems" ]; then echo "$problems"; fi
    if [ -n "$unchecked" ]; then echo "$unchecked"; fi
    echo "Settings check: settings.sh stopped at line ${stopped_at:-?} (exit $status); the rest was not checked."
    exit 2
  fi
}
trap on_exit EXIT
trap 'stopped_at=$LINENO' ERR

expected=$(cat)
if ! jq -e '.owner and (.repositories | type == "object" and length > 0)' >/dev/null 2>&1 <<<"$expected"; then
  echo "Settings check: no expected settings on stdin (tf/org's settings_check output)."
  reported=1
  exit 2
fi
owner=$(jq -r .owner <<<"$expected")

# One aliased field per repository (r0, r1, ...), in sorted name order.
query=$(jq -r '
  (.repositories | keys) as $names
  | ([.repositories[].settings | keys[]] | unique | join(" ")) as $fields
  | .owner as $owner
  | "query { "
    + ([$names | to_entries[]
        | "r\(.key): repository(owner: \($owner | tojson), name: \(.value | tojson)) { \($fields) rulesets(first: 100) { nodes { name bypassActors { totalCount } rules(first: 50) { nodes { type parameters { ... on PullRequestParameters { requireExtraApprovalForUnattributedChanges } } } } } } }"]
       | join(" "))
    + " org: organization(login: \($owner | tojson)) { repositories(first: 100) { totalCount nodes { name } } }"
    + " }"' <<<"$expected")

# gh fails on any GraphQL error, but a repository that does not exist is one error next to
# the others' data: that is a difference (reported below), not a failed check.
response=$(gh api graphql -f query="$query" 2>"$err") || true
if ! jq -e '.data | type == "object"' >/dev/null 2>&1 <<<"$response"; then
  echo "Settings check: the GraphQL query failed: $(tr '\n' ' ' <"$err")"
  reported=1
  exit 2
fi

# The expected repositories, each with what GraphQL returned for it (null: not found).
paired=$(jq -c --argjson expected "$expected" '
  .data as $data
  | [$expected.repositories | to_entries | sort_by(.key) | to_entries[]
     | {name: .value.key, want: .value.value, got: $data["r\(.key)"]}]' <<<"$response")

problems=$(jq -r '
  .[] | .name as $name | .want as $want | .got as $got
  | if $got == null then
      "\($name): repository not found"
    else
      ( $want.settings | to_entries[]
        | select($got[.key] != .value)
        | "\($name): \(.key) is \($got[.key] | tojson), expected \(.value | tojson)" ),
      ( $want.rulesets | to_entries[] | .key as $rname | .value as $rwant
        | ([$got.rulesets.nodes[]? | select(.name == $rname)] | first) as $live
        | if $live == null then
            "\($name): ruleset \"\($rname)\" not found"
          else
            ( select($live.bypassActors.totalCount != $rwant.bypass_actors)
              | "\($name): \"\($rname)\" has \($live.bypassActors.totalCount) bypass actors, expected \($rwant.bypass_actors)" ),
            ( select($rwant.extra_approval_for_unattributed != null)
              | ([$live.rules.nodes[]? | select(.type == "PULL_REQUEST")
                  | .parameters.requireExtraApprovalForUnattributedChanges] | first) as $flag
              | select($flag != $rwant.extra_approval_for_unattributed)
              | "\($name): \"\($rname)\" extra approval for unattributed changes is \($flag | tojson), expected \($rwant.extra_approval_for_unattributed)" )
          end ),
      ( $got.rulesets.nodes[]?.name
        | select(. as $n | $want.rulesets | has($n) | not)
        | "\($name): ruleset \"\(.)\" is not in tf/org" )
    end' <<<"$paired")

# Repositories in the organization that tf/org neither manages nor leaves out on purpose,
# and exceptions for repositories that no longer exist.
if ! org=$(jq -ce '.data.org.repositories | select(.nodes | type == "array")' <<<"$response"); then
  unchecked+="${unchecked:+$'\n'}Settings check: could not list the organization's repositories"
else
  if [ "$(jq '.totalCount > (.nodes | length)' <<<"$org")" = true ]; then
    unchecked+="${unchecked:+$'\n'}Settings check: the organization has more than 100 repositories; only the first 100 were compared"
  fi
  unmanaged=$(jq -r --argjson expected "$expected" '
    [.nodes[].name] as $live
    | ( $live[] | select(. as $n | ($expected.repositories | has($n)) or ($expected.unmanaged // {} | has($n)) | not)
        | "\(.): in the organization but not in tf/org (add it to the repository map, or to unmanaged_repositories with a reason)" ),
      ( $expected.unmanaged // {} | keys[] | select(. as $n | $live | index($n) | not)
        | "\(.): listed in unmanaged_repositories but not in the organization" )' <<<"$org")
  if [ -n "$unmanaged" ]; then
    problems+="${problems:+$'\n'}$unmanaged"
  fi
fi

# Private vulnerability reporting: REST only, for the repositories that exist.
while IFS=$'\t' read -r name want; do
  if got=$(gh api "repos/$owner/$name/private-vulnerability-reporting" --jq .enabled 2>"$err"); then
    if [ "$got" != "$want" ]; then
      problems+="${problems:+$'\n'}$name: private vulnerability reporting is $got, expected $want"
    fi
  else
    unchecked+="${unchecked:+$'\n'}Settings check: could not read $name's private vulnerability reporting: $(tr '\n' ' ' <"$err")"
  fi
done < <(jq -r '.[] | select(.got != null and .want.private_vulnerability_reporting != null)
  | [.name, (.want.private_vulnerability_reporting | tostring)] | @tsv' <<<"$paired")

# Trusted publishing on crates.io. Its publisher configuration needs a crates.io token, so
# this reads what is public, in one request per crate: "trusted publishing only", and
# which repository published the latest release (the newest version not yanked). A crate's
# first version is published with a token, as trusted publishing can only be set up for a
# crate that exists on crates.io, so a first and only version without trusted publishing
# is expected. crates.io asks clients to name
# themselves and to send at most one request a second.
user_agent="ashlar-display settings check (https://github.com/ashlar-display/.github)"
delay=${CRATES_IO_DELAY:-1}
crates_io() { # path: the body goes to $body; fails unless HTTP 200, the reason in $status
  sleep "$delay"
  if ! status=$(curl -sS --max-time 20 --retry 2 --retry-delay 2 -A "$user_agent" \
    -o "$body" -w '%{http_code}' "https://crates.io/api/v1/$1" 2>"$err"); then
    status="curl: $(tr '\n' ' ' <"$err")"
    return 1
  fi
  [ "$status" = 200 ]
}
while IFS=$'\t' read -r name trustpub_only repository; do
  if ! crates_io "crates/$name"; then
    if [ "$status" = 404 ]; then
      problems+="${problems:+$'\n'}$name: not on crates.io yet (trusted publishing not checked)"
    else
      unchecked+="${unchecked:+$'\n'}Settings check: could not read $name on crates.io: $status"
    fi
    continue
  fi
  # trustpub_only|number of versions|latest release|its publishing repository, one line
  # ("|" keeps empty fields, where tab would not); fails on a response without these,
  # which is then not checked.
  if ! crate=$(jq -er '
      [ (.crate.trustpub_only | if type == "boolean" then tostring else error("trustpub_only") end),
        (.crate.num_versions | if type == "number" then tostring else error("num_versions") end),
        (.versions | if type == "array" then . else error("versions") end
          | map(select(.yanked | not)) | sort_by(.created_at) | last
          | if . == null then "", "" else .num, (.trustpub_data.repository // "") end) ]
      | join("|")
    ' <"$body" 2>"$err"); then
    # The field named by error() above, or a body that is not JSON at all; jq's own
    # wording is left out, it changes between releases.
    if field=$(sed -nE 's/^jq: error \(at <stdin>:[0-9]+\): ([a-z_]+)$/\1/p' "$err") && [ -n "$field" ]; then
      reason="no valid $field"
    else
      reason="not JSON"
    fi
    unchecked+="${unchecked:+$'\n'}Settings check: could not read $name on crates.io: unexpected response ($reason)"
    continue
  fi
  IFS='|' read -r got versions latest published_from <<<"$crate"
  if [ "$got" != "$trustpub_only" ]; then
    problems+="${problems:+$'\n'}$name: trusted publishing only is $got on crates.io, expected $trustpub_only"
  fi
  if [ -z "$latest" ]; then
    problems+="${problems:+$'\n'}$name: every version is yanked on crates.io"
  elif [ -z "$published_from" ]; then
    if [ "$versions" -gt 1 ]; then
      problems+="${problems:+$'\n'}$name: $latest was not published through trusted publishing"
    fi
  elif [ "$published_from" != "$repository" ]; then
    problems+="${problems:+$'\n'}$name: $latest was published from $published_from, expected $repository"
  fi
done < <(jq -r '.[] | select(.want.crates_io != null)
  | [.name, (.want.crates_io.trustpub_only | tostring), .want.crates_io.repository] | @tsv' <<<"$paired")

# Every crate is listed, as a link to its repository, on each page in `listings`.
while IFS=$'\t' read -r repository path; do
  if ! gh api -H "Accept: application/vnd.github.raw" "repos/$owner/$repository/contents/$path" >"$body" 2>"$err"; then
    unchecked+="${unchecked:+$'\n'}Settings check: could not read $repository/$path: $(tr '\n' ' ' <"$err")"
    continue
  fi
  while read -r name; do
    if ! grep -qF "](https://github.com/$owner/$name)" "$body"; then
      problems+="${problems:+$'\n'}$name: not listed in $repository/$path"
    fi
  done < <(jq -r '.[] | select(.want.crates_io != null) | .name' <<<"$paired")
done < <(jq -r '.listings // {} | to_entries[] | [.key, .value] | @tsv' <<<"$expected")

# The files each repository relies on, for the repositories that exist: read from their
# branch (the default one when ref is null) and, with a pattern, holding a line that matches
# it. Fields are separated by the unit separator: `read` would merge two tabs, and ref and
# pattern can be empty.
sep=$'\x1f'
while IFS="$sep" read -r name path ref pattern requires; do
  url="repos/$owner/$name/contents/$path"
  where="$path"
  if [ -n "$ref" ]; then
    url+="?ref=$ref"
    where+=" on $ref"
  fi
  if ! gh api -H "Accept: application/vnd.github.raw" "$url" >"$body" 2>"$err"; then
    if grep -q '(HTTP 404)' "$err"; then
      problems+="${problems:+$'\n'}$name: no $where"
    else
      unchecked+="${unchecked:+$'\n'}Settings check: could not read $name/$where: $(tr '\n' ' ' <"$err")"
    fi
    continue
  fi
  if [ -n "$pattern" ] && ! grep -qE -- "$pattern" "$body"; then
    problems+="${problems:+$'\n'}$name: $where does not ${requires:-match $pattern}"
  fi
done < <(jq -r --arg sep "$sep" '.[] | select(.got != null) | .name as $name
  | .want.files // {} | to_entries[]
  | [$name, .key, (.value.ref // ""), (.value.pattern // ""), (.value.requires // "")] | join($sep)' <<<"$paired")

reported=1
if [ -n "$problems" ]; then
  echo "$problems"
fi
if [ -n "$unchecked" ]; then
  echo "$unchecked"
  exit 2
fi
if [ -n "$problems" ]; then
  exit 1
fi
