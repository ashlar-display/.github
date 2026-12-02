# One-time imports of the existing crate repositories; removed once applied (the history
# keeps them). Ruleset and deployment policy IDs come from the API:
#   gh api repos/ashlar-display/<repo>/rulesets --jq '.[] | "\(.id) \(.name)"'
#   gh api repos/ashlar-display/<repo>/environments/release/deployment-branch-policies --jq '.branch_policies[].id'

import {
  to = module.crate["ashlar"].github_repository.this
  id = "ashlar"
}

import {
  to = module.crate["ashlar"].github_branch.develop
  id = "ashlar:develop:main"
}

import {
  to = module.crate["ashlar"].github_branch_default.this
  id = "ashlar"
}

import {
  to = module.crate["ashlar"].github_repository_vulnerability_alerts.this
  id = "ashlar"
}

import {
  to = module.crate["ashlar"].github_repository_dependabot_security_updates.this
  id = "ashlar"
}

import {
  to = module.crate["ashlar"].github_actions_repository_permissions.this
  id = "ashlar"
}

import {
  to = module.crate["ashlar"].github_workflow_repository_permissions.this
  id = "ashlar"
}

import {
  to = module.crate["ashlar"].github_repository_ruleset.branch_protection
  id = "ashlar:25822308"
}

import {
  to = module.crate["ashlar"].github_repository_ruleset.develop_ci
  id = "ashlar:25822309"
}

import {
  to = module.crate["ashlar"].github_repository_ruleset.release_tags
  id = "ashlar:25822310"
}

import {
  to = module.crate["ashlar"].github_repository_environment.release
  id = "ashlar:release"
}

import {
  to = module.crate["ashlar"].github_repository_environment_deployment_policy.release_tags
  id = "ashlar:release:64295898"
}

import {
  to = module.crate["cartouche"].github_repository.this
  id = "cartouche"
}

import {
  to = module.crate["cartouche"].github_branch.develop
  id = "cartouche:develop:main"
}

import {
  to = module.crate["cartouche"].github_branch_default.this
  id = "cartouche"
}

import {
  to = module.crate["cartouche"].github_repository_vulnerability_alerts.this
  id = "cartouche"
}

import {
  to = module.crate["cartouche"].github_repository_dependabot_security_updates.this
  id = "cartouche"
}

import {
  to = module.crate["cartouche"].github_actions_repository_permissions.this
  id = "cartouche"
}

import {
  to = module.crate["cartouche"].github_workflow_repository_permissions.this
  id = "cartouche"
}

import {
  to = module.crate["cartouche"].github_repository_ruleset.branch_protection
  id = "cartouche:24701074"
}

import {
  to = module.crate["cartouche"].github_repository_ruleset.develop_ci
  id = "cartouche:24701076"
}

import {
  to = module.crate["cartouche"].github_repository_ruleset.release_tags
  id = "cartouche:24701077"
}

import {
  to = module.crate["cartouche"].github_repository_environment.release
  id = "cartouche:release"
}

import {
  to = module.crate["cartouche"].github_repository_environment_deployment_policy.release_tags
  id = "cartouche:release:62345910"
}

import {
  to = module.crate["concordance"].github_repository.this
  id = "concordance"
}

import {
  to = module.crate["concordance"].github_branch.develop
  id = "concordance:develop:main"
}

import {
  to = module.crate["concordance"].github_branch_default.this
  id = "concordance"
}

import {
  to = module.crate["concordance"].github_repository_vulnerability_alerts.this
  id = "concordance"
}

import {
  to = module.crate["concordance"].github_repository_dependabot_security_updates.this
  id = "concordance"
}

import {
  to = module.crate["concordance"].github_actions_repository_permissions.this
  id = "concordance"
}

import {
  to = module.crate["concordance"].github_workflow_repository_permissions.this
  id = "concordance"
}

import {
  to = module.crate["concordance"].github_repository_ruleset.branch_protection
  id = "concordance:24700847"
}

