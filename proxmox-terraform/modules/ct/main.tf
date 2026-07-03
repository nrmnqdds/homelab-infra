resource "proxmox_virtual_environment_container" "this" {
  node_name    = var.node_name
  description  = "Managed by Terraform"
  tags         = ["terraform", "ct"]
  unprivileged = true

  # Required for nested containers (Docker/containerd) to mount overlayfs
  # inside an unprivileged LXC. These match the flags already set on the live
  # containers; keep them here so Terraform doesn't try to strip them (clearing
  # keyctl requires root@pam and fails with a 403 under an API token).
  features {
    nesting = true
    keyctl  = true
  }

  cpu {
    cores = var.cores
  }

  memory {
    dedicated = var.memory
  }

  disk {
    datastore_id = var.disk_datastore
    size         = var.disk
  }

  operating_system {
    template_file_id = var.template_file_id
    type             = "ubuntu"
  }

  network_interface {
    name   = "eth0"
    bridge = var.bridge
  }

  # Expose /dev/net/tun so VPN tooling (Tailscale, WireGuard) can create a tunnel.
  dynamic "device_passthrough" {
    for_each = var.tun ? [1] : []
    content {
      path = "/dev/net/tun"
      mode = "0666"
    }
  }

  # Expose the iGPU render/card nodes for Intel QuickSync (VA-API transcoding).
  # Passthrough takes device files, not the /dev/dri directory itself.
  dynamic "device_passthrough" {
    for_each = var.gpu ? ["/dev/dri/renderD128", "/dev/dri/card0"] : []
    content {
      path = device_passthrough.value
      mode = "0666"
    }
  }

  initialization {
    hostname = var.name

    dns {
      servers = var.network_dns
    }

    ip_config {
      ipv4 {
        address = "${var.ip}/${var.network_cidr}"
        gateway = var.network_gateway
      }
    }

    user_account {
      keys = [var.ssh_public_key]
    }
  }

  started       = true
  start_on_boot = true
}
