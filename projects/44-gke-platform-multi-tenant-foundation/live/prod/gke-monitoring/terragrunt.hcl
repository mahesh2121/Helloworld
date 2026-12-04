include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/gke-monitoring" }
dependency "gke" {
  config_path  = "../gke-cluster"
  mock_outputs = { cluster_name = "mock-gke" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = { cluster_name = dependency.gke.outputs.cluster_name }
