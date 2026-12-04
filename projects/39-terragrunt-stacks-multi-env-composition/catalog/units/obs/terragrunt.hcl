include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "${dirname(find_in_parent_folders("root.hcl"))}/../catalog/modules/obs" }
inputs = { env = values.env, alert_email = values.alert_email }
