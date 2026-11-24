variable "oci_profile" {
  description = "Profile name in the OCI CLI configuration file"
  type        = string
  default     = "DEFAULT"
}

variable "region" {
  description = "OCI region for all resources"
  type        = string
}

variable "compartment_id" {
  description = "Tenancy OCID for the Root Compartment or the OCID of an existing dedicated Compartment"
  type        = string

  validation {
    condition     = can(regex("^ocid1\\.compartment\\.", var.compartment_id)) || can(regex("^ocid1\\.tenancy\\.", var.compartment_id))
    error_message = "compartment_id must be a compartment or tenancy OCID."
  }
}

variable "project_name" {
  description = "Name used for OCI resources"
  type        = string
  default     = "oci-service-starter"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,29}$", var.project_name))
    error_message = "project_name must contain 3 to 30 lowercase letters, numbers, or hyphens and start with a letter."
  }
}

variable "availability_domain_index" {
  description = "Zero-based availability domain index"
  type        = number
  default     = 0

  validation {
    condition     = var.availability_domain_index >= 0
    error_message = "availability_domain_index must be zero or greater."
  }
}

variable "instance_shape" {
  description = "OCI flexible Compute shape"
  type        = string
  default     = "VM.Standard.A1.Flex"

  validation {
    condition     = endswith(var.instance_shape, ".Flex")
    error_message = "instance_shape must be a flexible Compute shape ending in .Flex."
  }
}

variable "instance_ocpus" {
  description = "Number of OCPUs assigned to a flexible Compute shape"
  type        = number
  default     = 2

  validation {
    condition     = var.instance_ocpus > 0
    error_message = "instance_ocpus must be greater than zero."
  }
}

variable "instance_memory_gbs" {
  description = "Memory assigned to a flexible Compute shape, in GB"
  type        = number
  default     = 12

  validation {
    condition     = var.instance_memory_gbs > 0
    error_message = "instance_memory_gbs must be greater than zero."
  }
}

variable "boot_volume_size_gbs" {
  description = "Boot volume size in GB"
  type        = number
  default     = 100

  validation {
    condition     = var.boot_volume_size_gbs >= 50
    error_message = "boot_volume_size_gbs must be at least 50 GB."
  }
}

variable "ssh_public_key_path" {
  description = "Local path to the SSH public key installed on the Compute instance"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"

  validation {
    condition     = fileexists(pathexpand(var.ssh_public_key_path))
    error_message = "ssh_public_key_path must point to an existing OpenSSH public key file."
  }
}

variable "ssh_private_key_path" {
  description = "Local path to the SSH private key used for the generated connection command"
  type        = string
  default     = "~/.ssh/id_ed25519"

  validation {
    condition     = fileexists(pathexpand(var.ssh_private_key_path)) && !endswith(lower(var.ssh_private_key_path), ".pub")
    error_message = "ssh_private_key_path must point to an existing private key file, not a public key."
  }
}

variable "ssh_allowed_cidr" {
  description = "IPv4 CIDR allowed to connect to SSH port 22; defaults to key-only access from any IPv4 address"
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0)) && !strcontains(var.ssh_allowed_cidr, ":")
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR."
  }
}

variable "vcn_cidr" {
  description = "IPv4 CIDR for the VCN"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vcn_cidr, 0)) && !strcontains(var.vcn_cidr, ":")
    error_message = "vcn_cidr must be a valid IPv4 CIDR."
  }
}

variable "subnet_cidr" {
  description = "IPv4 CIDR for the public subnet"
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrhost(var.subnet_cidr, 0)) && !strcontains(var.subnet_cidr, ":")
    error_message = "subnet_cidr must be a valid IPv4 CIDR."
  }
}

variable "freeform_tags" {
  description = "Free-form tags applied to OCI resources"
  type        = map(string)
  default     = {}
}
