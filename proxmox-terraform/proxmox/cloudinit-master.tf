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
      
    write_files:
      - path: /etc/systemd/system/k3s-token-dump.service
        permissions: '0644'
        content: |
          [Unit]
          Description=Dump K3s token after install
          After=k3s.service

          [Service]
          Type=oneshot
          ExecStart=/bin/bash -c 'cat /var/lib/rancher/k3s/server/node-token > /root/k3s-node-token && chmod 600 /root/k3s-node-token'
          RemainAfterExit=yes

          [Install]
          WantedBy=multi-user.target

    runcmd:
      - systemctl enable qemu-guest-agent
      - systemctl start qemu-guest-agent
      # Install K3s with some defaults
      - curl -sfL https://get.k3s.io | sh -s - --write-kubeconfig-mode 644
      # Enable our token dump service so we can get node token after install
      - systemctl enable k3s-token-dump.service
      - systemctl start k3s-token-dump.service
      - echo "K3s master installation complete" > /tmp/setup.done
    EOF

    file_name = "k3s-master-cloud-init.yaml"
  }
}
