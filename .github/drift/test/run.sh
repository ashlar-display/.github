#!/usr/bin/env bash
# Tests changes.jq and settings.sh against the fixtures here, without network or token.
#   .github/drift/test/run.sh
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
drift=$(dirname "$here")
failed=0

expect() { # name, expected exit status, actual exit status, expected-output file, actual output
  if [ "$2" != "$3" ] || ! diff -u "$4" <(if [ -n "$5" ]; then printf '%s\n' "$5"; fi); then
    echo "FAIL $1 (exit $3, expected $2)"
    failed=1
  else
    echo "ok   $1"
  fi
}

out=$(jq -r -f "$drift/changes.jq" "$here/plan.json")
expect "changes.jq: drops the App's blind spots and no-ops" 0 0 "$here/changes.expected" "$out"

export PATH="$here/bin:$PATH" CRATES_IO_DELAY=0 CURL_STUB_DIR="$here/crates.io/clean" GH_STUB_CONTENTS="$here/contents/clean"

status=0
out=$(GH_STUB_RESPONSE="$here/clean.response.json" GH_STUB_PVR="$here/pvr.clean.json" "$drift/settings.sh" <"$here/expected.json") || status=$?
expect "settings.sh: no differences" 0 "$status" /dev/null "$out"

status=0
out=$(GH_STUB_RESPONSE="$here/drift.response.json" GH_STUB_PVR="$here/pvr.drift.json" CURL_STUB_DIR="$here/crates.io/drift" GH_STUB_CONTENTS="$here/contents/drift" "$drift/settings.sh" <"$here/expected.json") || status=$?
expect "settings.sh: every kind of difference, and a listing page it cannot read" 2 "$status" "$here/drift.expected" "$out"

status=0
out=$(GH_STUB_RESPONSE="$here/clean.response.json" GH_STUB_PVR="$here/pvr.drift.json" "$drift/settings.sh" <"$here/expected.json") || status=$?
expect "settings.sh: a setting it cannot read, next to a difference" 2 "$status" "$here/unreadable.expected" "$out"

status=0
out=$(GH_STUB_RESPONSE="$here/clean.response.json" GH_STUB_PVR="$here/pvr.clean.json" CURL_STUB_STATUS=503 "$drift/settings.sh" <"$here/expected.json") || status=$?
expect "settings.sh: crates.io unavailable" 2 "$status" "$here/crates-unavailable.expected" "$out"

status=0
out=$(GH_STUB_RESPONSE="" "$drift/settings.sh" <"$here/expected.json") || status=$?
expect "settings.sh: the query fails" 2 "$status" <(echo "Settings check: the GraphQL query failed: gh: Bad credentials (HTTP 401) ") "$out"

status=0
out=$("$drift/settings.sh" </dev/null) || status=$?
expect "settings.sh: no expected settings" 2 "$status" <(echo "Settings check: no expected settings on stdin (tf/org's settings_check output).") "$out"

exit "$failed"
