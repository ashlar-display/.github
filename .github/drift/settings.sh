#!/usr/bin/env bash
# Compares the settings the GitHub provider cannot read with a read-only App (merge
# settings, each ruleset's number of bypass actors, rulesets created outside tf/org) with
# tf/org's `settings_check` output, through one GraphQL query. Reads the expected values
# on stdin; prints one line per difference.
#
#   tofu -chdir=tf/org output -json settings_check | .github/drift/settings.sh
#   jq '.planned_values.outputs.settings_check.value' plan.json | .github/drift/settings.sh
#
# Authenticates through gh: GH_TOKEN if set, otherwise gh's own login.
# Exit status: 0 no differences, 1 differences, 2 the check could not run.
set -euo pipefail

expected=$(cat)
if ! jq -e '.owner and (.repositories | type == "object" and length > 0)' >/dev/null 2>&1 <<<"$expected"; then
  echo "Settings check: no expected settings on stdin (tf/org's settings_check output)."
  exit 2
fi

# One aliased field per repository (r0, r1, ...), in sorted name order.
query=$(jq -r '
  (.repositories | keys) as $names
  | ([.repositories[].settings | keys[]] | unique | join(" ")) as $fields
  | .owner as $owner
  | "query { "
    + ([$names | to_entries[]
        | "r\(.key): repository(owner: \($owner | tojson), name: \(.value | tojson)) { \($fields) rulesets(first: 100) { nodes { name bypassActors { totalCount } } } }"]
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

problems=$(jq -r --argjson expected "$expected" '
  .data as $data
  | $expected.repositories | to_entries | sort_by(.key) | to_entries[]
  | .key as $i | .value.key as $name | .value.value as $want
  | $data["r\($i)"] as $got
  | if $got == null then
      "\($name): repository not found"
    else
      ( $want.settings | to_entries[]
        | select($got[.key] != .value)
        | "\($name): \(.key) is \($got[.key] | tojson), expected \(.value | tojson)" ),
      ( $want.rulesets | to_entries[] | . as $r
        | ([$got.rulesets.nodes[]? | select(.name == $r.key) | .bypassActors.totalCount] | first) as $n
        | select($n != $r.value)
        | if $n == null then "\($name): ruleset \"\($r.key)\" not found"
          else "\($name): \"\($r.key)\" has \($n) bypass actors, expected \($r.value)" end ),
      ( $got.rulesets.nodes[]?.name
        | select(. as $n | $want.rulesets | has($n) | not)
        | "\($name): ruleset \"\(.)\" is not in tf/org" )
    end' <<<"$response")

if [ -n "$problems" ]; then
  echo "$problems"
  exit 1
fi
