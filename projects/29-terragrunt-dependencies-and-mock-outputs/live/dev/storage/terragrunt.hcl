include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/storage" }

# EXPERT PATTERN: dependency block with mock_outputs strictly restricted to non-apply commands!
dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    email = "mock-sa@floci-local.iam.gserviceaccount.com"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}

inputs = {
  bucket_name  = "floci-local-p29-dev-bucket"
  writer_email = dependency.iam.outputs.email
}
