variable "name" {
  type        = string
  description = "Container name / hostname"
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
  description = "Root filesystem size in GB"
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

variable "tun" {
  type        = bool
  description = "Pass /dev/net/tun into the container (Tailscale/WireGuard/VPN)"
  default     = false
}

variable "gpu" {
  type        = bool
  description = "Pass /dev/dri render/card nodes into the container (Intel QuickSync)"
  default     = false
}

variable "ssh_public_key" {
  type = string
}

variable "template_file_id" {
  type        = string
  description = "File ID of the LXC template to provision from"
}
