include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/project-factory" }

inputs = {
  tenant_project_id = "p41-search-dev"
  display_name      = "Search Team Dev"
  billing_account   = "000000-AAAAAA-BBBBBB"
  team_owner        = "search"
  env               = "dev"
  enabled_apis = [
    "storage.googleapis.com",
    "bigquery.googleapis.com",
    "logging.googleapis.com",
  ]
}
