include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/team-workload" }
dependency "platform" {
  config_path = "../../platform/core"
  mock_outputs = {
    vpc_id     = "projects/floci-local/global/networks/mock"
    kms_key_id = "projects/floci-local/locations/us-central1/keyRings/mock/cryptoKeys/mock"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = {
  team_name         = "analytics"
  subnet_cidr       = "10.48.2.0/24"
  shared_vpc_id     = dependency.platform.outputs.vpc_id
  shared_kms_key_id = dependency.platform.outputs.kms_key_id
}
