include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/service-bucket" }

feature "deploy_experimental" {
  default = false
}

# Modern Terragrunt 1.x `exclude {}` block (replaces legacy `skip = true`!)
# Fine-grained control over WHICH actions are excluded and whether dependencies are affected.
exclude {
  if                   = !feature.deploy_experimental.value
  actions              = ["all"]
  exclude_dependencies = false
}

inputs = {
  name               = "experimental-ml"
  versioning_enabled = false
}
