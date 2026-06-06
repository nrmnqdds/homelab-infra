# k3s Cluster on Proxmox — Design

**Date:** 2026-06-06
**Status:** Draft — awaiting review
**Goal:** Extend the existing `proxmox-terraform` setup to provision a k3s cluster with **1 master and 2 workers**.

---

## 1. Current state

The repo already provisions a working **k3s master**:

- `proxmox/template.tf` — downloads the Ubuntu 24.04 cloud image and builds a cloud-init-ready template VM (VMID 9000).
- `proxmox/cloudinit-master.tf` — cloud-init snippet that installs k3s and dumps the auto-generated node-token to `/root/k3s-node-token`.
- `proxmox/k3s-master.tf` — clones the template, **DHCP** networking, installs k3s server.
- `main.tf` / `providers.tf` / `variables.tf` — module wiring and the Proxmox provider.

**Gap:** No workers. To add them, each worker needs the master's **IP** and the **join token** at boot. Today both are only knowable *after* the master boots (DHCP address + randomly generated token), which doesn't fit cloud-init.

## 2. Chosen approach

**Static master IP + pre-shared token.**

- The master gets a **fixed static IP** (via cloud-init), so workers know where the API server lives.
- A **pre-shared token** (single secret variable) is passed to both the master (`--token`) and every worker (`K3S_TOKEN`). No post-boot reads, no Terraform ordering hacks — fully declarative.
- **Workers stay on DHCP** — their addresses don't need to be known by anything.

Rejected alternatives:

- *DHCP + read master IP via guest agent* — extra moving parts, fragile boot ordering.
- *Static IPs for all nodes* — unnecessary for workers in this setup; can revisit later.

## 3. Variables (`variables.tf`)

| Variable | Type | Default | Purpose |
|---|---|---|---|
| `k3s_token` | string (sensitive) | — (required) | Pre-shared cluster join secret |
| `master_ip` | string | `192.168.1.10` | Master static IP |
| `network_cidr` | number | `24` | Subnet prefix length |
| `network_gateway` | string | `192.168.1.1` | Default gateway |
| `master_cpu_cores` | number | `2` | vCPUs for the master |
| `master_memory` | number | `2048` | RAM (MB) for the master (control-plane only) |
| `worker_count` | number | `2` | Number of worker nodes |
| `worker_cpu_cores` | number | `2` | vCPUs per worker |
| `worker_memory` | number | `4096` | RAM (MB) per worker |

These are threaded into the `./proxmox` module via `main.tf`.

## 4. Master changes

**`cloudinit-master.tf`**
- Install k3s with the pre-shared token and TLS SANs:
  ```
  curl -sfL https://get.k3s.io | sh -s - \
    --token <k3s_token> \
    --node-ip <master_ip> \
    --tls-san <master_ip> \
    --node-taint node-role.kubernetes.io/control-plane:NoSchedule \
    --write-kubeconfig-mode 644
  ```
- **Taint the master** so workload pods only schedule on workers (control-plane-only). Reversible later by removing the flag/taint.
- **Remove** the `k3s-token-dump` systemd service — no longer needed now that the token is pre-shared.

**`k3s-master.tf`**
- Change `ip_config` from `dhcp` to static: `<master_ip>/<network_cidr>` with `gateway = <network_gateway>`.
- Replace the hardcoded `cpu`/`memory` blocks with `var.master_cpu_cores` / `var.master_memory` (defaults: 2 cores / **2048 MB**, right-sized for control-plane-only).

## 5. Workers (new files)

**`cloudinit-worker.tf`**
- One cloud-init snippet per worker using `count = var.worker_count`.
- Hostname templated per index: `k3s-worker-1`, `k3s-worker-2`, …
- Same base packages and SSH key as the master.
- Agent install:
  ```
  curl -sfL https://get.k3s.io | \
    K3S_URL=https://<master_ip>:6443 K3S_TOKEN=<k3s_token> sh -
  ```

**`k3s-worker.tf`**
- `count = var.worker_count` VMs, each cloning the same Ubuntu template.
- DHCP networking, sizing from `worker_cpu_cores` / `worker_memory`.
- Disk: **20 GB fixed** per worker (matches master; hardcoded, no variable).
- Each worker attaches its matching cloud-init snippet (by index).
- Tags: `["terraform", "k3s", "worker"]`.
- `depends_on` the master VM so the API server exists before agents try to join.

## 6. Open questions / decisions to confirm

These use recommended defaults in this draft — confirm or change on review:

1. **Workers on DHCP** (vs. static IPs). *Recommended: DHCP.*
2. **Worker sizing = 2 cores / 4 GB each** (same as master). *Recommended.*
3. **Remove the token-dump service** from the master. *Recommended, since the token is now pre-shared.*

## 7. Ingress & future Tailscale integration

- **Ingress controller:** the master keeps k3s's **built-in Traefik** (not disabled). This is the reverse proxy. No nginx.
- **Tailscale domains (planned follow-up — NOT in this plan):** a later sub-project will deploy the **Tailscale Kubernetes Operator** into the cluster, giving services MagicDNS names like `https://<app>.<tailnet>.ts.net` with automatic Let's Encrypt TLS, driven by Ingress annotations on top of Traefik. Needs a Tailscale OAuth client/auth key as a cluster secret.
- **Compatibility:** the cluster design here requires **no changes** to support that — the operator and Ingress resources are Kubernetes-layer objects deployed after the cluster is up. This is captured so the follow-up has a clear starting point.

## 8. Out of scope (YAGNI)

- High-availability / multiple master nodes.
- Automatic kubeconfig retrieval to the local machine.
- Load balancer / MetalLB, storage classes.
- Tailscale operator + Ingress resources (deferred to the follow-up sub-project above).
- Worker autoscaling.
