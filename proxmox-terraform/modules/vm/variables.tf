variable "name" {
  type        = string
  description = "VM name / hostname"
}

variable "cores" {
  type        = number
  description = "vCPU cores"
}

variable "memory" {
  type        = number
  description = "Memory in MB"
}

variable "disk" {
  type        = number
  description = "Disk size in GB"
}

variable "ip" {
  type        = string
  description = "Static IPv4 address (no prefix)"
}

variable "node_name" {
  type = string
}

variable "bridge" {
  type = string
}

variable "disk_datastore" {
  type = string
}

variable "snippet_datastore" {
  type = string
}

variable "network_gateway" {
  type = string
}

variable "network_cidr" {
  type = number
}

variable "network_dns" {
  type        = list(string)
  description = "DNS resolvers"
}

variable "ssh_public_key" {
  type = string
}

variable "template_id" {
  type        = number
  description = "VMID of the template to clone"
}
