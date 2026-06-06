# Download the Ubuntu 24.04 (Noble) cloud image to the "local" datastore.
# Must use the "import" content type (not "iso") so Proxmox will accept it
# as the source for a VM disk via import_from.
resource "proxmox_virtual_environment_download_file" "ubuntu_cloud_image" {
  content_type = "import"
  datastore_id = "local"
  node_name    = "pve"
  # Ubuntu's .img cloud image is actually qcow2 format. The "import" content
  # type rejects the .img extension, so save it with a .qcow2 name.
  url          = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name    = "noble-server-cloudimg-amd64.qcow2"
}

# Cloud-init-ready template (VMID 9000) that k3s-master clones from.
# Built once by Terraform; the k3s_master resource makes a linked clone of it.
resource "proxmox_virtual_environment_vm" "ubuntu_template" {
  name      = "ubuntu-2404-template"
  node_name = "pve"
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

  # Import the downloaded cloud image as the boot disk.
  disk {
    datastore_id = "local-lvm"
    import_from  = proxmox_virtual_environment_download_file.ubuntu_cloud_image.id
    interface    = "scsi0"
    size         = 20
    discard      = "on"
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  # Serial console — required by Ubuntu cloud images.
  serial_device {}
}
