include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/app-config" }
dependency "iam" {
  config_path  = "../iam"
  mock_outputs = { email = "mock@floci-local.iam.gserviceaccount.com" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
dependency "kms" {
  config_path  = "../kms"
  mock_outputs = { key_id = "projects/floci-local/locations/us-central1/keyRings/mock/cryptoKeys/mock" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
dependency "storage" {
  config_path  = "../storage"
  mock_outputs = { bucket_name = "mock-bucket" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
dependency "pubsub" {
  config_path  = "../pubsub"
  mock_outputs = { topic_name = "mock-topic" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = {
  app_sa_email = dependency.iam.outputs.email
  kms_key_id   = dependency.kms.outputs.key_id
  bucket_name  = dependency.storage.outputs.bucket_name
  topic_name   = dependency.pubsub.outputs.topic_name
}
