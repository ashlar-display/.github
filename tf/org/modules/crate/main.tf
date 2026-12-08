# A crate's repository: the GitHub part of the one-time setup for a new crate in
# crate-standards.md, on top of the settings every repository shares
# (../repository): develop as the default branch, the rulesets and the release
# environment.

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

# GitHub Actions' app ID: required checks must come from Actions.
locals {
  github_actions_app_id = 15368

  # Admins may merge a pull request into develop without the checks. A GitHub App without
  # write access cannot see bypass actors, only how many there are: the drift job leaves
  # them out of its plan and the settings check (../../settings.tf) counts them.
  develop_ci_bypass = [
    { actor_type = "OrganizationAdmin", actor_id = null },
    { actor_type = "RepositoryRole", actor_id = 5 }, # admin
  ]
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
    required_signatures = var.require_signed_commits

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

resource "github_repository_ruleset" "develop_ci" {
  repository  = module.repository.name
  name        = "Develop CI"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/develop"]
      exclude = []
    }
  }

  dynamic "bypass_actors" {
    for_each = local.develop_ci_bypass
    content {
      actor_type  = bypass_actors.value.actor_type
      actor_id    = bypass_actors.value.actor_id
      bypass_mode = "pull_request"
    }
  }

  rules {
    required_status_checks {
      strict_required_status_checks_policy = false
      do_not_enforce_on_create             = false

      dynamic "required_check" {
        for_each = var.required_checks
        content {
          context        = required_check.value
          integration_id = local.github_actions_app_id
        }
      }
    }
  }
}

resource "github_repository_ruleset" "release_tags" {
  repository  = module.repository.name
  name        = "Release tags"
  target      = "tag"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/tags/v*"]
      exclude = []
    }
  }

  rules {
    deletion = true
    update   = true
  }
}

resource "github_repository_environment" "release" {
  repository          = module.repository.name
  environment         = "release"
  can_admins_bypass   = true
  prevent_self_review = false

  reviewers {
    users = [var.release_reviewer]
  }

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "release_tags" {
  repository  = module.repository.name
  environment = github_repository_environment.release.environment
  tag_pattern = "v*"
}

