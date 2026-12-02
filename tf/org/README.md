# org

The organization's repositories and their settings. `repositories.tf` lists every
repository with its profile; a profile is a module under `modules/` built on
`modules/repository`, the settings every repository shares:

- `crate`: the GitHub part of the one-time setup for a new crate (develop, the rulesets,
  the release environment). Signed commits are off until the release workflows commit
  through the API.
- `site`: the website (main only, GitHub Pages on the custom domain). Actions SHA pinning
  is off until `pages.yml` pins `extractions/setup-crate`.
- `org-meta`: this repository (develop, branch protection, no required checks).

`site` and `org-meta` require signed commits on their protected branches. Adding a repository to the list creates it with its profile's
settings; changing `modules/repository` changes every repository.

The state is in the bucket from `../bootstrap`, under `github.tfstate`.

## Running it

Needs OpenTofu 1.13, the everyday AWS profile (state access only, see
`../bootstrap/README.md`) and a GitHub token with admin rights on the organization:

```sh
tofu init -backend-config=../bootstrap/backend.hcl
GITHUB_TOKEN=$(gh auth token) tofu plan
GITHUB_TOKEN=$(gh auth token) tofu apply
```

## Not covered by the provider

- **Private vulnerability reporting**: no resource; checked rather than set.
- **Rulesets' "require extra approval for unattributed changes"**: not in the provider's
  schema. Updating "Branch protection" in every crate with provider 6.13.0 kept it
  (2026-12-02), but nothing guarantees that; it is checked rather than set
  (`gh api repos/ashlar-display/<repo>/rulesets/<id>`).

The existing repositories were imported with `import` blocks, removed once applied (see
this directory's git history, which also has the commands that list the ruleset and
deployment policy IDs an import needs).