import {
  to = module.crate["concordance"].github_repository_ruleset.develop_ci
  id = "concordance:24700848"
}

import {
  to = module.crate["concordance"].github_repository_ruleset.release_tags
  id = "concordance:24700850"
}

import {
  to = module.crate["concordance"].github_repository_environment.release
  id = "concordance:release"
}

import {
  to = module.crate["concordance"].github_repository_environment_deployment_policy.release_tags
  id = "concordance:release:62345917"
}

import {
  to = module.crate["culvert"].github_repository.this
  id = "culvert"
}

import {
  to = module.crate["culvert"].github_branch.develop
  id = "culvert:develop:main"
}

import {
  to = module.crate["culvert"].github_branch_default.this
  id = "culvert"
}

import {
  to = module.crate["culvert"].github_repository_vulnerability_alerts.this
  id = "culvert"
}

import {
  to = module.crate["culvert"].github_repository_dependabot_security_updates.this
  id = "culvert"
}

import {
  to = module.crate["culvert"].github_actions_repository_permissions.this
  id = "culvert"
}

import {
  to = module.crate["culvert"].github_workflow_repository_permissions.this
  id = "culvert"
}

import {
  to = module.crate["culvert"].github_repository_ruleset.branch_protection
  id = "culvert:24701090"
}

import {
  to = module.crate["culvert"].github_repository_ruleset.develop_ci
  id = "culvert:24701092"
}

import {
  to = module.crate["culvert"].github_repository_ruleset.release_tags
  id = "culvert:24701093"
}

import {
  to = module.crate["culvert"].github_repository_environment.release
  id = "culvert:release"
}

import {
  to = module.crate["culvert"].github_repository_environment_deployment_policy.release_tags
  id = "culvert:release:62345926"
}

import {
  to = module.crate["culvert-async"].github_repository.this
  id = "culvert-async"
}

import {
  to = module.crate["culvert-async"].github_branch.develop
  id = "culvert-async:develop:main"
}

import {
  to = module.crate["culvert-async"].github_branch_default.this
  id = "culvert-async"
}

import {
  to = module.crate["culvert-async"].github_repository_vulnerability_alerts.this
  id = "culvert-async"
}

import {
  to = module.crate["culvert-async"].github_repository_dependabot_security_updates.this
  id = "culvert-async"
}

import {
  to = module.crate["culvert-async"].github_actions_repository_permissions.this
  id = "culvert-async"
}

import {
  to = module.crate["culvert-async"].github_workflow_repository_permissions.this
  id = "culvert-async"
}

import {
  to = module.crate["culvert-async"].github_repository_ruleset.branch_protection
  id = "culvert-async:24701112"
}

import {
  to = module.crate["culvert-async"].github_repository_ruleset.develop_ci
  id = "culvert-async:24701113"
}

import {
  to = module.crate["culvert-async"].github_repository_ruleset.release_tags
  id = "culvert-async:24701114"
}

import {
  to = module.crate["culvert-async"].github_repository_environment.release
  id = "culvert-async:release"
}

import {
  to = module.crate["culvert-async"].github_repository_environment_deployment_policy.release_tags
  id = "culvert-async:release:62345950"
}

import {
  to = module.crate["display-types"].github_repository.this
  id = "display-types"
}

import {
  to = module.crate["display-types"].github_branch.develop
  id = "display-types:develop:main"
}

import {
  to = module.crate["display-types"].github_branch_default.this
  id = "display-types"
}

import {
  to = module.crate["display-types"].github_repository_vulnerability_alerts.this
  id = "display-types"
}

import {
  to = module.crate["display-types"].github_repository_dependabot_security_updates.this
  id = "display-types"
}

import {
  to = module.crate["display-types"].github_actions_repository_permissions.this
  id = "display-types"
}

import {
  to = module.crate["display-types"].github_workflow_repository_permissions.this
  id = "display-types"
}

import {
  to = module.crate["display-types"].github_repository_ruleset.branch_protection
  id = "display-types:24701080"
}

