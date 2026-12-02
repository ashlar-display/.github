terraform {
  required_version = "~> 1.13.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }

  # The state lives in the bucket this configuration manages, under its own key.
  # `bucket` and `region` come from the untracked backend.hcl (see README.md), so the
  # account ID in the bucket name stays out of this public repository.
  backend "s3" {
    key          = "bootstrap.tfstate"
    use_lockfile = true
    encrypt      = true
  }
}
