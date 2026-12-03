output "merge_settings" {
  description = "The merge settings under their GraphQL names, for the settings check."
  value       = module.repository.merge_settings
}

output "develop_ci_bypass" {
  description = "The \"Develop CI\" ruleset's name and number of bypass actors, for the settings check."
  value = {
    ruleset = github_repository_ruleset.develop_ci.name
    count   = length(local.develop_ci_bypass)
  }
}
