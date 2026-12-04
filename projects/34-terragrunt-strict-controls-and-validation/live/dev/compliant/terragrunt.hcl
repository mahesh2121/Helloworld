include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/compliant-bucket" }
inputs = { bucket_suffix = "compliant" }
