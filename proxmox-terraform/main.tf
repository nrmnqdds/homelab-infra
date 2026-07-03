# One module instance per map entry. Add/remove entries in terraform.tfvars.

module "vm" {
  source   = "./modules/vm"
  for_each = var.vms

  name   = each.key
  cores  = each.value.cores
  memory = each.value.memory
  disk   = each.value.disk
  ip     = each.value.ip

  node_name         = var.node_name
  bridge            = var.bridge
  disk_datastore    = var.disk_datastore
  snippet_datastore = var.snippet_datastore
  network_gateway   = var.network_gateway
  network_cidr      = var.network_cidr
  network_dns       = var.network_dns
  ssh_public_key    = file("${path.module}/ssh/ssh-key.pub")
  template_id       = proxmox_virtual_environment_vm.ubuntu_template.vm_id
}

module "ct" {
  source   = "./modules/ct"
  for_each = var.containers

  name   = each.key
  cores  = each.value.cores
  memory = each.value.memory
  disk   = each.value.disk
  ip     = each.value.ip
  tun    = each.value.tun
  gpu    = each.value.gpu

  node_name        = var.node_name
  bridge           = var.bridge
  disk_datastore   = var.disk_datastore
  network_gateway  = var.network_gateway
  network_cidr     = var.network_cidr
  network_dns      = var.network_dns
  ssh_public_key   = file("${path.module}/ssh/ssh-key.pub")
  template_file_id = proxmox_download_file.ubuntu_lxc_template.id
}
