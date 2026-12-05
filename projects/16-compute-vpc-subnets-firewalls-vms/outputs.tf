output "vpc_self_link" {
  value = google_compute_network.vpc.self_link
}

output "vm_external_ip" {
  value = google_compute_address.web_ip.address
}

output "vm_instance_id" {
  value = google_compute_instance.web.instance_id
}
