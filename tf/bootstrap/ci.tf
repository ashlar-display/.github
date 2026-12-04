# The drift job's access to the state: GitHub Actions in .github's `drift` environment
# assume this role through OIDC (no stored AWS key) and can read the organization
# configuration's state, nothing else.

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "drift_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Only jobs that run in the drift environment, which deploys from develop only. The
    # repository's tokens use GitHub's immutable subject (`use_immutable_subject`): owner
    # and repository with their IDs, which a recreated repository or a new owner of the
    # name does not have.
    #   gh api repos/ashlar-display/.github/actions/oidc/customization/sub
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:ashlar-display@344775412/.github@1425513760:environment:drift"]
    }
  }
}

resource "aws_iam_role" "drift" {
  name                 = "ashlar-tofu-drift"
  description          = "Read the organization configuration's state, for the drift job in ashlar-display/.github."
  assume_role_policy   = data.aws_iam_policy_document.drift_trust.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "drift_state_read" {
  # tofu init lists the bucket (workspaces).
  statement {
    sid       = "ListStateBucket"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.state.arn]
  }

  statement {
    sid       = "ReadOrgState"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.state.arn}/github.tfstate"]
  }
}

resource "aws_iam_role_policy" "drift_state_read" {
  name   = "read-org-state"
  role   = aws_iam_role.drift.id
  policy = data.aws_iam_policy_document.drift_state_read.json
}

output "drift_role_arn" {
  description = "For the drift environment's AWS_ROLE_ARN secret."
  value       = aws_iam_role.drift.arn
}
