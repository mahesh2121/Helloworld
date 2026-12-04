include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform { source = "../../../modules/secret-container" }

# NOTE: In production with Mozilla SOPS + GCP KMS, replace get_env() with:
# locals { secrets = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/secrets.enc.yaml")) }
inputs = {
  secret_id            = "p36-dev-api-key"
  seed_value           = include.root.locals.app_api_key
  manage_version_in_tf = true
}
