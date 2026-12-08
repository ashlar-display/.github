#!/usr/bin/env bash
# Applies tf/org with the everyday AWS profile (state access only) and gh's token. tofu
# shows the plan and asks before changing anything. Arguments go to `tofu apply`:
#   tf/org/apply.sh
#   tf/org/apply.sh -target='module.crate["piaf"]'
set -euo pipefail
cd "$(dirname "$0")"

export AWS_PROFILE=ashlar
if ! aws sts get-caller-identity >/dev/null 2>&1; then
  echo "No AWS session for profile $AWS_PROFILE: run aws login --profile $AWS_PROFILE" >&2
  exit 1
fi

TF_VAR_github_token=$(gh auth token)
export TF_VAR_github_token

tofu apply "$@"
