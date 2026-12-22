# modules/repository-map with maps the real configuration must not have: each run checks
# the exact error lines the precondition on output.repositories would print.

run "valid" {
  module {
    source = "./modules/repository-map"
  }
  command = plan
  variables {
    repositories = {
      piaf   = { profile = "crate", description = "d", topics = [], required_checks = ["Test"], fuzz = true }
      site   = { profile = "site", description = "d", topics = [], homepage = "https://example.org" }
      github = { profile = "org-meta", description = "d", topics = [] }
    }
    unmanaged = { old = "archived" }
  }
  assert {
    condition     = output.errors == []
    error_message = "Unexpected errors: ${jsonencode(output.errors)}"
  }
  assert {
    condition     = jsonencode(output.by_profile) == jsonencode({ crate = ["piaf"], site = ["site"], "org-meta" = ["github"] })
    error_message = "Wrong grouping: ${jsonencode(output.by_profile)}"
  }
}

run "empty" {
  module {
    source = "./modules/repository-map"
  }
  command = plan
  variables {
    repositories = {}
    unmanaged    = {}
  }
  assert {
    condition     = output.errors == ["no repositories: every one would be destroyed"]
    error_message = "Got: ${jsonencode(output.errors)}"
  }
  assert {
    condition     = jsonencode(output.by_profile) == jsonencode({ crate = [], site = [], "org-meta" = [] })
    error_message = "Every profile is present, empty: ${jsonencode(output.by_profile)}"
  }
}

run "invalid" {
  module {
    source = "./modules/repository-map"
  }
  command = plan
  variables {
    repositories = {
      typo  = { profile = "crates", description = "d", topics = [] }
      none  = { description = "d", topics = [] }
      short = { profile = "crate", topics = [] }
      extra = { profile = "site", description = "d", topics = [], required_checks = [], fuzz = true }
      both  = { profile = "crate", description = "d", topics = [] }
    }
    unmanaged = { both = "left out", elsewhere = "fine" }
  }
  assert {
    condition = toset(output.errors) == toset([
      "typo: profile \"crates\" is not one of crate, org-meta, site",
      "none: profile null is not one of crate, org-meta, site",
      "short: description is missing",
      "extra: required_checks is not a setting of the site profile",
      "extra: fuzz is not a setting of the site profile",
      "both: both managed and listed in unmanaged_repositories",
    ]) && length(output.errors) == 6
    error_message = "Got: ${jsonencode(output.errors)}"
  }
}
