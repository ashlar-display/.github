# Settings the provider cannot read with a read-only GitHub App (the drift job's): through
# the REST API such an App sees the merge settings as null and the bypass actors not at
# all. GraphQL shows them, so .github/drift/settings.sh compares them with this output,
# along with every ruleset's number of bypass actors and whether GitHub has rulesets this
# configuration does not declare (both invisible to such an App's plan), and settings no
# resource sets: private vulnerability reporting, the pull request rule's extra approval
# for unattributed changes, each crate's trusted publishing on crates.io, each crate's
# listing on the website and in the organization profile, and the files each repository
# relies on (version updates are a file, not a setting; the crates' release, coverage and
# fuzz workflows call the shared ones in this repository).
#
# The query runs outside OpenTofu on purpose: an http data source would keep its request
# headers, the token among them, in the state.
#
#   tofu output -json settings_check | ../../.github/drift/settings.sh

locals {
  # Files a repository must have, read from `ref` (null: the default branch). With a
  # `pattern` (an extended regular expression), a line of the file must match it; `requires`
  # says in words what that means, for the report. `for` says which repositories need the
  # file: "all", "crates", "coverage" (crates the "Develop CI" ruleset requires a Coverage
  # check of) or "fuzz" (crates marked `fuzz` in repositories.tf). Workflow files stay in
  # the repositories, not in OpenTofu: a provider commit would pass the pull request rule
  # and revert Dependabot's pin updates.
  expected_files = [
    # Dependabot reads its configuration from the default branch.
    { path = ".github/dependabot.yml", ref = null, pattern = null, requires = null, for = "all" },
    # The workflows run from develop, so that is where a crate starts calling the shared
    # ones; pinned by commit, as every `uses:`. Publish is checked by its last call, the
    # shared publish workflow, which holds the credentials.
    {
      path     = ".github/workflows/release-prep.yml"
      ref      = "develop"
      pattern  = "uses: ashlar-display/\\.github/\\.github/workflows/release-prep\\.yml@[0-9a-f]{40}"
      requires = "call ashlar-display/.github's release-prep.yml, pinned by commit"
      for      = "crates"
    },
    {
      path     = ".github/workflows/release-tag.yml"
      ref      = "develop"
      pattern  = "uses: ashlar-display/\\.github/\\.github/workflows/release-tag\\.yml@[0-9a-f]{40}"
      requires = "call ashlar-display/.github's release-tag.yml, pinned by commit"
      for      = "crates"
    },
    {
      path     = ".github/workflows/publish.yml"
      ref      = "develop"
      pattern  = "uses: ashlar-display/\\.github/\\.github/workflows/publish\\.yml@[0-9a-f]{40}"
      requires = "call ashlar-display/.github's publish.yml, pinned by commit"
      for      = "crates"
    },
    {
      path     = ".github/workflows/coverage.yml"
      ref      = "develop"
      pattern  = "uses: ashlar-display/\\.github/\\.github/actions/coverage@[0-9a-f]{40}"
      requires = "use ashlar-display/.github's coverage action, pinned by commit"
      for      = "coverage"
    },
    {
      path     = ".github/workflows/fuzz.yml"
      ref      = "develop"
      pattern  = "uses: ashlar-display/\\.github/\\.github/workflows/fuzz\\.yml@[0-9a-f]{40}"
      requires = "call ashlar-display/.github's fuzz.yml, pinned by commit"
      for      = "fuzz"
    },
  ]
}

output "settings_check" {
  description = "Expected settings the provider cannot check, for .github/drift/settings.sh."
  value = {
    owner = "ashlar-display"
    # Repositories left out on purpose (repositories.tf); any other undeclared one is reported.
    unmanaged = local.unmanaged_repositories
    # Pages that list every crate, as a link to its repository: repository => file, read
    # from the repository's default branch (what GitHub and the website show).
    listings = {
      ".github"                  = "profile/README.md"
      "ashlar-display.github.io" = "src/crates.md"
    }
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
        # Files, not settings: no resource sets them.
        files = {
          for f in local.expected_files : f.path => { ref = f.ref, pattern = f.pattern, requires = f.requires }
          if f.for == "all" || (contains(keys(module.crate), name) && (
            f.for == "crates"
            || (f.for == "coverage" && contains(try(module.crate[name].required_checks, []), "Coverage"))
            || (f.for == "fuzz" && try(local.repositories[name].fuzz, false))
          ))
        }
      }
    }
  }
}
