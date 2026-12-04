include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../../modules/labeled-bucket"
}

# Only component-specific input needed — project, env, region, labels come from hierarchy!
inputs = {
  component = "media"
}
