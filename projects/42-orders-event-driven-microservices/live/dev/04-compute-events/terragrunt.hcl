include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/compute-events" }
dependency "security" {
  config_path  = "../01-security"
  mock_outputs = { api_sa_email = "mock@floci-local.iam.gserviceaccount.com" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
dependency "msg" {
  config_path = "../02-messaging-storage"
  mock_outputs = {
    receipts_bucket = "mock-bucket"
    orders_topic_id = "projects/floci-local/topics/mock"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
dependency "db" {
  config_path  = "../03-database"
  mock_outputs = { connection_name = "floci-local:us-central1:mock" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = {
  api_sa_email       = dependency.security.outputs.api_sa_email
  receipts_bucket    = dependency.msg.outputs.receipts_bucket
  orders_topic_id    = dependency.msg.outputs.orders_topic_id
  db_connection_name = dependency.db.outputs.connection_name
}
