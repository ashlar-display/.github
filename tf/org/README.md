# org

The organization's repositories and their settings. `repositories.tf` lists every
repository with its profile; a profile is a module under `modules/` built on
`modules/repository`, the settings every repository shares:

- `crate`: the GitHub part of the one-time setup for a new crate (develop, the rulesets,
  the release environment). Signed commits are required on main and develop; the release,
  coverage and fuzz workflows commit through the API, which GitHub signs.
- `site`: the website (main only, GitHub Pages on the custom domain). Actions SHA pinning
  is off until `pages.yml` pins `extractions/setup-crate`.
- `org-meta`: this repository (develop, branch protection, no required checks).

Every profile requires signed commits on its protected branches. Adding a repository to
the list creates it with its profile's settings; changing `modules/repository` changes
every repository.

The state is in the bucket from `../bootstrap`, under `github.tfstate`.

## Running it

Needs OpenTofu 1.13, the everyday AWS profile (state access only, see
`../bootstrap/README.md`) and a GitHub token with admin rights on the organization,
passed as `TF_VAR_github_token`:

```sh
tofu init -backend-config=../bootstrap/backend.hcl
./apply.sh
```

`apply.sh` sets `AWS_PROFILE=ashlar` and the token from `gh auth token`, then runs
`tofu apply`, which shows the plan and asks before changing anything; its arguments go to
`tofu apply`. For a plan alone: `TF_VAR_github_token=$(gh auth token) tofu plan`.

## The settings check

