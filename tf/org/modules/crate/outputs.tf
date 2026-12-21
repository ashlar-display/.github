output "merge_settings" {
  description = "The merge settings under their GraphQL names, for the settings check."
  value       = module.repository.merge_settings
}

output "required_checks" {
  description = "The checks the \"Develop CI\" ruleset requires, for the settings check: a crate with a Coverage check has a coverage workflow."
  value       = var.required_checks
}

output "rulesets" {
  # Set by hand and only checked: the provider's schema has no unattributed-changes flag.
  description = "Each ruleset's expected bypass actor count and, where it has a pull request rule, its extra approval for unattributed changes, for the settings check."
  value = {
    for r in [
      github_repository_ruleset.branch_protection,
      github_repository_ruleset.develop_ci,
      github_repository_ruleset.release_tags,
      ] : r.name => {
      bypass_actors                   = length(r.bypass_actors)
      extra_approval_for_unattributed = length(r.rules[0].pull_request) > 0 ? true : null
    }
  }
}
