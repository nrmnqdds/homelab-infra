resource "proxmox_virtual_environment_vm" "k3s_master" {
  name        = "k3s-master"
  description = "K3s Master Node"
  node_name   = "pve"
  tags        = ["terraform", "k3s", "master"]

  # Clone from the Ubuntu cloud-init template (created in template.tf).
  # Referencing the resource creates an implicit dependency so the
  # template is built before this VM is cloned.
  clone {
    vm_id = proxmox_virtual_environment_vm.ubuntu_template.vm_id
    full  = false
  }

  cpu {
    cores = 2
    sockets = 1
    type = "host"
  }

  memory {
    dedicated = 4096
  }

  # Networking - attach to your main bridge vmbr0
  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  # Define disk settings
  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 20
    discard      = "on"
  }

  initialization {
    ## datastore for the generated cloud-init drive (needs "images" support,
    ## which "local" lacks; local-lvm provides it)
    datastore_id     = "local-lvm"
    user_data_file_id = proxmox_virtual_environment_file.user_data_cloud_config.id

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  # Make sure VM powers on after creation
  started = true
  on_boot = true
}
