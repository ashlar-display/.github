# The organization's .github repository (profile, community files, and this
# configuration): the shared settings (../repository), develop as the default branch, and
# branch protection with signed commits. No required checks, so a broken workflow here
# cannot keep the fix from merging.

terraform {
  required_providers {
    github = {
      source = "integrations/github"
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
