terraform {
  required_version = ">= 1.9.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.36"
    }
  }

  backend "gcs" {
    bucket                  = "floci-local-tfstate"
    prefix                  = "projects/13-stack-a-foundation"
    storage_custom_endpoint = "http://localhost:4588/storage/v1/"
    access_token            = "floci-local-mock-token"
  }
}
