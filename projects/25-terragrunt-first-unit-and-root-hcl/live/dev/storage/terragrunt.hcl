include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/projects/25-terragrunt-first-unit-and-root-hcl/modules/storage"
}

inputs = {
  bucket_name = "floci-local-p25-dev-storage"
  labels = {
    env     = "dev"
    project = "p25"
  }
}
