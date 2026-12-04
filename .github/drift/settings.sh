#!/usr/bin/env bash
# Compares what the GitHub provider cannot check with a read-only App with tf/org's
# `settings_check` output: merge settings, each ruleset's number of bypass actors, rulesets
# created outside tf/org, and the settings set by hand (the pull request rule's extra
# approval for unattributed changes, private vulnerability reporting). One GraphQL query,
# plus one REST call per repository for private vulnerability reporting, which GraphQL
# does not have. Reads the expected values on stdin; prints one line per difference, and
# one line starting "Settings check:" for anything it could not read.
#
#   tofu -chdir=tf/org output -json settings_check | .github/drift/settings.sh
#   jq '.planned_values.outputs.settings_check.value' plan.json | .github/drift/settings.sh
#
# Authenticates through gh: GH_TOKEN if set, otherwise gh's own login.
# Exit status: 0 no differences, 1 differences, 2 something could not be checked.
set -euo pipefail

expected=$(cat)
if ! jq -e '.owner and (.repositories | type == "object" and length > 0)' >/dev/null 2>&1 <<<"$expected"; then
  echo "Settings check: no expected settings on stdin (tf/org's settings_check output)."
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
    + " }"' <<<"$expected")

err=$(mktemp)
trap 'rm -f -- "$err"' EXIT
# gh fails on any GraphQL error, but a repository that does not exist is one error next to
# the others' data: that is a difference (reported below), not a failed check.
response=$(gh api graphql -f query="$query" 2>"$err") || true
if ! jq -e '.data | type == "object"' >/dev/null 2>&1 <<<"$response"; then
  echo "Settings check: the GraphQL query failed: $(tr '\n' ' ' <"$err")"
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

# Private vulnerability reporting: REST only, for the repositories that exist.
unchecked=""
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
