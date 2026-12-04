include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/storage" }
dependency "iam" {
  config_path  = "../iam"
  mock_outputs = { email = "mock@floci-local.iam.gserviceaccount.com" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = { app_sa_email = dependency.iam.outputs.email }
