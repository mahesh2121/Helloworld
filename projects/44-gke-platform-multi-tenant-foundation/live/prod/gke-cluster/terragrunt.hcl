include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/gke-cluster" }
dependency "network" {
  config_path = "../network"
  mock_outputs = {
    vpc_self_link    = "projects/floci-local/global/networks/mock"
    subnet_self_link = "projects/floci-local/regions/us-central1/subnetworks/mock"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = {
  vpc_self_link    = dependency.network.outputs.vpc_self_link
  subnet_self_link = dependency.network.outputs.subnet_self_link
}
