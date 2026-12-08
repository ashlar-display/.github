#!/usr/bin/env bash
# Applies tf/org with the everyday AWS profile (state access only) and gh's token. tofu
# shows the plan and asks before changing anything. Arguments go to `tofu apply`:
#   tf/org/apply.sh
#   tf/org/apply.sh -target='module.crate["piaf"]'
set -euo pipefail
cd "$(dirname "$0")"

# Keys in the environment would win over the profile, whichever identity they belong to.
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
export AWS_PROFILE=ashlar
if ! identity=$(aws sts get-caller-identity 2>&1); then
  echo "Cannot use AWS profile $AWS_PROFILE (expired? aws login --profile $AWS_PROFILE):" >&2
  echo "$identity" >&2
  exit 1
fi

TF_VAR_github_token=$(gh auth token)
export TF_VAR_github_token

tofu apply "$@"
