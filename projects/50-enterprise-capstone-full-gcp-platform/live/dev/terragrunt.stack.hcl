locals { units = "${dirname(find_in_parent_folders("root.hcl"))}/../catalog/units" }

unit "foundation_security" {
  source = "${local.units}/foundation-security"
  path   = "foundation-security"
  values = { env = "dev" }
}
unit "network_gke" {
  source = "${local.units}/network-gke"
  path   = "network-gke"
  values = { env = "dev", cidr = "10.50.1.0/24" }
}
unit "data_messaging" {
  source = "${local.units}/data-messaging"
  path   = "data-messaging"
  values = { env = "dev" }
}
unit "serverless_obs" {
  source = "${local.units}/serverless-obs"
  path   = "serverless-obs"
  values = { env = "dev", alert_email = "dev-sre@example.local" }
}
