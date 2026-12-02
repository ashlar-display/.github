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

# The bucket was created by hand; these import it and its settings.
import {
  to = aws_s3_bucket.state
  id = local.state_bucket
}

import {
  to = aws_s3_bucket_versioning.state
  id = local.state_bucket
}

import {
  to = aws_s3_bucket_server_side_encryption_configuration.state
  id = local.state_bucket
}

import {
  to = aws_s3_bucket_public_access_block.state
  id = local.state_bucket
}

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
