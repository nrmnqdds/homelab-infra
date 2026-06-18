resource "proxmox_virtual_environment_container" "this" {
  node_name    = var.node_name
  description  = "Managed by Terraform"
  tags         = ["terraform", "ct"]
  unprivileged = true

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
