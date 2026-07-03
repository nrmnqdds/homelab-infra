# ---------------------------------------------------------------------------
# Credentials
# ---------------------------------------------------------------------------

variable "proxmox_password" {
  type        = string
  description = "Root password (used for the provider SSH connection)"
  default     = ""
  sensitive   = true
}

variable "api_token" {
  type        = string
  description = "PVE API token in the format 'user@realm!tokenid=tokenvalue'"
  default     = ""
  sensitive   = true
}

# ---------------------------------------------------------------------------
# Shared infrastructure defaults (rarely changed)
# ---------------------------------------------------------------------------

variable "node_name" {
  type        = string
  description = "Proxmox node these resources live on"
  default     = "pve"
}

variable "bridge" {
  type        = string
  description = "Network bridge for VM/CT NICs"
  default     = "vmbr0"
}

variable "disk_datastore" {
  type        = string
  description = "Datastore for VM/CT disks"
  default     = "local-lvm"
}

variable "snippet_datastore" {
  type        = string
  description = "Datastore that holds cloud-init snippets"
  default     = "local"
}

variable "image_datastore" {
  type        = string
  description = "Datastore that holds downloaded images/templates"
  default     = "local"
}

variable "network_gateway" {
  type        = string
  description = "Default gateway for static node IPs"
  default     = "192.168.100.1"
}

variable "network_cidr" {
  type        = number
  description = "Subnet prefix length for node IPs"
  default     = 24
}

variable "network_dns" {
  type        = list(string)
  description = "DNS resolvers for VMs/CTs (local Pi first, public fallback)"
  default     = ["192.168.100.77", "1.1.1.1"]
}

# ---------------------------------------------------------------------------
# Resource definitions — add an entry here to create a VM or container.
# Map key = hostname. `ip` is required; `cores` defaults to 2.
# ---------------------------------------------------------------------------

variable "vms" {
  description = "VMs to create, keyed by hostname"
  type = map(object({
    memory = number # MB
    disk   = number # GB
    ip     = string # static IPv4, no prefix (e.g. \"192.168.1.20\")
    cores  = optional(number, 2)
  }))
  default = {}
}

variable "containers" {
  description = "LXC containers to create, keyed by hostname"
  type = map(object({
    memory = number # MB
    disk   = number # GB
    ip     = string # static IPv4, no prefix (e.g. \"192.168.1.30\")
    cores  = optional(number, 2)
    tun    = optional(bool, false) # pass /dev/net/tun (needed for Tailscale/WireGuard/VPN)
    gpu    = optional(bool, false) # pass /dev/dri nodes (Intel QuickSync transcoding)
  }))
  default = {}
}
