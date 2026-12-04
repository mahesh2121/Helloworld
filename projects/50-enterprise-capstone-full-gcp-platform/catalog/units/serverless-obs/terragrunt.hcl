include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "${dirname(find_in_parent_folders("root.hcl"))}/../catalog/modules/serverless-obs" }
dependency "sec" {
  config_path  = "../foundation-security"
  mock_outputs = { app_sa_email = "mock@floci-local.iam.gserviceaccount.com" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
dependency "data" {
  config_path = "../data-messaging"
  mock_outputs = {
    lake_bucket     = "mock-bucket"
    events_topic_id = "projects/floci-local/topics/mock"
    sql_connection  = "floci-local:us-central1:mock"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = {
  env             = values.env
  alert_email     = values.alert_email
  app_sa_email    = dependency.sec.outputs.app_sa_email
  lake_bucket     = dependency.data.outputs.lake_bucket
  events_topic_id = dependency.data.outputs.events_topic_id
  sql_connection  = dependency.data.outputs.sql_connection
}
