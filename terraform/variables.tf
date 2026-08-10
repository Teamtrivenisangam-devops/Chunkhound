variable "location" {
  description = "Azure region"
  type        = string
  default     = "north central us"
}

variable "project_name" {
  description = "Short name used as a prefix for all resources"
  type        = string
  default     = "chunkhound"
}

variable "environment" {
  description = "Environment name "
  type        = string
  default     = "dev"
}

variable "admin_username" {
  description = "Linux admin username for the VM"
  type        = string
  default     = "chadmin"
}

variable "ssh_public_key_path" {
  description = "Path to the public key used for SSH auth "
  type        = string
  default     = "~/.ssh/chunkhound_vm_rsa.pub"
}

variable "vm_size" {
  description = "VM SKU. D2s is enough "
  type        = string
  default     = "Standard_B2as_v2"
}

variable "allowed_ssh_source_ip" {
  type        = string
  description = "CIDR allowed to reach the VM on port 22"
  default     = "20.205.232.212/32"
}

variable "artifact_container_name" {
  description = "Blob container that holds wheels/artifacts"
  type        = string
  default     = "artifacts"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default = {
    project = "chunkhound"
    managed_by = "terraform"
  }
}