A read-only GitHub App (the drift job's) sees neither the merge settings nor the
rulesets' bypass actors through the REST API the provider uses, so the drift job leaves
those attributes out of its plan. `settings.tf` outputs what they should be, and
`../../.github/drift/settings.sh` compares that with GitHub in one GraphQL query: the
merge settings, how many bypass actors each ruleset has, whether a repository has a
ruleset this configuration does not declare (no plan can see one), whether the
organization has a repository this configuration does not declare (below), and the
settings set by hand below (private vulnerability reporting through REST, one call per
repository; crates.io through its public API, one request per crate, a second apart as
crates.io asks, so a full run takes about half a minute). With an admin token the plan
sees the merge settings and bypass actors too; the bypass actors themselves (who, not how
many) are visible only to the plan with an admin token.

```sh
tofu output -json settings_check | ../../.github/drift/settings.sh
```

It prints one line per difference, and one starting "Settings check:" for anything it
could not read, and exits 0 (none), 1 (differences) or 2 (something not checked). Should
it stop midway, it prints what it found so far and the line it stopped at, and exits 2.
It authenticates through `gh`, outside OpenTofu: a data source would keep its request,
the token included, in the state.

Every repository in the organization, archived and private ones included, is either in
the repository map or in `unmanaged_repositories` (`repositories.tf`), name and reason:
any other is reported, and so is an entry in `unmanaged_repositories` for a repository
that no longer exists. A name in both fails the plan. The drift App is installed on all
repositories, so it sees a new one; the check reads the first 100 and says so when there
are more.

## Renaming, moving and removing repositories

Resources are addressed by profile and repository name (`module.crate["piaf"]`), so a
new key or profile is a new address. Planning the old address away fails on
`prevent_destroy`; these keep the repository instead:

- **Rename**: change the key, and add
  `moved { from = module.crate["old"]  to = module.crate["new"] }`. The plan should show
  the repository updated in place (renamed); a replacement means stop. Remove the `moved`
  block after the apply.
- **Another profile**: change `profile`, and move what both profiles have:
  `moved { from = module.crate["x"].module.repository  to = module.site["x"].module.repository }`,
  likewise the `develop` branch and the "Branch protection" ruleset where both have them.
  For what is left, plan, then `tofu state rm` what should stay on GitHub unmanaged
  (above all a branch: destroying it deletes it); the rest is destroyed or created as the
  plan says.
- **Stop managing, or archive**: archive it on GitHub by hand if that is the point, then
  `tofu state rm 'module.crate["x"]'` and move the entry to `unmanaged_repositories` with
  the reason; the plan shows no changes, and the settings check no longer expects it.
  A `removed` block cannot do this: it takes no `for_each` key.
- **Deleted outside OpenTofu**: the drift issue shows a planned `create` and
  "repository not found". Do not apply the `create` (it makes an empty repository): restore
  it within 90 days (organization settings, Deleted repositories), or stop managing it as
  above.

`archive_on_destroy` stays as the last guard: a destroy that gets past `prevent_destroy`
archives the repository instead of deleting it.

## Unset attributes

A change made on GitHub to an attribute that the provider computes and this configuration
leaves unset is taken into the state by the refresh without a planned change, so the drift
job does not report it. With provider 6.13.0 (checked 2026-12-04) every such attribute is
harmless: `allow_forking` and `github_repository_pages`'s `public` apply to private
repositories only; `default_branch`, `private` and `vulnerability_alerts` duplicate what
`github_branch_default`, `visibility` and `github_repository_vulnerability_alerts` set;
`fork`, `source_owner`, `source_repo` and `github_branch`'s `source_sha` apply at creation.
When the provider is upgraded, list them again and set any that matter:

```sh
tofu providers schema -json | jq -r '.provider_schemas[].resource_schemas
  | to_entries[] | .key as $t | .value.block.attributes // {} | to_entries[]
  | select(.value.optional and .value.computed) | "\($t).\(.key)"'
```

and compare with the attributes the modules set.

## Not covered by the provider

Set by hand, and checked by the settings check (`settings.tf`, `settings.sh`):

- **Private vulnerability reporting**: no resource; on in every repository.
- **crates.io trusted publishing**: "trusted publishing only" on every crate, and its
  latest release (newest version not yanked) published through trusted publishing from
  its own repository. The publisher configuration itself needs a crates.io token to
  read; with "trusted publishing only" on, a release cannot be published without one.
  A crate's first version is published with a token, as trusted publishing can only be
  set up for a crate that exists on crates.io, so a first and only version without
  trusted publishing passes; a crate not on crates.io yet is reported until its first
  release.
- **Listings**: every crate linked (`](https://github.com/ashlar-display/<name>)`) on the
  pages in `settings_check`'s `listings`: the organization profile
  (`.github/profile/README.md`) and the website's crate page
  (`ashlar-display.github.io/src/crates.md`), each from its default branch.
- **Rulesets' "require extra approval for unattributed changes"**: not in the provider's
  schema. Updating "Branch protection" in every crate with provider 6.13.0 kept it
  (2026-12-02), but nothing guarantees that; on wherever a ruleset has a pull request
  rule.

The existing repositories were imported with `import` blocks, removed once applied (see
this directory's git history, which also has the commands that list the ruleset and
deployment policy IDs an import needs).

## Tests

`tofu test` (no credentials, no network; `tofu init -backend=false` first):

- `tests/repository_map.tftest.hcl`: `modules/repository-map`, which checks the
  repository map for the precondition on the `repositories` output, given maps this
  configuration must not have (empty, unknown or missing profile, missing and unknown
  keys, a name also in `unmanaged_repositories`), with the exact error lines.
- `tests/settings_check.tftest.hcl`: this configuration planned against a mocked GitHub
  provider; `settings_check` has the shape `settings.sh` reads (each crate on crates.io
  from its own repository, the three rulesets and where the unattributed-changes flag is
  expected, the website and `.github` with branch protection only), and `settings.sh`'s
  fixture (`.github/drift/test/expected.json`) has the same shape.

## CI

- `.github/workflows/tofu.yml`: on pull requests and pushes that touch `tf/`,
  `.github/drift/`, the workflows or `dependabot.yml`, checks the formatting, validates
  both configurations (no backend, no credentials), runs `tofu test` here (`tests/`,
  above) and lints both with tflint (`../.tflint.hcl`), runs shellcheck on the drift
  scripts and their tests (`.github/drift/test/run.sh`: `changes.jq` and `settings.sh`
  against fixtures, `gh` stubbed), actionlint on the workflows and zizmor on the
  workflows and `dependabot.yml`.
- `.github/workflows/drift.yml`: daily and on demand, plans this directory read-only, in
  the `drift` environment: a GitHub App token (read-only, `APP_CLIENT_ID` and
  `APP_PRIVATE_KEY`; the token asks for the App's read permissions by name, so a later
  grant to the App does not reach it) and an AWS role that can only read this state (`AWS_ROLE_ARN`,
  `STATE_BUCKET`; see `../bootstrap/ci.tf`). It reports planned changes (except the
  attributes the App cannot see, `.github/drift/changes.jq`) and failed checks in one issue
  labelled `drift`, and closes it when a later run is clean. A run that fails reports that
  in the same issue. It never applies. GitHub disables a public repository's schedules
  after 60 days without activity; Dependabot's weekly action updates
  (`.github/dependabot.yml`) keep this repository active, and a disabled schedule shows
  as a banner on the Actions page.
- Versions: Dependabot updates the provider pins and lock files in `tf/bootstrap` and
  `tf/org` weekly (`opentofu` ecosystem). The workflows install the latest OpenTofu
  release that `required_version` allows (`~1.13.0`); a new minor version is raised by
  hand in `tf/*/versions.tf` and the two workflows. The modules state lower bounds only
  (OpenTofu `>= 1.13.0`, the provider `~> 6.13`). tflint, actionlint and zizmor are
  pinned by version in `tofu.yml` and raised by hand; Dependabot updates zizmor's action, not the
  zizmor it runs. Dependabot proposes a release once it is a week old (`cooldown`), except
  security updates.
