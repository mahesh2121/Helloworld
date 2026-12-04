include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/blue-green-run" }

feature "active_color" {
  default = "blue"
}

inputs = {
  active_color  = feature.active_color.value
  blue_release  = "v1-4-0"
  green_release = "v1-5-0-rc1"
}
