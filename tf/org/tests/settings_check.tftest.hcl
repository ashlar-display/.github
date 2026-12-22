# Values are compared as jsonencode(): `==` compares types too, and a list from sort() is
# not equal to a tuple literal with the same strings.
#
# The real configuration, planned against a mocked GitHub provider (no credentials, no
# network): what .github/drift/settings.sh reads from output.settings_check, and that its
# test fixture (.github/drift/test/expected.json) has the same shape.

mock_provider "github" {
  # The maintainer's numeric id; the mock would make it a string.
  mock_data "github_user" {
    defaults = { id = "1" }
  }
}

variables {
  github_token = "test"
}

run "settings_check" {
  command = plan

  assert {
    condition     = jsonencode(sort(keys(output.settings_check))) == jsonencode(["listings", "owner", "repositories", "unmanaged"])
    error_message = "Top-level keys: ${jsonencode(keys(output.settings_check))}"
  }
  assert {
    condition     = output.settings_check.owner == "ashlar-display"
    error_message = "owner"
  }
  assert {
    condition     = jsonencode(sort(keys(output.settings_check.repositories))) == jsonencode(sort(flatten(values(output.repositories))))
    error_message = "settings_check covers exactly the managed repositories"
  }
  assert {
    condition = alltrue([for repo in values(output.settings_check.repositories) :
      jsonencode(sort(keys(repo))) == jsonencode(["crates_io", "files", "private_vulnerability_reporting", "rulesets", "settings"])
    ])
    error_message = "Every repository has settings, rulesets, private_vulnerability_reporting, crates_io and files"
  }

  # Crates: on crates.io from their own repository, the three rulesets, and the flag
  # expected on "Branch protection" only.
  assert {
    condition = alltrue([for name in output.repositories.crate :
      jsonencode(output.settings_check.repositories[name].crates_io) == jsonencode({ trustpub_only = true, repository = "ashlar-display/${name}" })
    ])
    error_message = "Every crate's crates_io"
  }
  assert {
    condition = alltrue([for name in output.repositories.crate :
      jsonencode(sort(keys(output.settings_check.repositories[name].rulesets))) == jsonencode(["Branch protection", "Develop CI", "Release tags"])
      && jsonencode(output.settings_check.repositories[name].rulesets["Branch protection"]) == jsonencode({ bypass_actors = 0, extra_approval_for_unattributed = true })
      && output.settings_check.repositories[name].rulesets["Develop CI"].extra_approval_for_unattributed == null
      && jsonencode(output.settings_check.repositories[name].rulesets["Release tags"]) == jsonencode({ bypass_actors = 0, extra_approval_for_unattributed = null })
    ])
    error_message = "Every crate's rulesets"
  }
  # The workflows are expected on develop, calling the shared one pinned by commit: every
  # crate has Release Prep, Release Tag and Publish; coverage everywhere but in ashlar (no
  # Coverage check); fuzzing in the four crates marked `fuzz`.
  assert {
    condition = alltrue([for name in output.repositories.crate :
      jsonencode(sort(keys(output.settings_check.repositories[name].files))) == jsonencode(sort(concat(
        [".github/dependabot.yml", ".github/workflows/release-prep.yml", ".github/workflows/release-tag.yml", ".github/workflows/publish.yml"],
        name == "ashlar" ? [] : [".github/workflows/coverage.yml"],
        contains(["cartouche", "culvert", "maquette", "piaf"], name) ? [".github/workflows/fuzz.yml"] : [],
      )))
    ])
    error_message = "Every crate's files: Dependabot's configuration and the workflows it calls"
  }
  assert {
    condition = alltrue([for name in output.repositories.crate : alltrue([
      for path, calls in {
        ".github/workflows/release-prep.yml" = "ashlar-display/.github/.github/workflows/release-prep.yml"
        ".github/workflows/release-tag.yml"  = "ashlar-display/.github/.github/workflows/release-tag.yml"
        ".github/workflows/publish.yml"      = "ashlar-display/.github/.github/workflows/publish.yml"
        ".github/workflows/coverage.yml"     = "ashlar-display/.github/.github/actions/coverage"
        ".github/workflows/fuzz.yml"         = "ashlar-display/.github/.github/workflows/fuzz.yml"
        } : (
        !contains(keys(output.settings_check.repositories[name].files), path) ? true : (
          output.settings_check.repositories[name].files[path].ref == "develop"
          && can(regex(output.settings_check.repositories[name].files[path].pattern, "    uses: ${calls}@d8b24fbd26cdc4a9966ff9b94c7b7eab24e0ec02 # v1.0.0"))
          && !can(regex(output.settings_check.repositories[name].files[path].pattern, "    uses: ${calls}@v1.0.0"))
          && !can(regex(output.settings_check.repositories[name].files[path].pattern, "    uses: ${calls}@d8b24fb"))
          && !can(regex(output.settings_check.repositories[name].files[path].pattern, "    uses: ./.github/workflows/${basename(path)}"))
        )
      )
    ])])
    error_message = "Every workflow file is on develop and has a line calling the shared one, pinned by a full commit hash"
  }

  # The website and this repository: not crates, branch protection only.
  assert {
    condition = alltrue([for name in concat(output.repositories.site, output.repositories["org-meta"]) :
      output.settings_check.repositories[name].crates_io == null
      && jsonencode(keys(output.settings_check.repositories[name].rulesets)) == jsonencode(["Branch protection"])
      && jsonencode(output.settings_check.repositories[name].files) == jsonencode({ ".github/dependabot.yml" = { ref = null, pattern = null, requires = null } })
    ])
    error_message = "The website's and .github's crates_io, rulesets and files"
  }

  # Every setting is a GraphQL field name, queried as given.
  assert {
    condition = alltrue([for repo in values(output.settings_check.repositories) :
      alltrue([for field in keys(repo.settings) : can(regex("^[a-z][A-Za-z]*$", field))])
    ])
    error_message = "A setting that is not a GraphQL field name"
  }
}

# settings.sh's fixture: the same keys, and only settings the real output has.
run "fixture" {
  command = plan

  assert {
    condition     = jsonencode(sort(keys(jsondecode(file("../../.github/drift/test/expected.json"))))) == jsonencode(sort(keys(output.settings_check)))
    error_message = "expected.json's top-level keys differ from settings_check's"
  }
  assert {
    condition = alltrue([for name, repo in jsondecode(file("../../.github/drift/test/expected.json")).repositories :
      jsonencode(sort(keys(repo))) == jsonencode(["crates_io", "files", "private_vulnerability_reporting", "rulesets", "settings"])
      && jsonencode(repo.files) == jsonencode(output.settings_check.repositories["piaf"].files)
      && length(setsubtract(keys(repo.settings), keys(output.settings_check.repositories["piaf"].settings))) == 0
      && alltrue([for r in values(repo.rulesets) : jsonencode(sort(keys(r))) == jsonencode(["bypass_actors", "extra_approval_for_unattributed"])])
      && contains(["null", jsonencode(["repository", "trustpub_only"])], jsonencode(try(sort(keys(repo.crates_io)), null)))
    ])
    error_message = "expected.json has a repository shaped unlike settings_check's"
  }
}
