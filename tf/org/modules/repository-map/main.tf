# Checks the repository map (repositories.tf) against the profiles, and groups it by
# profile. No resources: a module of its own so that tests/repository_map.tftest.hcl can
# give it maps the real configuration must not have.
terraform {
  required_version = ">= 1.13.0"
}

variable "repositories" {
  description = "The repository map: name => settings, `profile` among them."
  type        = any
}

variable "unmanaged" {
  description = "Repositories left out on purpose: name => why."
  type        = map(string)
}

# What each profile takes from an entry. A mistyped profile or key would otherwise do
# nothing at all: the entry would match no module, or the key would be ignored.
locals {
  profiles = {
    crate      = { required = ["profile", "description", "topics"], optional = ["homepage", "required_checks", "fuzz"] }
    site       = { required = ["profile", "description", "topics"], optional = ["homepage"] }
    "org-meta" = { required = ["profile", "description", "topics"], optional = ["homepage"] }
  }
}

output "errors" {
  description = "One line per problem in the map; empty when it is valid."
  value = concat(
    length(var.repositories) == 0 ? ["no repositories: every one would be destroyed"] : [],
    flatten([
      for name, repo in var.repositories : (
        contains(keys(local.profiles), try(repo.profile, ""))
        ? concat(
          [for key in setsubtract(local.profiles[repo.profile].required, keys(repo)) : "${name}: ${key} is missing"],
          [for key in setsubtract(keys(repo), concat(local.profiles[repo.profile].required, local.profiles[repo.profile].optional)) : "${name}: ${key} is not a setting of the ${repo.profile} profile"],
        )
        : ["${name}: profile ${jsonencode(try(repo.profile, null))} is not one of ${join(", ", keys(local.profiles))}"]
      )
    ]),
    [for name in keys(var.unmanaged) : "${name}: both managed and listed in unmanaged_repositories" if contains(keys(var.repositories), name)],
  )
}

output "by_profile" {
  description = "Repository names by profile, sorted; every profile present."
  value = {
    for profile in keys(local.profiles) : profile => sort([
      for name, repo in var.repositories : name if try(repo.profile, null) == profile
    ])
  }
}
