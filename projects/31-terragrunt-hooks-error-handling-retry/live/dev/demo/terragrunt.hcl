include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/demo" }
inputs = { project_id = "floci-local" }
