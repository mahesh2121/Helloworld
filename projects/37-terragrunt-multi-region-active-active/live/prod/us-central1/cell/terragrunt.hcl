include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../../modules/regional-cell" }
dependency "global" {
  config_path = "../../global/core"
  mock_outputs = {
    sa_email = "mock@floci-local.iam.gserviceaccount.com"
    topic_id = "projects/floci-local/topics/mock"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = {
  sa_email        = dependency.global.outputs.sa_email
  global_topic_id = dependency.global.outputs.topic_id
}
