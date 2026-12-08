# The website's repository: the shared settings (../repository), main as its only branch,
# and GitHub Pages built by a workflow on a custom domain.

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
  # Off until pages.yml pins extractions/setup-crate to a commit.
  sha_pinning_required = false
}

resource "github_repository_pages" "this" {
  repository     = module.repository.name
  build_type     = "workflow"
  cname          = var.domain
  https_enforced = true
}

resource "github_repository_ruleset" "branch_protection" {
  repository  = module.repository.name
  name        = "Branch protection"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/main"]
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

# Created by GitHub for Pages; deployable from main only.
resource "github_repository_environment" "pages" {
  repository        = module.repository.name
  environment       = "github-pages"
  can_admins_bypass = true

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "pages_main" {
  repository     = module.repository.name
  environment    = github_repository_environment.pages.environment
  branch_pattern = "main"
}
