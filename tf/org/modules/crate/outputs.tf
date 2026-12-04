output "merge_settings" {
  description = "The merge settings under their GraphQL names, for the settings check."
  value       = module.repository.merge_settings
}

output "rulesets" {
  description = "Each ruleset's name and number of bypass actors, for the settings check."
  value = {
    for r in [
      github_repository_ruleset.branch_protection,
      github_repository_ruleset.develop_ci,
      github_repository_ruleset.release_tags,
    ] : r.name => length(r.bypass_actors)
  }
}
