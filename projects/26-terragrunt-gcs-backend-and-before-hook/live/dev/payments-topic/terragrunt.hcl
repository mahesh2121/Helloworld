include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/topic"
}

inputs = {
  topic_name = "p26-dev-payments"
}
