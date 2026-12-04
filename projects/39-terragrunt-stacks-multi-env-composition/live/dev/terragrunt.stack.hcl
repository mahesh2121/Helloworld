locals {
  units_dir = "${dirname(find_in_parent_folders("root.hcl"))}/../catalog/units"
}

unit "networking" {
  source = "${local.units_dir}/vpc"
  path   = "networking"
  values = { env = "dev", cidr = "10.39.1.0/24" }
}

unit "data" {
  source = "${local.units_dir}/data-store"
  path   = "data"
  values = { env = "dev" }
}

unit "observability" {
  source = "${local.units_dir}/obs"
  path   = "observability"
  values = { env = "dev", alert_email = "dev-alerts@example.local" }
}
