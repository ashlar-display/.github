# Settings the provider cannot read with a read-only GitHub App (the drift job's): through
# the REST API such an App sees the merge settings as null and the bypass actors not at
# all. GraphQL shows them, so .github/drift/settings.sh compares them with this output,
# along with every ruleset's number of bypass actors and whether GitHub has rulesets this
# configuration does not declare (both invisible to such an App's plan), and settings no
# resource sets: private vulnerability reporting, the pull request rule's extra approval
# for unattributed changes, and each crate's trusted publishing on crates.io.
#
# The query runs outside OpenTofu on purpose: an http data source would keep its request
# headers, the token among them, in the state.
#
#   tofu output -json settings_check | ../../.github/drift/settings.sh

output "settings_check" {
  description = "Expected settings the provider cannot check, for .github/drift/settings.sh."
  value = {
    owner = "ashlar-display"
    repositories = {
      for name, repo in merge(module.crate, module.site, module.org_meta) : name => {
        settings = repo.merge_settings
        rulesets = repo.rulesets
        # Every profile; set by hand (no resource in the provider).
        private_vulnerability_reporting = true
        # Crates (the crate has the repository's name); set by hand on crates.io.
        crates_io = contains(keys(module.crate), name) ? {
          trustpub_only = true
          repository    = "ashlar-display/${name}"
        } : null
      }
    }
  }
}
