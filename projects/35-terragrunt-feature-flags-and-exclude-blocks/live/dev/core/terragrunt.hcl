include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/service-bucket" }

# Modern Terragrunt 1.x feature flag — overridable via CLI `--feature enable_versioning=true`!
feature "enable_versioning" {
  default = false
}

inputs = {
  name               = "core"
  versioning_enabled = feature.enable_versioning.value
}
