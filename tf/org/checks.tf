# Settings the provider cannot read with a read-only GitHub App (the drift job's): through
# the REST API such an App sees the merge settings as null and the bypass actors not at
# all. GraphQL shows it the merge settings and how many bypass actors a ruleset has, so
# one query covers every repository, and a mismatch is a warning, not a failed plan.

locals {
  # Expected values, from the profiles: repository => settings under their GraphQL names.
  check_merge_settings = merge(
    { for name, repo in module.crate : name => repo.merge_settings },
    { for name, repo in module.site : name => repo.merge_settings },
    { for name, repo in module.org_meta : name => repo.merge_settings },
  )
  # Repository => { ruleset, count } for the crates' "Develop CI".
  check_bypass = { for name, repo in module.crate : name => repo.develop_ci_bypass }

  check_repositories = sort(keys(local.check_merge_settings))
  check_fields       = sort(keys(local.check_merge_settings[local.check_repositories[0]]))

  # One aliased field per repository (r0, r1, ...), in check_repositories order.
  check_query = "query { ${join(" ", [
    for i, name in local.check_repositories :
    "r${i}: repository(owner: \"ashlar-display\", name: ${jsonencode(name)}) { ${join(" ", local.check_fields)} rulesets(first: 20) { nodes { name bypassActors { totalCount } } } }"
  ])} }"
}

# Read during the plan like any data source, outside the check: a data source scoped to a
# check block is listed in every plan, response included. An HTTP error status does not
# fail the plan (the check reports it); a failed connection does.
data "http" "settings" {
  url    = "https://api.github.com/graphql"
  method = "POST"
  request_headers = {
    Authorization = "Bearer ${var.github_token}"
    Content-Type  = "application/json"
  }
  request_body = jsonencode({ query = local.check_query })
}

check "settings" {
  # The mismatches are listed in the message; the condition is that there are none.
  assert {
    condition = length(flatten([
      for i, name in local.check_repositories : concat(
        [
          for field, expected in local.check_merge_settings[name] : field
          if try(jsondecode(data.http.settings.response_body).data["r${i}"][field], null) != expected
        ],
        [
          for ruleset in try([local.check_bypass[name]], []) : ruleset.ruleset
          if try(one([
            for r in jsondecode(data.http.settings.response_body).data["r${i}"].rulesets.nodes : r.bypassActors.totalCount
            if r.name == ruleset.ruleset
          ]), null) != ruleset.count
        ],
      )
    ])) == 0
    error_message = "Settings differ (GraphQL query: HTTP ${data.http.settings.status_code}):\n${join("\n", flatten([
      for i, name in local.check_repositories : concat(
        [
          for field, expected in local.check_merge_settings[name] :
          "${name}: ${field} is ${jsonencode(try(jsondecode(data.http.settings.response_body).data["r${i}"][field], null))}, expected ${jsonencode(expected)}"
          if try(jsondecode(data.http.settings.response_body).data["r${i}"][field], null) != expected
        ],
        [
          for ruleset in try([local.check_bypass[name]], []) :
          "${name}: \"${ruleset.ruleset}\" has ${jsonencode(try(one([for r in jsondecode(data.http.settings.response_body).data["r${i}"].rulesets.nodes : r.bypassActors.totalCount if r.name == ruleset.ruleset]), null))} bypass actors, expected ${ruleset.count}"
          if try(one([
            for r in jsondecode(data.http.settings.response_body).data["r${i}"].rulesets.nodes : r.bypassActors.totalCount
            if r.name == ruleset.ruleset
          ]), null) != ruleset.count
        ],
      )
    ]))}"
  }
}
