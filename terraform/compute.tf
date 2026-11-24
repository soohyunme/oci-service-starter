locals {
  availability_domain  = try(data.oci_identity_availability_domains.available.availability_domains[var.availability_domain_index].name, null)
  ssh_public_key       = trimspace(file(pathexpand(var.ssh_public_key_path)))
  ssh_public_key_valid = can(regex("^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp(256|384|521)|sk-ssh-ed25519@openssh\\.com|sk-ecdsa-sha2-nistp256@openssh\\.com) [A-Za-z0-9+/]{40,}={0,2}( [^\\r\\n]+)?$", local.ssh_public_key))
  cloud_init           = file("${path.module}/templates/cloud-init.yaml")
}

resource "oci_core_instance" "main" {
  availability_domain = local.availability_domain
  compartment_id      = var.compartment_id
  display_name        = var.project_name
  shape               = var.instance_shape
  freeform_tags       = var.freeform_tags

  shape_config {
    ocpus         = var.instance_ocpus
    memory_in_gbs = var.instance_memory_gbs
  }

  source_details {
    source_type             = "image"
    source_id               = try(data.oci_core_images.ubuntu.images[0].id, null)
    boot_volume_size_in_gbs = var.boot_volume_size_gbs
  }

  create_vnic_details {
    assign_public_ip = false
    display_name     = "${var.project_name}-vnic"
    hostname_label   = "starter"
    subnet_id        = oci_core_subnet.public.id
  }

  metadata = {
    ssh_authorized_keys = local.ssh_public_key
    user_data           = base64encode(local.cloud_init)
  }

  instance_options {
    are_legacy_imds_endpoints_disabled = true
  }

  preserve_boot_volume = false

  lifecycle {
    ignore_changes = [source_details[0].source_id]

    precondition {
      condition     = var.availability_domain_index < length(data.oci_identity_availability_domains.available.availability_domains)
      error_message = "availability_domain_index is outside the available range for this region."
    }

    precondition {
      condition     = length(data.oci_core_images.ubuntu.images) > 0
      error_message = "No compatible Ubuntu 24.04 image was found for the selected shape and region."
    }

    precondition {
      condition     = local.ssh_public_key_valid
      error_message = "ssh_public_key_path must point to an OpenSSH public key, not a private key."
    }
  }
}
