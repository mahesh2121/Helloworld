include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/project-factory" }

inputs = {
  tenant_project_id = "p41-payments-dev"
  display_name      = "Payments Team Dev"
  billing_account   = "000000-AAAAAA-BBBBBB"
  team_owner        = "payments"
  env               = "dev"
  enabled_apis = [
    "storage.googleapis.com",
    "pubsub.googleapis.com",
    "secretmanager.googleapis.com",
    "run.googleapis.com",
  ]
}
