variable "proxmox_password" {
  type        = string
  description = "Login password"
  default     = ""
  sensitive   = true
}

variable "api_token" {
  type        = string
  description = "PVE API token in the format of 'user@realm!tokenid=tokenvalue'"
  default     = ""
  sensitive   = true
}

variable "k3s_token" {
  type        = string
  description = "Pre-shared K3s cluster join token (used by both server and agents)"
  sensitive   = true
}

variable "master_ip" {
  type        = string
  description = "Static IPv4 address for the k3s master"
  default     = "192.168.1.10"
}

variable "network_cidr" {
  type        = number
  description = "Subnet prefix length for node IPs"
  default     = 24
}

variable "network_gateway" {
  type        = string
  description = "Default gateway for node networking"
  default     = "192.168.1.1"
}

variable "master_cpu_cores" {
  type        = number
  description = "vCPU cores for the master node"
  default     = 2
}

variable "master_memory" {
  type        = number
  description = "Memory (MB) for the master node (control-plane only)"
  default     = 2048
}

variable "worker_count" {
  type        = number
  description = "Number of k3s worker nodes"
  default     = 2
}

variable "worker_cpu_cores" {
  type        = number
  description = "vCPU cores per worker node"
  default     = 2
}

variable "worker_memory" {
  type        = number
  description = "Memory (MB) per worker node"
  default     = 4096
}
