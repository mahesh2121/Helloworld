# Modern Terragrunt 1.x Explicit Stack!
# Declares two reusable catalog units from ONE concise 20-line file!
locals {
  catalog_dir = "${dirname(find_in_parent_folders("root.hcl"))}/../catalog"
}

unit "service_account" {
  source = "${local.catalog_dir}/units/service-account"
  path   = "service-account"
  values = {
    account_id   = "p38-dev-reporting"
    display_name = "P38 Dev Reporting Stack SA"
  }
}

unit "pubsub" {
  source = "${local.catalog_dir}/units/pubsub"
  path   = "pubsub"
  values = {
    topic_name = "p38-dev-reporting-events"
    sa_path    = "../service-account"
  }
}
