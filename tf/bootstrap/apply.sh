#!/usr/bin/env bash
# Applies tf/bootstrap through the admin role (profile ashlar-admin, see README.md). tofu
# shows the plan and asks before changing anything. Arguments go to `tofu apply`.
set -euo pipefail
cd "$(dirname "$0")"

# Keys in the environment would win over the profile, whichever identity they belong to.
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
export AWS_PROFILE=ashlar-admin
if ! identity=$(aws sts get-caller-identity 2>&1); then
  echo "Cannot use AWS profile $AWS_PROFILE (expired session? aws login --profile ashlar;" >&2
  echo "refused AssumeRole? check the admin role's trust policy):" >&2
  echo "$identity" >&2
  exit 1
fi

tofu apply "$@"
