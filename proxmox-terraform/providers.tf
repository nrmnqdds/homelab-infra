provider "proxmox" {
  endpoint  = "https://proxmox-pve.homelab.qud:8006"
  api_token = var.api_token
  insecure  = true
  ssh {
    agent    = true
    username = "root"
    password = var.proxmox_password
  }
}
