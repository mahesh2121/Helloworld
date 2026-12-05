include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${dirname(find_in_parent_folders("root.hcl"))}/../catalog/modules/service-account"
}

inputs = {
  account_id   = values.account_id
  display_name = values.display_name
}
