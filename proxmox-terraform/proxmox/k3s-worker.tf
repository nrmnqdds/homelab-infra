resource "proxmox_virtual_environment_vm" "k3s_worker" {
  count       = var.worker_count
  name        = "k3s-worker-${count.index + 1}"
  description = "K3s Worker Node ${count.index + 1}"
  node_name   = "pve"
  tags        = ["terraform", "k3s", "worker"]

  # Linked clone from the same Ubuntu cloud-init template (template.tf).
  clone {
    vm_id = proxmox_virtual_environment_vm.ubuntu_template.vm_id
    full  = false
  }

  cpu {
    cores   = var.worker_cpu_cores
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = var.worker_memory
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
    user_data_file_id = proxmox_virtual_environment_file.worker_cloud_config[count.index].id

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  started = true
  on_boot = true

  # The API server must exist before agents try to join.
  depends_on = [proxmox_virtual_environment_vm.k3s_master]
}