import {
  to = module.crate["display-types"].github_repository_ruleset.develop_ci
  id = "display-types:24701081"
}

import {
  to = module.crate["display-types"].github_repository_ruleset.release_tags
  id = "display-types:24701082"
}

import {
  to = module.crate["display-types"].github_repository_environment.release
  id = "display-types:release"
}

import {
  to = module.crate["display-types"].github_repository_environment_deployment_policy.release_tags
  id = "display-types:release:62345921"
}

import {
  to = module.crate["hdmi-hal"].github_repository.this
  id = "hdmi-hal"
}

import {
  to = module.crate["hdmi-hal"].github_branch.develop
  id = "hdmi-hal:develop:main"
}

import {
  to = module.crate["hdmi-hal"].github_branch_default.this
  id = "hdmi-hal"
}

import {
  to = module.crate["hdmi-hal"].github_repository_vulnerability_alerts.this
  id = "hdmi-hal"
}

import {
  to = module.crate["hdmi-hal"].github_repository_dependabot_security_updates.this
  id = "hdmi-hal"
}

import {
  to = module.crate["hdmi-hal"].github_actions_repository_permissions.this
  id = "hdmi-hal"
}

import {
  to = module.crate["hdmi-hal"].github_workflow_repository_permissions.this
  id = "hdmi-hal"
}

import {
  to = module.crate["hdmi-hal"].github_repository_ruleset.branch_protection
  id = "hdmi-hal:24701103"
}

import {
  to = module.crate["hdmi-hal"].github_repository_ruleset.develop_ci
  id = "hdmi-hal:24701104"
}

import {
  to = module.crate["hdmi-hal"].github_repository_ruleset.release_tags
  id = "hdmi-hal:24701106"
}

import {
  to = module.crate["hdmi-hal"].github_repository_environment.release
  id = "hdmi-hal:release"
}

import {
  to = module.crate["hdmi-hal"].github_repository_environment_deployment_policy.release_tags
  id = "hdmi-hal:release:62345935"
}

import {
  to = module.crate["hdmi-hal-async"].github_repository.this
  id = "hdmi-hal-async"
}

import {
  to = module.crate["hdmi-hal-async"].github_branch.develop
  id = "hdmi-hal-async:develop:main"
}

import {
  to = module.crate["hdmi-hal-async"].github_branch_default.this
  id = "hdmi-hal-async"
}

import {
  to = module.crate["hdmi-hal-async"].github_repository_vulnerability_alerts.this
  id = "hdmi-hal-async"
}

import {
  to = module.crate["hdmi-hal-async"].github_repository_dependabot_security_updates.this
  id = "hdmi-hal-async"
}

import {
  to = module.crate["hdmi-hal-async"].github_actions_repository_permissions.this
  id = "hdmi-hal-async"
}

import {
  to = module.crate["hdmi-hal-async"].github_workflow_repository_permissions.this
  id = "hdmi-hal-async"
}

import {
  to = module.crate["hdmi-hal-async"].github_repository_ruleset.branch_protection
  id = "hdmi-hal-async:24701123"
}

import {
  to = module.crate["hdmi-hal-async"].github_repository_ruleset.develop_ci
  id = "hdmi-hal-async:24701124"
}

import {
  to = module.crate["hdmi-hal-async"].github_repository_ruleset.release_tags
  id = "hdmi-hal-async:24701125"
}

import {
  to = module.crate["hdmi-hal-async"].github_repository_environment.release
  id = "hdmi-hal-async:release"
}

