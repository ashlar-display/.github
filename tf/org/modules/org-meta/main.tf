# The organization's .github repository (profile, community files, and this
# configuration): the shared settings (../repository), develop as the default branch, and
# branch protection with signed commits. No required checks, so a broken workflow here
# cannot keep the fix from merging.

# Lower bounds only: the root module (versions.tf) pins the exact versions.
terraform {
  required_version = ">= 1.13.0"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.13"
    }
  }
}

module "repository" {
  source = "../repository"

  name        = var.name
  description = var.description
  homepage    = var.homepage
  topics      = var.topics
}

resource "github_branch" "develop" {
  repository    = module.repository.name
  branch        = "develop"
  source_branch = "main"
}

resource "github_branch_default" "this" {
  repository = module.repository.name
  branch     = github_branch.develop.branch
}

resource "github_repository_ruleset" "branch_protection" {
  repository  = module.repository.name
  name        = "Branch protection"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/main", "refs/heads/develop"]
      exclude = []
    }
  }

  rules {
    deletion            = true
    non_fast_forward    = true
    required_signatures = true

    pull_request {
      allowed_merge_methods             = ["merge"]
      dismiss_stale_reviews_on_push     = false
      require_code_owner_review         = false
      require_last_push_approval        = false
      required_approving_review_count   = 0
      required_review_thread_resolution = false
    }
  }
}

# The drift job's environment: holds the read-only GitHub App's key and is what the AWS
# role for reading the state trusts (tf/bootstrap/ci.tf). Deployable from develop only,
# so a pull request's workflow cannot reach either. Its secrets are set by hand: managed
# here, their values would be kept in the state.
resource "github_repository_environment" "drift" {
  repository        = module.repository.name
  environment       = "drift"
  can_admins_bypass = false

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "drift_develop" {
  repository     = module.repository.name
  environment    = github_repository_environment.drift.environment
  branch_pattern = "develop"
}
