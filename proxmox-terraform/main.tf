terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
      version = "0.108.0"
    }
  }
}

# Load configuration for Proxmox environment
module "proxmox_env" {
  source = "./proxmox"
}
