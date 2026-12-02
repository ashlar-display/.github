# One-time imports of the existing repositories; removed once applied (the history keeps
# them). Ruleset and deployment policy IDs come from the API:
#   gh api repos/ashlar-display/<repo>/rulesets --jq '.[] | "\(.id) \(.name)"'
#   gh api repos/ashlar-display/<repo>/environments/release/deployment-branch-policies --jq '.branch_policies[].id'

import {
  to = module.crate["piaf"].github_repository.this
  id = "piaf"
}

import {
  to = module.crate["piaf"].github_branch.develop
  id = "piaf:develop:main"
}

import {
  to = module.crate["piaf"].github_branch_default.this
  id = "piaf"
}

import {
  to = module.crate["piaf"].github_repository_vulnerability_alerts.this
  id = "piaf"
}

import {
  to = module.crate["piaf"].github_repository_dependabot_security_updates.this
  id = "piaf"
}

import {
  to = module.crate["piaf"].github_actions_repository_permissions.this
  id = "piaf"
}

import {
  to = module.crate["piaf"].github_workflow_repository_permissions.this
  id = "piaf"
}

import {
  to = module.crate["piaf"].github_repository_ruleset.branch_protection
  id = "piaf:24701070"
}

import {
  to = module.crate["piaf"].github_repository_ruleset.develop_ci
  id = "piaf:24701071"
}

import {
  to = module.crate["piaf"].github_repository_ruleset.release_tags
  id = "piaf:24701072"
}

import {
  to = module.crate["piaf"].github_repository_environment.release
  id = "piaf:release"
}

import {
  to = module.crate["piaf"].github_repository_environment_deployment_policy.release_tags
  id = "piaf:release:62345907"
}