import {
  to = module.crate["hdmi-hal-async"].github_repository_environment_deployment_policy.release_tags
  id = "hdmi-hal-async:release:62345958"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_repository.this
  id = "hdmi-hal-i2c-dev"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_branch.develop
  id = "hdmi-hal-i2c-dev:develop:main"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_branch_default.this
  id = "hdmi-hal-i2c-dev"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_repository_vulnerability_alerts.this
  id = "hdmi-hal-i2c-dev"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_repository_dependabot_security_updates.this
  id = "hdmi-hal-i2c-dev"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_actions_repository_permissions.this
  id = "hdmi-hal-i2c-dev"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_workflow_repository_permissions.this
  id = "hdmi-hal-i2c-dev"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_repository_ruleset.branch_protection
  id = "hdmi-hal-i2c-dev:24701108"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_repository_ruleset.develop_ci
  id = "hdmi-hal-i2c-dev:24701109"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_repository_ruleset.release_tags
  id = "hdmi-hal-i2c-dev:24701111"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_repository_environment.release
  id = "hdmi-hal-i2c-dev:release"
}

import {
  to = module.crate["hdmi-hal-i2c-dev"].github_repository_environment_deployment_policy.release_tags
  id = "hdmi-hal-i2c-dev:release:62345941"
}

import {
  to = module.crate["maquette"].github_repository.this
  id = "maquette"
}

import {
  to = module.crate["maquette"].github_branch.develop
  id = "maquette:develop:main"
}

import {
  to = module.crate["maquette"].github_branch_default.this
  id = "maquette"
}

import {
  to = module.crate["maquette"].github_repository_vulnerability_alerts.this
  id = "maquette"
}

import {
  to = module.crate["maquette"].github_repository_dependabot_security_updates.this
  id = "maquette"
}

import {
  to = module.crate["maquette"].github_actions_repository_permissions.this
  id = "maquette"
}

import {
  to = module.crate["maquette"].github_workflow_repository_permissions.this
  id = "maquette"
}

import {
  to = module.crate["maquette"].github_repository_ruleset.branch_protection
  id = "maquette:27810647"
}

import {
  to = module.crate["maquette"].github_repository_ruleset.develop_ci
  id = "maquette:27810660"
}

import {
  to = module.crate["maquette"].github_repository_ruleset.release_tags
  id = "maquette:27810676"
}

import {
  to = module.crate["maquette"].github_repository_environment.release
  id = "maquette:release"
}

import {
  to = module.crate["maquette"].github_repository_environment_deployment_policy.release_tags
  id = "maquette:release:67713092"
}

import {
  to = module.crate["plumbob"].github_repository.this
  id = "plumbob"
}

import {
  to = module.crate["plumbob"].github_branch.develop
  id = "plumbob:develop:main"
}

import {
  to = module.crate["plumbob"].github_branch_default.this
  id = "plumbob"
}

import {
  to = module.crate["plumbob"].github_repository_vulnerability_alerts.this
  id = "plumbob"
}

import {
  to = module.crate["plumbob"].github_repository_dependabot_security_updates.this
  id = "plumbob"
}

import {
  to = module.crate["plumbob"].github_actions_repository_permissions.this
  id = "plumbob"
}

import {
  to = module.crate["plumbob"].github_workflow_repository_permissions.this
  id = "plumbob"
}

import {
  to = module.crate["plumbob"].github_repository_ruleset.branch_protection
  id = "plumbob:24701098"
}

import {
  to = module.crate["plumbob"].github_repository_ruleset.develop_ci
  id = "plumbob:24701099"
}

import {
  to = module.crate["plumbob"].github_repository_ruleset.release_tags
  id = "plumbob:24701100"
}

import {
  to = module.crate["plumbob"].github_repository_environment.release
  id = "plumbob:release"
}

import {
  to = module.crate["plumbob"].github_repository_environment_deployment_policy.release_tags
  id = "plumbob:release:62345932"
}

import {
  to = module.crate["plumbob-async"].github_repository.this
  id = "plumbob-async"
}

import {
  to = module.crate["plumbob-async"].github_branch.develop
  id = "plumbob-async:develop:main"
}

import {
  to = module.crate["plumbob-async"].github_branch_default.this
  id = "plumbob-async"
}

import {
  to = module.crate["plumbob-async"].github_repository_vulnerability_alerts.this
  id = "plumbob-async"
}

import {
  to = module.crate["plumbob-async"].github_repository_dependabot_security_updates.this
  id = "plumbob-async"
}

