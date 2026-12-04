include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/ingest-schedule" }
dependency "lake" {
  config_path  = "../lake-storage"
  mock_outputs = { buckets = { bronze-raw = "mock-bronze" } }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
dependency "dw" {
  config_path  = "../warehouse"
  mock_outputs = { dataset_id = "mock_ds" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}
inputs = {
  bronze_bucket = dependency.lake.outputs.buckets["bronze-raw"]
  dataset_id    = dependency.dw.outputs.dataset_id
}
