# Ubuntu 24.04 (Noble) cloud image — source disk for the VM template.
# Saved with a .qcow2 name because the "import" content type rejects .img,
# even though Ubuntu's cloud image is qcow2 underneath.
resource "proxmox_virtual_environment_download_file" "ubuntu_cloud_image" {
  content_type = "import"
  datastore_id = var.image_datastore
  node_name    = var.node_name
  url          = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name    = "noble-server-cloudimg-amd64.qcow2"
}

# Ubuntu 24.04 LXC template — base rootfs for containers.
# Bump the version suffix if Proxmox publishes a newer build.
resource "proxmox_virtual_environment_download_file" "ubuntu_lxc_template" {
  content_type = "vztmpl"
  datastore_id = var.image_datastore
  node_name    = var.node_name
  url          = "http://download.proxmox.com/images/system/ubuntu-24.04-standard_24.04-2_amd64.tar.zst"
}
