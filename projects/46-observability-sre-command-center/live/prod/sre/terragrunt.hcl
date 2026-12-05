include "root" { path = find_in_parent_folders("root.hcl") }
terraform { source = "../../../modules/sre-observability" }

inputs = {
  services = ["checkout", "payments", "inventory"]
  oncall_emails = {
    sre-primary   = "sre-primary@example.local"
    sre-secondary = "sre-backup@example.local"
  }
}
