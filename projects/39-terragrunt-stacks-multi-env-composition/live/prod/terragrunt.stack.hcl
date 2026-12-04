locals {
  units_dir = "${dirname(find_in_parent_folders("root.hcl"))}/../catalog/units"
}

unit "networking" {
  source = "${local.units_dir}/vpc"
  path   = "networking"
  values = { env = "prod", cidr = "10.39.10.0/24" }
}

unit "data" {
  source = "${local.units_dir}/data-store"
  path   = "data"
  values = { env = "prod" }
}

unit "observability" {
  source = "${local.units_dir}/obs"
  path   = "observability"
  values = { env = "prod", alert_email = "sre-pager@example.local" }
}
