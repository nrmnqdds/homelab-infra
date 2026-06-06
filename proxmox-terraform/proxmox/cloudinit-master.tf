resource "proxmox_virtual_environment_file" "user_data_cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = "pve"

  source_raw {
    data = <<-EOF
    #cloud-config
    hostname: k3s-master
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
      # Install K3s server with a pre-shared token, static node IP, TLS SAN,
      # and a control-plane-only taint so workloads schedule on the workers.
      - curl -sfL https://get.k3s.io | sh -s - --token ${var.k3s_token} --node-ip ${var.master_ip} --tls-san ${var.master_ip} --node-taint node-role.kubernetes.io/control-plane:NoSchedule --write-kubeconfig-mode 644
      - echo "K3s master installation complete" > /tmp/setup.done
    EOF

    file_name = "k3s-master-cloud-init.yaml"
  }
}
