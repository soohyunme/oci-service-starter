data "oci_identity_availability_domains" "available" {
  compartment_id = var.compartment_id
}

data "oci_core_images" "ubuntu" {
  compartment_id           = var.compartment_id
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = var.instance_shape
  state                    = "AVAILABLE"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"

  filter {
    name   = "display_name"
    values = ["^Canonical-Ubuntu-24\\.04-(aarch64-)?[0-9]{4}\\.[0-9]{2}\\.[0-9]{2}-[0-9]+$"]
    regex  = true
  }
}

data "oci_core_private_ips" "primary" {
  ip_address = oci_core_instance.main.private_ip
  subnet_id  = oci_core_subnet.public.id

  filter {
    name   = "is_primary"
    values = ["true"]
  }
}
