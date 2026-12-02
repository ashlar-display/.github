# A crate's repository: the GitHub part of the one-time setup for a new crate in
# crate-standards.md, on top of the settings every repository shares
# (../repository): develop as the default branch, the rulesets and the release
# environment.

terraform {
  required_providers {
    github = {
      source = "integrations/github"
    }
  }
}

# GitHub Actions' app ID: required checks must come from Actions.
locals {
  github_actions_app_id = 15368
}

module "repository" {
  source = "../repository"

  name        = var.name
  description = var.description
  homepage    = var.homepage
  topics      = var.topics
}

# The shared settings moved into the repository module (2026-12-02).
moved {
  from = github_repository.this
  to   = module.repository.github_repository.this
}

moved {
  from = github_repository_vulnerability_alerts.this
  to   = module.repository.github_repository_vulnerability_alerts.this
}

moved {
  from = github_repository_dependabot_security_updates.this
  to   = module.repository.github_repository_dependabot_security_updates.this
}

moved {
  from = github_actions_repository_permissions.this
  to   = module.repository.github_actions_repository_permissions.this
}

moved {
  from = github_workflow_repository_permissions.this
  to   = module.repository.github_workflow_repository_permissions.this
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

  # Admins may merge a pull request without the checks.
  bypass_actors {
    actor_type  = "OrganizationAdmin"
    bypass_mode = "pull_request"
  }

  bypass_actors {
    actor_type  = "RepositoryRole"
    actor_id    = 5 # admin
    bypass_mode = "pull_request"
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
