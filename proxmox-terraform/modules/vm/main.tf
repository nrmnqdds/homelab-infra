# Base cloud-init for this VM: ubuntu user, SSH key, guest agent.
resource "proxmox_virtual_environment_file" "cloud_config" {
  content_type = "snippets"
  datastore_id = var.snippet_datastore
  node_name    = var.node_name

  source_raw {
    data = <<-EOF
    #cloud-config
    hostname: ${var.name}
    timezone: Asia/Kuala_Lumpur
    users:
      - default
      - name: ubuntu
        groups: [sudo]
        shell: /bin/bash
        ssh_authorized_keys:
          - ${var.ssh_public_key}
        sudo: ALL=(ALL) NOPASSWD:ALL

    package_update: true
    packages:
      - qemu-guest-agent
      - net-tools
      - curl
      - vim

    runcmd:
      - systemctl enable --now qemu-guest-agent
    EOF

    file_name = "${var.name}-cloud-init.yaml"
  }
}

resource "proxmox_virtual_environment_vm" "this" {
  name        = var.name
  description = "Managed by Terraform"
  node_name   = var.node_name
  tags        = ["terraform", "vm"]

  clone {
    vm_id = var.template_id
    full  = false
  }

  agent {
    enabled = true
  }

  cpu {
    cores   = var.cores
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = var.memory
  }

  network_device {
    bridge = var.bridge
    model  = "virtio"
  }

  disk {
    datastore_id = var.disk_datastore
    interface    = "scsi0"
    size         = var.disk
    discard      = "on"
  }

  initialization {
    datastore_id      = var.disk_datastore
    user_data_file_id = proxmox_virtual_environment_file.cloud_config.id

    dns {
      servers = var.network_dns
    }

    ip_config {
      ipv4 {
        address = "${var.ip}/${var.network_cidr}"
        gateway = var.network_gateway
      }
    }
  }

  started = true
  on_boot = true
}
