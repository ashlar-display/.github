# The maintainer's IAM user. Signed in with `aws login`, it can only use the organization
# configuration's state, which is all that configuration needs from AWS. Anything
# more goes through the admin role, assumed deliberately (a second profile, or "Switch
# role" in the console), so a forgotten profile fails safe.
#
# The console password and MFA device are set by hand: managed here, they would be kept in
# the state.

resource "aws_iam_user" "maintainer" {
  name = var.maintainer_user_name
}

resource "aws_iam_user_policy_attachment" "maintainer_sign_in" {
  user       = aws_iam_user.maintainer.name
  policy_arn = "arn:aws:iam::aws:policy/SignInLocalDevelopmentAccess"
}

data "aws_iam_policy_document" "state_access" {
  statement {
    sid       = "ListStateBucket"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.state.arn]
  }

  # The organization configuration's state and its lock file. Not bootstrap.tfstate:
  # bootstrap/ is applied through the admin role, and whoever can rewrite its state can
  # change what that role applies.
  statement {
    sid     = "ReadWriteState"
    actions = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = [
      "${aws_s3_bucket.state.arn}/github.tfstate",
      "${aws_s3_bucket.state.arn}/github.tfstate.tflock",
    ]
  }
}

resource "aws_iam_policy" "state_access" {
  name        = "ashlar-tofu-state"
  description = "Read and write the OpenTofu state in the Ashlar state bucket."
  policy      = data.aws_iam_policy_document.state_access.json
}

resource "aws_iam_user_policy_attachment" "maintainer_state" {
  user       = aws_iam_user.maintainer.name
  policy_arn = aws_iam_policy.state_access.arn
}

data "aws_iam_policy_document" "admin_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = [aws_iam_user.maintainer.arn]
    }

    # Only from a session that proved MFA when assuming: apply.sh passes a code to
    # AssumeRole, and a console sign-in asks for one. `aws login` sessions themselves do
    # not carry the flag once their credentials are refreshed, so a profile that assumes
    # the role from one is refused (that locked the role out on 2026-12-04).
    condition {
      test     = "Bool"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["true"]
    }
  }
}

resource "aws_iam_role" "admin" {
  name                 = "admin"
  description          = "Full access, assumed by the maintainer for bootstrap/ and the console."
  assume_role_policy   = data.aws_iam_policy_document.admin_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "admin" {
  role       = aws_iam_role.admin.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

data "aws_iam_policy_document" "maintainer_assume_admin" {
  statement {
    actions   = ["sts:AssumeRole"]
    resources = [aws_iam_role.admin.arn]
  }

  # apply.sh finds the MFA device to assume the admin role with: the user's own only.
  statement {
    actions   = ["iam:ListMFADevices"]
    resources = [aws_iam_user.maintainer.arn]
  }
}

resource "aws_iam_user_policy" "maintainer_assume_admin" {
  name   = "assume-admin"
  user   = aws_iam_user.maintainer.name
  policy = data.aws_iam_policy_document.maintainer_assume_admin.json
}
