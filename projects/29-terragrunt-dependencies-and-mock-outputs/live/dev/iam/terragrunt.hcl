include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/iam" }

inputs = {
  account_id = "p29-dev-writer"
}
