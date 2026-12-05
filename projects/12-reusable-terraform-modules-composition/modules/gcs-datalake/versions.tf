# EXPERT RULE: Child modules declare required_providers ONLY — NEVER provider {} blocks!
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 7.0"
    }
  }
}
