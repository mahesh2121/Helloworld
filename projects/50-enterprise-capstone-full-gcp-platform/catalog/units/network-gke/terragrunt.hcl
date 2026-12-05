include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "${dirname(find_in_parent_folders("root.hcl"))}/../catalog/modules/network-gke" }
dependency "sec" {
  config_path  = "../foundation-security"
  mock_outputs = { app_sa_email = "mock@floci-local.iam.gserviceaccount.com" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = {
  env          = values.env
  cidr         = values.cidr
  app_sa_email = dependency.sec.outputs.app_sa_email
}
