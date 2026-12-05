# Shared blueprint included by every environment's pubsub unit via `include "envcommon"`!
locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env      = local.env_vars.locals.env

  # Exposed local so child environments can override just the version ref if using Git modules!
  base_source_url = "${dirname(find_in_parent_folders("root.hcl"))}/modules/pubsub-service"
}

terraform {
  source = local.base_source_url
}

inputs = {
  topic_name           = "p32-${local.env}-notifications"
  ack_deadline_seconds = 30
  labels = {
    service = "notifications"
    env     = local.env
    team    = "messaging"
  }
}
