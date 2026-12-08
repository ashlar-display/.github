#!/usr/bin/env bash
# Applies tf/bootstrap through the admin role, assumed with MFA: asks for a code from the
# maintainer's MFA device, then runs `tofu apply` with the role's credentials (one hour).
# tofu shows the plan and asks before changing anything. Arguments go to `tofu apply`.
set -euo pipefail
cd "$(dirname "$0")"

# Keys in the environment would win over the profile, whichever identity they belong to.
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
export AWS_PROFILE=ashlar
if ! identity=$(aws sts get-caller-identity --output json 2>&1); then
  echo "Cannot use AWS profile $AWS_PROFILE (expired? aws login --profile $AWS_PROFILE):" >&2
  echo "$identity" >&2
  exit 1
fi
account=$(jq -r .Account <<<"$identity")
user=$(jq -r '.Arn | split("/") | last' <<<"$identity")

if ! serial=$(aws iam list-mfa-devices --user-name "$user" \
  --query 'MFADevices[0].SerialNumber' --output text 2>&1) || [ "$serial" = None ]; then
  echo "No MFA device found for $user:" >&2
  echo "$serial" >&2
  exit 1
fi

read -rp "MFA code for $serial: " code
if ! credentials=$(aws sts assume-role --role-arn "arn:aws:iam::$account:role/admin" \
  --role-session-name "bootstrap-apply" --serial-number "$serial" --token-code "$code" \
  --duration-seconds 3600 --output json 2>&1); then
  echo "Could not assume the admin role (wrong or reused code? trust policy?):" >&2
  echo "$credentials" >&2
  exit 1
fi
AWS_ACCESS_KEY_ID=$(jq -r .Credentials.AccessKeyId <<<"$credentials")
AWS_SECRET_ACCESS_KEY=$(jq -r .Credentials.SecretAccessKey <<<"$credentials")
AWS_SESSION_TOKEN=$(jq -r .Credentials.SessionToken <<<"$credentials")
export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
unset AWS_PROFILE

tofu apply "$@"
