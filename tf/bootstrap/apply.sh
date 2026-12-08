#!/usr/bin/env bash
# Applies tf/bootstrap through the admin role (profile ashlar-admin, see README.md). tofu
# shows the plan and asks before changing anything. Arguments go to `tofu apply`.
set -euo pipefail
cd "$(dirname "$0")"

export AWS_PROFILE=ashlar-admin
if ! aws sts get-caller-identity >/dev/null 2>&1; then
  echo "Cannot use profile $AWS_PROFILE: run aws login --profile ashlar, then try again" >&2
  exit 1
fi

tofu apply "$@"
