include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/fast-bucket" }
inputs = { suffix = "unit-01" }
