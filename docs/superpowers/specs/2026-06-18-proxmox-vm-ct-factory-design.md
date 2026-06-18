# Proxmox VM/CT Factory — Design

Date: 2026-06-18

## Goal

Replace the k3s-specific Terraform with a generic, map-driven factory so that
creating a new VM or LXC container is a small edit to `terraform.tfvars` — no new
files, no copy-paste of resource blocks.

## Decisions

- **Existing k3s infra:** destroyed via `terraform destroy` for a clean slate.
- **Add pattern:** reusable `vm` and `ct` modules, instantiated with `for_each`
  over `vms` and `containers` maps defined in `terraform.tfvars`.
- **Networking:** static IP **required** per map entry. Gateway/CIDR are shared
  defaults.
- **OS:** Ubuntu 24.04 for both — cloud image for VMs, LXC template for containers.

## Repo structure

```
proxmox-terraform/
  providers.tf            # provider (endpoint, api_token) — unchanged
  versions.tf             # required_providers (bpg/proxmox 0.108.0)
  variables.tf            # creds + network defaults + vms map + containers map
  main.tf                 # for_each var.vms -> module.vm; var.containers -> module.ct
  images.tf               # downloads: Ubuntu cloud .qcow2 (VMs) + Ubuntu 24.04 LXC template (CTs)
  template.tf             # Ubuntu VM template (vmid 9000), cloned by every VM
  terraform.tfvars.example
  ssh/ssh-key.pub         # unchanged
  modules/
    vm/  { main.tf, variables.tf }
    ct/  { main.tf, variables.tf }
```

## How to add a resource

Edit `terraform.tfvars` only:

```hcl
vms = {
  app01 = { cores = 4, memory = 8192, disk = 25, ip = "192.168.1.20" }
}
containers = {
  ct01 = { cores = 2, memory = 2048, disk = 100, ip = "192.168.1.30" }
}
```

- Map key = hostname.
- `ip` required. `cores` optional (default 2). `memory` (MB) and `disk` (GB) required.
- Delete the entry → resource destroyed on next apply.

## Module interfaces

### `modules/vm`
- Linked clone of the Ubuntu VM template (vmid 9000).
- Sets cpu/memory/disk, static IPv4 via cloud-init.
- Base cloud-init: `ubuntu` user, SSH key, `qemu-guest-agent`.
- Inputs: `name`, `cores`, `memory`, `disk`, `ip`, plus shared
  (`node_name`, `gateway`, `cidr`, `disk_datastore`, `snippet_datastore`,
  `bridge`, `template_id`, `ssh_public_key`).

### `modules/ct`
- `proxmox_virtual_environment_container`, unprivileged, from the Ubuntu LXC template.
- Sets cpu/memory/rootfs disk, static IPv4, SSH key, hostname.
- Inputs mirror the VM module (`template_file_id` instead of `template_id`).

## Fixed defaults (root variables, overridable)

`node_name=pve`, `bridge=vmbr0`, `disk_datastore=local-lvm`,
`snippet_datastore=local`, `image_datastore=local`,
`network_gateway=192.168.1.1`, `network_cidr=24`.

## Starter resources

- VM `vm01`: 8GB RAM, 25GB disk, 2 cores, IP `192.168.1.20` (placeholder).
- CT `ct01`: 2GB RAM, 100GB disk, 2 cores, IP `192.168.1.30` (placeholder).

Placeholders go in `terraform.tfvars.example`; real values set in `terraform.tfvars`.

## Sequencing

1. `terraform destroy` the k3s cluster.
2. Refactor the code (delete k3s, add modules + maps).
3. `terraform init` + `terraform plan` to verify `vm01` and `ct01`.
