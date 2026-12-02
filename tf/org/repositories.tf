# Every repository in the organization, with its profile. Adding a repository here creates
# it with its profile's settings. Optional per repository: `homepage` (default: the
# website) and, for crates, `required_checks`.
locals {
  repositories = {
    ".github" = {
      profile     = "org-meta"
      description = "Organization profile and shared community resources for Ashlar"
      topics      = ["community", "organization-profile"]
    }
    "ashlar-display.github.io" = {
      profile     = "site"
      description = "Documentation website for Ashlar"
      topics      = ["documentation", "project-website"]
    }
    ashlar = {
      profile     = "crate"
      description = "A display connection stack in Rust — HDMI 2.1 first"
      topics      = ["contributions-welcome", "display", "embedded", "hdmi", "no-std", "rust"]
      # The facade has no coverage job.
      required_checks = ["Test", "MSRV"]
    }
    cartouche = {
      profile     = "crate"
      description = "Encoding and decoding for HDMI InfoFrames"
      topics      = ["contributions-welcome", "hardware", "hdmi", "infoframes"]
    }
    concordance = {
      profile     = "crate"
      description = "An HDMI 2.1 mode negotiation library"
      topics      = ["contributions-welcome", "display", "embedded", "hdmi", "negotiation"]
    }
    culvert = {
      profile     = "crate"
      description = "culvert implements the HDMI 2.1 SCDC (Status and Control Data Channel) protocol"
      topics      = ["contributions-welcome", "embedded", "hdmi", "no-std"]
    }
    culvert-async = {
      profile     = "crate"
      description = "Async typed access to the HDMI 2.1 SCDC register map"
      topics      = ["async", "contributions-welcome", "embedded", "hdmi", "no-std"]
    }
    display-types = {
      profile     = "crate"
      description = "Shared display capability types for display connection negotiation."
      topics      = ["contributions-welcome", "display", "embedded", "hdmi"]
    }
    hdmi-hal = {
      profile     = "crate"
      description = "Hardware abstraction traits for HDMI sources, sinks, DDC, SCDC, TMDS and FRL"
      topics      = ["contributions-welcome", "embedded", "hal", "hdmi"]
    }
    hdmi-hal-async = {
      profile     = "crate"
      description = "An async hardware abstraction layer library"
      topics      = ["asynchronous", "contributions-welcome", "embedded", "hal", "hdmi"]
    }
    hdmi-hal-i2c-dev = {
      profile     = "crate"
      description = "Linux userspace hdmi-hal backend via /dev/i2c-N (i2c-dev)"
      topics      = ["contributions-welcome", "embedded", "hardware", "hdmi", "i2c", "linux", "rust", "scdc"]
    }
    maquette = {
      profile     = "crate"
      description = "A simulated HDMI sink for testing with deterministic time, faults and conformance checks"
      topics      = ["contributions-welcome", "embedded", "hdmi", "no-std", "rust", "simulation", "testing"]
    }
    piaf = {
      profile     = "crate"
      description = "A Rust library for decoding binary capability data into a clean, typed model, specialized for EDID."
      topics      = ["contributions-welcome", "edid", "embedded", "hdmi", "no-std"]
    }
    plumbob = {
      profile     = "crate"
      description = "A Rust library that implements the HDMI 2.1 Fixed Rate Link (FRL) training procedure"
      topics      = ["contributions-welcome", "embedded", "frl", "hdmi", "link-training"]
    }
    plumbob-async = {
      profile     = "crate"
      description = "Async HDMI 2.1 Fixed Rate Link (FRL) training"
      topics      = ["asynchronous", "contributions-welcome", "embedded", "frl", "hdmi", "link-training"]
    }
    spiritlevel = {
      profile     = "crate"
      description = "TMDS link bring-up for HDMI sources: clock ratio, scrambling and sink configuration"
      topics      = ["contributions-welcome", "embedded", "hdmi", "no-std", "tmds"]
    }
    spiritlevel-async = {
      profile     = "crate"
      description = "Async TMDS link bring-up for HDMI sources"
      topics      = ["async", "contributions-welcome", "embedded", "hdmi", "no-std", "rust", "tmds"]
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
  homepage         = try(each.value.homepage, null)
  topics           = each.value.topics
  required_checks  = try(each.value.required_checks, null)
  release_reviewer = data.github_user.maintainer.id
}

module "site" {
  source   = "./modules/site"
  for_each = { for name, repo in local.repositories : name => repo if repo.profile == "site" }

  name        = each.key
  description = each.value.description
  homepage    = try(each.value.homepage, null)
  topics      = each.value.topics
}

module "org_meta" {
  source   = "./modules/org-meta"
  for_each = { for name, repo in local.repositories : name => repo if repo.profile == "org-meta" }

  name        = each.key
  description = each.value.description
  homepage    = try(each.value.homepage, null)
  topics      = each.value.topics
}
