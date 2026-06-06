# One cloud-init snippet per worker. count.index is 0-based, so node names
# are 1-based: k3s-worker-1, k3s-worker-2, ...
resource "proxmox_virtual_environment_file" "worker_cloud_config" {
  count        = var.worker_count
  content_type = "snippets"
  datastore_id = "local"
  node_name    = "pve"

  source_raw {
    data = <<-EOF
    #cloud-config
    hostname: k3s-worker-${count.index + 1}
    timezone: Asia/Kuala_Lumpur
    users:
      - default
      - name: ubuntu
        groups: [sudo]
        shell: /bin/bash
        ssh_authorized_keys:
          - ${file("${path.root}/ssh/ssh-key.pub")}
        sudo: ALL=(ALL) NOPASSWD:ALL

    package_update: true
    packages:
      - qemu-guest-agent
      - net-tools
      - curl
      - vim

    runcmd:
      - systemctl enable qemu-guest-agent
      - systemctl start qemu-guest-agent
      # Join the cluster as an agent using the master's static IP + shared token.
      - curl -sfL https://get.k3s.io | K3S_URL=https://${var.master_ip}:6443 K3S_TOKEN=${var.k3s_token} sh -
      - echo "K3s worker installation complete" > /tmp/setup.done
    EOF

    file_name = "k3s-worker-${count.index + 1}-cloud-init.yaml"
  }
}
