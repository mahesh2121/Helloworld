include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/messaging-storage" }
dependency "security" {
  config_path  = "../01-security"
  mock_outputs = { api_sa_email = "mock@floci-local.iam.gserviceaccount.com" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = { api_sa_email = dependency.security.outputs.api_sa_email }
