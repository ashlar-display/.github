# org

The organization's repositories and their settings. `repositories.tf` lists every
repository with its profile; a profile is a module under `modules/` (`crate`: the GitHub
part of the one-time setup for a new crate). Adding a repository to the list creates it
with its profile's settings.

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
  schema. An apply that updates a ruleset may reset it; check the setting after such an
  apply (`gh api repos/ashlar-display/<repo>/rulesets/<id>`).
