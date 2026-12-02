# A crate's repository: the GitHub part of the one-time setup for a new crate in
# crate-standards.md.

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

resource "github_repository" "this" {
  name         = var.name
  description  = var.description
  homepage_url = var.homepage
  topics       = var.topics
  visibility   = "public"

  has_issues      = true
  has_projects    = false
  has_wiki        = false
  has_discussions = false

  allow_merge_commit          = true
  allow_squash_merge          = false
  allow_rebase_merge          = false
  allow_auto_merge            = true
  allow_update_branch         = false
  delete_branch_on_merge      = true
  merge_commit_title          = "MERGE_MESSAGE"
  merge_commit_message        = "PR_TITLE"
  squash_merge_commit_title   = "COMMIT_OR_PR_TITLE"
  squash_merge_commit_message = "COMMIT_MESSAGES"
  web_commit_signoff_required = false

  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }
    secret_scanning_push_protection {
      status = "enabled"
    }
  }

  # A new repository starts with a commit on main, for develop to branch from.
  auto_init          = true
  archive_on_destroy = true

  lifecycle {
    prevent_destroy = true
    # Only meaningful at creation; imported repositories do not have it in their state.
    ignore_changes = [auto_init]
  }
}

resource "github_branch" "develop" {
  repository    = github_repository.this.name
  branch        = "develop"
  source_branch = "main"
}

resource "github_branch_default" "this" {
  repository = github_repository.this.name
  branch     = github_branch.develop.branch
}

resource "github_repository_vulnerability_alerts" "this" {
  repository = github_repository.this.name
  enabled    = true
}

resource "github_repository_dependabot_security_updates" "this" {
  repository = github_repository.this.name
  enabled    = false
}

resource "github_actions_repository_permissions" "this" {
  repository           = github_repository.this.name
  enabled              = true
  allowed_actions      = "all"
  sha_pinning_required = true
}

resource "github_workflow_repository_permissions" "this" {
  repository                       = github_repository.this.name
  default_workflow_permissions     = "read"
  can_approve_pull_request_reviews = true
}

resource "github_repository_ruleset" "branch_protection" {
  repository  = github_repository.this.name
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
    deletion         = true
    non_fast_forward = true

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
  repository  = github_repository.this.name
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
  repository  = github_repository.this.name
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
  repository          = github_repository.this.name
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
  repository  = github_repository.this.name
  environment = github_repository_environment.release.environment
  tag_pattern = "v*"
}
