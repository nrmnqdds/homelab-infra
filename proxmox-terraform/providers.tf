provider "proxmox" {
  endpoint = "https://proxmox-pve.homelab.qud:8006"
  # Privileged LXC operations (feature flags keyctl/fuse/mknod, device_passthrough)
  # are restricted by PVE to the literal root@pam user. API tokens authenticate as
  # "root@pam!token" and are rejected with a 403, so we use password (ticket) auth.
  username = "root@pam"
  password = var.proxmox_password
  insecure = true
  ssh {
    agent    = true
    username = "root"
    password = var.proxmox_password
  }
}
