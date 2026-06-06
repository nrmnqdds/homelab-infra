terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.108.0"
    }
  }
}

# Load configuration for Proxmox environment
module "proxmox_env" {
  source = "./proxmox"

  k3s_token        = var.k3s_token
  master_ip        = var.master_ip
  network_cidr     = var.network_cidr
  network_gateway  = var.network_gateway
  master_cpu_cores = var.master_cpu_cores
  master_memory    = var.master_memory
  worker_count     = var.worker_count
  worker_cpu_cores = var.worker_cpu_cores
  worker_memory    = var.worker_memory
}
