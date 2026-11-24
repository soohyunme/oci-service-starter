output "instance_id" {
  description = "OCID of the Compute instance"
  value       = oci_core_instance.main.id
}

output "public_ip" {
  description = "Reserved public IPv4 address assigned to the Compute instance"
  value       = oci_core_public_ip.main.ip_address
}

output "ssh_command" {
  description = "SSH command for the default Ubuntu user"
  value       = format("ssh -o IdentitiesOnly=yes -i %q ubuntu@%s", pathexpand(var.ssh_private_key_path), oci_core_public_ip.main.ip_address)
}

output "readiness_url" {
  description = "HTTP endpoint served by the initial Caddy configuration"
  value       = "http://${oci_core_public_ip.main.ip_address}/health"
}
