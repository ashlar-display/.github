# Settings the provider cannot read with a read-only GitHub App (the drift job's): through
# the REST API such an App sees the merge settings as null and the bypass actors not at
# all. GraphQL shows them, so .github/drift/settings.sh compares them with this output.
#
# The query runs outside OpenTofu on purpose: an http data source would keep its request
# headers, the token among them, in the state.
#
#   tofu output -json settings_check | ../../.github/drift/settings.sh

output "settings_check" {
  description = "Expected settings the provider cannot check, for .github/drift/settings.sh."
  value = {
    owner = "ashlar-display"
    repositories = merge(
      { for name, repo in module.crate : name => {
        settings = repo.merge_settings
        bypass   = { (repo.develop_ci_bypass.ruleset) = repo.develop_ci_bypass.count }
      } },
      { for name, repo in module.site : name => { settings = repo.merge_settings, bypass = {} } },
      { for name, repo in module.org_meta : name => { settings = repo.merge_settings, bypass = {} } },
    )
  }
}
