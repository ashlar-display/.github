# Every repository in the organization, with its profile. Adding a repository here creates
# it with its profile's settings.
locals {
  repositories = {
    piaf = {
      profile     = "crate"
      description = "A Rust library for decoding binary capability data into a clean, typed model, specialized for EDID."
      topics      = ["contributions-welcome", "edid", "embedded", "hdmi", "no-std"]
    }
  }
}

# The maintainer: required reviewer of each crate's release environment.
data "github_user" "maintainer" {
  username = "DracoWhitefire"
}

module "crate" {
  source   = "./modules/crate"
  for_each = { for name, repo in local.repositories : name => repo if repo.profile == "crate" }

  name             = each.key
  description      = each.value.description
  topics           = each.value.topics
  release_reviewer = data.github_user.maintainer.id
}
