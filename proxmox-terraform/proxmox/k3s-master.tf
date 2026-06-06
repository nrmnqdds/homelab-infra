resource "proxmox_virtual_environment_vm" "k3s_master" {
  name        = "k3s-master"
  description = "K3s Master Node"
  node_name   = "pve"
  tags        = ["terraform", "k3s", "master"]

  # Linked clone from the Ubuntu cloud-init template (template.tf).
  clone {
    vm_id = proxmox_virtual_environment_vm.ubuntu_template.vm_id
    full  = false
  }

  cpu {
    cores   = var.master_cpu_cores
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = var.master_memory
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 20
    discard      = "on"
  }

  initialization {
    datastore_id      = "local-lvm"
    user_data_file_id = proxmox_virtual_environment_file.user_data_cloud_config.id

    ip_config {
      ipv4 {
        address = "${var.master_ip}/${var.network_cidr}"
        gateway = var.network_gateway
      }
    }
  }

  started = true
  on_boot = true
}
