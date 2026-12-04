include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "envcommon" {
  path           = "${dirname(find_in_parent_folders("root.hcl"))}/live/_envcommon/pubsub-service.hcl"
  expose         = true
  merge_strategy = "deep"
}

# Deep merge adds `tier = "sandbox"` WITHOUT wiping out `service`, `env`, `team` from _envcommon!
inputs = {
  labels = {
    tier = "sandbox"
  }
}
