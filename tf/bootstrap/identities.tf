# The maintainer's IAM user. Signed in with `aws login`, it can only use the state
# bucket's objects, which is all the organization configuration needs from AWS. Anything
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

  # State files and their lock files.
  statement {
    sid       = "ReadWriteState"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.state.arn}/*"]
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
}

resource "aws_iam_user_policy" "maintainer_assume_admin" {
  name   = "assume-admin"
  user   = aws_iam_user.maintainer.name
  policy = data.aws_iam_policy_document.maintainer_assume_admin.json
}
