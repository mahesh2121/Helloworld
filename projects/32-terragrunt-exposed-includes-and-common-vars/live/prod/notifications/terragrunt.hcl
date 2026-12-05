include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "envcommon" {
  path           = "${dirname(find_in_parent_folders("root.hcl"))}/live/_envcommon/pubsub-service.hcl"
  expose         = true
  merge_strategy = "deep"
}

# Prod overrides only ack_deadline_seconds and merges extra labels cleanly
inputs = {
  ack_deadline_seconds = 60
  labels = {
    tier = "critical"
    sla  = "99-95"
  }
}
