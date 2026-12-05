include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${dirname(find_in_parent_folders("root.hcl"))}/../catalog/modules/pubsub"
}

dependency "sa" {
  config_path = values.sa_path
  mock_outputs = {
    email = "mock@floci-local.iam.gserviceaccount.com"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}

inputs = {
  topic_name       = values.topic_name
  subscriber_email = dependency.sa.outputs.email
}
