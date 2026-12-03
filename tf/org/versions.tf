terraform {
  required_version = "~> 1.13.0"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "3.6.3"
    }
  }

  # Same bucket as bootstrap/, its own key. `bucket` and `region` come from
  # bootstrap/backend.hcl: tofu init -backend-config=../bootstrap/backend.hcl
  backend "s3" {
    key          = "github.tfstate"
    use_lockfile = true
    encrypt      = true
  }
}

# The token also authenticates the checks' GraphQL queries:
#   TF_VAR_github_token=$(gh auth token) tofu plan
variable "github_token" {
  description = "GitHub token for the provider and the checks."
  type        = string
  sensitive   = true
}

provider "github" {
  owner = "ashlar-display"
  token = var.github_token
}
