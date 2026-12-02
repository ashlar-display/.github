terraform {
  required_version = "~> 1.13.0"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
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

# Authenticates with GITHUB_TOKEN from the environment.
provider "github" {
  owner = "ashlar-display"
}
