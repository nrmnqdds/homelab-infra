# Cloud-init-ready VM template (VMID 9000). Every VM is a linked clone of this.
# Built once by Terraform from the downloaded Ubuntu cloud image.
resource "proxmox_virtual_environment_vm" "ubuntu_template" {
  name      = "ubuntu-2404-template"
  node_name = var.node_name
  vm_id     = 9000
  template  = true
  started   = false
  tags      = ["terraform", "template"]

  agent {
    enabled = true
  }

  operating_system {
    type = "l26"
  }

  cpu {
    cores   = 2
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = 2048
  }

  scsi_hardware = "virtio-scsi-pci"

  disk {
    datastore_id = var.disk_datastore
    import_from  = proxmox_virtual_environment_download_file.ubuntu_cloud_image.id
    interface    = "scsi0"
    size         = 20
    discard      = "on"
  }

  network_device {
    bridge = var.bridge
    model  = "virtio"
  }

  # Serial console — required by Ubuntu cloud images.
  serial_device {}
}