import {
  to = module.crate["plumbob-async"].github_actions_repository_permissions.this
  id = "plumbob-async"
}

import {
  to = module.crate["plumbob-async"].github_workflow_repository_permissions.this
  id = "plumbob-async"
}

import {
  to = module.crate["plumbob-async"].github_repository_ruleset.branch_protection
  id = "plumbob-async:24701119"
}

import {
  to = module.crate["plumbob-async"].github_repository_ruleset.develop_ci
  id = "plumbob-async:24701121"
}

import {
  to = module.crate["plumbob-async"].github_repository_ruleset.release_tags
  id = "plumbob-async:24701122"
}

import {
  to = module.crate["plumbob-async"].github_repository_environment.release
  id = "plumbob-async:release"
}

import {
  to = module.crate["plumbob-async"].github_repository_environment_deployment_policy.release_tags
  id = "plumbob-async:release:62345955"
}

import {
  to = module.crate["spiritlevel"].github_repository.this
  id = "spiritlevel"
}

import {
  to = module.crate["spiritlevel"].github_branch.develop
  id = "spiritlevel:develop:main"
}

import {
  to = module.crate["spiritlevel"].github_branch_default.this
  id = "spiritlevel"
}

import {
  to = module.crate["spiritlevel"].github_repository_vulnerability_alerts.this
  id = "spiritlevel"
}

import {
  to = module.crate["spiritlevel"].github_repository_dependabot_security_updates.this
  id = "spiritlevel"
}

import {
  to = module.crate["spiritlevel"].github_actions_repository_permissions.this
  id = "spiritlevel"
}

import {
  to = module.crate["spiritlevel"].github_workflow_repository_permissions.this
  id = "spiritlevel"
}

import {
  to = module.crate["spiritlevel"].github_repository_ruleset.branch_protection
  id = "spiritlevel:26791076"
}

import {
  to = module.crate["spiritlevel"].github_repository_ruleset.develop_ci
  id = "spiritlevel:26791080"
}

import {
  to = module.crate["spiritlevel"].github_repository_ruleset.release_tags
  id = "spiritlevel:26791082"
}

import {
  to = module.crate["spiritlevel"].github_repository_environment.release
  id = "spiritlevel:release"
}

import {
  to = module.crate["spiritlevel"].github_repository_environment_deployment_policy.release_tags
  id = "spiritlevel:release:65920028"
}

import {
  to = module.crate["spiritlevel-async"].github_repository.this
  id = "spiritlevel-async"
}

import {
  to = module.crate["spiritlevel-async"].github_branch.develop
  id = "spiritlevel-async:develop:main"
}

import {
  to = module.crate["spiritlevel-async"].github_branch_default.this
  id = "spiritlevel-async"
}

import {
  to = module.crate["spiritlevel-async"].github_repository_vulnerability_alerts.this
  id = "spiritlevel-async"
}

import {
  to = module.crate["spiritlevel-async"].github_repository_dependabot_security_updates.this
  id = "spiritlevel-async"
}

import {
  to = module.crate["spiritlevel-async"].github_actions_repository_permissions.this
  id = "spiritlevel-async"
}

import {
  to = module.crate["spiritlevel-async"].github_workflow_repository_permissions.this
  id = "spiritlevel-async"
}

import {
  to = module.crate["spiritlevel-async"].github_repository_ruleset.branch_protection
  id = "spiritlevel-async:27844382"
}

import {
  to = module.crate["spiritlevel-async"].github_repository_ruleset.develop_ci
  id = "spiritlevel-async:28060465"
}

import {
  to = module.crate["spiritlevel-async"].github_repository_ruleset.release_tags
  id = "spiritlevel-async:28060476"
}

import {
  to = module.crate["spiritlevel-async"].github_repository_environment.release
  id = "spiritlevel-async:release"
}

import {
  to = module.crate["spiritlevel-async"].github_repository_environment_deployment_policy.release_tags
  id = "spiritlevel-async:release:68186848"
}

