provider "aws" {
  region = var.region

  default_tags {
    tags = {
      project = "Ashlar"
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  # Account regional namespace: only this account can create names with this suffix.
  state_bucket = format(
    "%s-%s-%s-an",
    var.state_bucket_prefix,
    data.aws_caller_identity.current.account_id,
    data.aws_region.current.region,
  )
}

# The bucket was created by hand and imported with its settings (see README.md).
resource "aws_s3_bucket" "state" {
  bucket = local.state_bucket
  # Forces a new resource: must match how the bucket was created.
  bucket_namespace = "account-regional"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    bucket_key_enabled       = true
    blocked_encryption_types = ["SSE-C"]

    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Refuses requests that do not use TLS, whoever makes them. A Deny only, so the public
# access block does not object to it.
data "aws_iam_policy_document" "state_tls_only" {
  statement {
    sid     = "TLSOnly"
    effect  = "Deny"
    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.state.arn,
      "${aws_s3_bucket.state.arn}/*",
    ]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "state" {
  bucket = aws_s3_bucket.state.id
  policy = data.aws_iam_policy_document.state_tls_only.json
}
