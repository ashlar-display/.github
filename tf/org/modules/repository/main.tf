# The settings every repository in the organization shares. The profiles (crate, site,
# org-meta) build on it with their branches, rulesets and environments.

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

locals {
  # Merge settings, used by the repository and, through the merge_settings output, by the
  # settings check (../../settings.tf): a GitHub App without write access reads them as
  # null through the REST API the provider uses, so the drift job leaves them out of its
  # plan and .github/drift/settings.sh reads them through GraphQL.
  merge = {
    allow_merge_commit          = true
    allow_squash_merge          = false
    allow_rebase_merge          = false
    allow_auto_merge            = true
    delete_branch_on_merge      = true
    merge_commit_title          = "MERGE_MESSAGE"
    merge_commit_message        = "PR_TITLE"
    squash_merge_commit_title   = "COMMIT_OR_PR_TITLE"
    squash_merge_commit_message = "COMMIT_MESSAGES"
  }

  # The same settings under their GraphQL names.
  merge_graphql = {
    mergeCommitAllowed       = local.merge.allow_merge_commit
    squashMergeAllowed       = local.merge.allow_squash_merge
    rebaseMergeAllowed       = local.merge.allow_rebase_merge
    autoMergeAllowed         = local.merge.allow_auto_merge
    deleteBranchOnMerge      = local.merge.delete_branch_on_merge
    mergeCommitTitle         = local.merge.merge_commit_title
    mergeCommitMessage       = local.merge.merge_commit_message
    squashMergeCommitTitle   = local.merge.squash_merge_commit_title
    squashMergeCommitMessage = local.merge.squash_merge_commit_message
  }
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

  allow_merge_commit          = local.merge.allow_merge_commit
  allow_squash_merge          = local.merge.allow_squash_merge
  allow_rebase_merge          = local.merge.allow_rebase_merge
  allow_auto_merge            = local.merge.allow_auto_merge
  allow_update_branch         = false
  delete_branch_on_merge      = local.merge.delete_branch_on_merge
  merge_commit_title          = local.merge.merge_commit_title
  merge_commit_message        = local.merge.merge_commit_message
  squash_merge_commit_title   = local.merge.squash_merge_commit_title
  squash_merge_commit_message = local.merge.squash_merge_commit_message
  web_commit_signoff_required = false

  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }
    secret_scanning_push_protection {
      status = "enabled"
    }
  }

  # A new repository starts with a commit on main.
  auto_init          = true
  archive_on_destroy = true

  lifecycle {
    prevent_destroy = true
    # auto_init: only meaningful at creation; imported repositories do not have it in
    # their state. pages: managed by github_repository_pages where a profile has a site.
    ignore_changes = [auto_init, pages]
  }
}

resource "github_repository_vulnerability_alerts" "this" {
  repository = github_repository.this.name
  enabled    = true
}

resource "github_repository_dependabot_security_updates" "this" {
  repository = github_repository.this.name
  enabled    = true
}

resource "github_actions_repository_permissions" "this" {
  repository           = github_repository.this.name
  enabled              = true
  allowed_actions      = "all"
  sha_pinning_required = var.sha_pinning_required
}

resource "github_workflow_repository_permissions" "this" {
  repository                       = github_repository.this.name
  default_workflow_permissions     = "read"
  can_approve_pull_request_reviews = true
}

