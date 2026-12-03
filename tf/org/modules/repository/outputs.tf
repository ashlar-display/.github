output "name" {
  description = "Repository name, for the profile's resources to depend on."
  value       = github_repository.this.name
}

output "merge_settings" {
  description = "The merge settings under their GraphQL names, for the settings check."
  value       = local.merge_graphql
}
