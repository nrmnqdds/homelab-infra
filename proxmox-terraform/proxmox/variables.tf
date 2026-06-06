variable "k3s_token" {
  type      = string
  sensitive = true
}

variable "master_ip" {
  type = string
}

variable "network_cidr" {
  type = number
}

variable "network_gateway" {
  type = string
}

variable "master_cpu_cores" {
  type = number
}

variable "master_memory" {
  type = number
}

variable "worker_count" {
  type = number
}

variable "worker_cpu_cores" {
  type = number
}

variable "worker_memory" {
  type = number
}
