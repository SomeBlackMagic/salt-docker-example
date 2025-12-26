incus:
  instances:
#    web-container:
#      started: True
#      source:
#        type: image
#        alias: ubuntu_22
#      instance_type: container
#      config:
#
#        limits.cpu: "3"            # number of CPUs or CPU fraction
#        #limits.cpu.allowance:  # cgroup CPU quota, e.g. 20ms/100ms
#        #limits.cpu.priority:   # CPU scheduling priority
#        limits.memory: 3GB         # RAM limit
#        #limits.memory.swap:    # allow or forbid swap usage
#        #limits.memory.enforce: # soft/hard enforcement policy
#        #limits.memory.hugepages.*: # hugepages limits
#        #limits.processes:      # max allowed processes
#        #limits.kernel.*:       # kernel resource limits
#        #limits.disk.priority:  # block I/O priority
#        #limits.network.priority: # network QoS priority
#
#        #security.nesting:                # allow nested containers/Docker
#        #security.privileged:             # disable idmap; run container as host root
#        #security.protection.shift:       # enable shiftfs/mount-protection
#        #security.protection.syscalls:    # enable syscall filtering
#        #security.protection.uidmap:      # enable protection for idmapped mounts
#        #security.syscalls.blacklist:     # explicit syscall blacklist
#        #security.syscalls.blacklist_compat: # blacklist for legacy syscalls
#        #security.syscalls.intercept.*:   # enable syscall interception
#        #security.idmap.isolated:         # use isolated idmap
#        #security.idmap.size:             # size of idmap range
#
#        #boot.autostart:             # autostart instance on daemon boot
#        #boot.autostart.priority:    # autostart order
#        #boot.host_shutdown_timeout: # shutdown timeout before force-stop
#        #boot.stop.priority:         # stop order relative to others
#
#        #environment.*:  # environment variables passed into instance
#
#        #linux.kernel_modules: # kernel modules to load inside container
#        #linux.sysctl.*:       # sysctl configuration
#
#        #raw.idmap:     # custom IDMAP rules
#        #raw.lxc:       # direct LXC configuration overrides
#        #raw.apparmor:  # custom AppArmor rules
#
#        #cloud-init.user-data:      # cloud-init user data
#        #cloud-init.vendor-data:    # cloud-init vendor data
#        #cloud-init.network-config: # cloud-init network config
#
#        #features.gpu:            # enable GPU auto-detection/auto-attach
#        #features.storage:        # enable storage layer features
#        #features.kernel:         # enable kernel feature auto-detection
#        #features.network_policy: # enable Incus network policies
#
#        #migration.stateful:          # enable stateful snapshot/migration
#        #migration.incremental.memory: # incremental memory transfer
#
#        #user.*: # user-defined arbitrary metadata
#      devices:
#        root:
#          path: /
#          pool: default
#          type: disk
#        eth0:
#          name: eth0
#          network: incusbr0
#          type: nic
#      profiles:
#        - default
#      ephemeral: false

    master1:

      started: True
      wait_is_ready: True     # Wait for incus-agent to be ready
      ready_timeout: 600       # Wait up to 10 minutes

      wait_cloudinit: True
      cloudinit_timeout: 30  # 15 minutes for package installation
      cloudinit_check_interval: 1

      source:
        type: none
      instance_type: virtual-machine  # ISO обычно используется для VM
      config:
        security.secureboot: "False"
        
        limits.cpu: "3"             # number of virtual CPUs
        #limits.cpu.allowance:    # CPU quota
        #limits.cpu.priority:     # CPU weight
        limits.memory: 3GB           # RAM size limit
        #limits.memory.hugepages.*: # hugepages limits
        #limits.processes:        # process limit (not fully enforced in VMs)
        #limits.disk.priority:    # block I/O priority

        #security.secureboot:        # enable Secure Boot
        #security.protection.*:      # enable VM protection features
        #security.syscalls.blacklist: # ignored for VMs
        #security.syscalls.intercept.*: # ignored for VMs

        #boot.autostart:             # autostart on daemon startup
        #boot.autostart.priority:    # autostart priority
        #boot.host_shutdown_timeout: # time before forced shutdown
        #boot.stop.priority:         # stop priority
        #boot.vga.mode:              # VGA/UEFI resolution mode

        #agent.nic_config:   # allow VM agent to configure NIC
        #agent.features.*:   # enable/disable agent capabilities

        #raw.qemu:      # direct QEMU command-line overrides
        #raw.qemu.conf: # QEMU configuration block overrides

        #cloud-init.user-data:      # cloud-init user data
        #cloud-init.vendor-data:    # cloud-init vendor data
        #cloud-init.network-config: # cloud-init network config

        #migration.stateful:           # enable stateful VM migration
        #migration.incremental.memory: # incremental memory copy

        #environment.*: # environment variables for the guest agent

        #user.*: # custom user-defined metadata
        cloud-init.user-data: |
          #cloud-config
          #hostname: production-vm
          #fqdn: production-vm.example.com
          manage_etc_hosts: true
          ssh_pwauth: false
          
          package_update: false
          package_upgrade: false
          network:
            version: 2
            ethernets:
              eth0:
                dhcp4: false
                dhcp6: true
                addresses:
                  - 10.100.0.138/24
                gateway4: 10.100.0.1
                nameservers:
                  addresses: [1.1.1.1, 8.8.8.8]
            timezone: UTC
  
          users:
            - name: root
              shell: /bin/bash
              ssh_authorized_keys:
                - ssh-rsa AAAAB3NzaC1yc2EAAAADAQAB...

          write_files:
            - path: /etc/kubernetes/kubeadm.yaml
              content: |
                ---
                apiVersion: kubeadm.k8s.io/v1beta4
                kind: InitConfiguration
          
          
                patches:
                  directory: /etc/kubeadm/patches
          
                nodeRegistration:
                  criSocket: unix:///run/containerd/containerd.sock
                  kubeletExtraArgs:
                    - name: resolv-conf
                      value: /run/systemd/resolve/resolv.conf
          
                ---
                apiVersion: kubeadm.k8s.io/v1beta4
                kind: ClusterConfiguration
          
                kubernetesVersion: v1.33.7
                clusterName: immutable-cluster
          
                networking:
                  podSubnet: 10.244.0.0/16
                  serviceSubnet: 10.96.0.0/12
                  dnsDomain: cluster.local
          
                apiServer:
                  extraArgs:
                    - name: authorization-mode
                      value: Node,RBAC
                    - name: enable-admission-plugins
                      value: NodeRestriction
                  certSANs:
                    - 127.0.0.1
          
                controllerManager:
                  extraArgs:
                    - name: bind-address
                      value: 0.0.0.0
          
                scheduler:
                  extraArgs:
                    - name: bind-address
                      value: 0.0.0.0
          
                ---
                apiVersion: kubeproxy.config.k8s.io/v1alpha1
                kind: KubeProxyConfiguration
          
                mode: iptables
          
                ---
                apiVersion: kubelet.config.k8s-worker.io/v1beta1
                kind: KubeletConfiguration
          
                volumePluginDir: ""
                staticPodPath: /etc/kubernetes/manifests
          
                clusterDomain: cluster.local
                clusterDNS:
                  - 10.96.0.10
          
                cgroupDriver: systemd
                failSwapOn: true
                rotateCertificates: true
          
                podLogsDir: /var/log/pods
                containerLogMaxSize: "10Mi"
                containerLogMaxFiles: 3
      
          runcmd:
            - kubeadm config images pull
            - kubeadm init --v 5 --config /etc/kubernetes/kubeadm.yaml
            - mkdir -p /root/.kube
            - cp -i /etc/kubernetes/admin.conf /root/.kube/config

          power_state:
            mode: reboot
            condition: true
        cloud-init.vendor-data: |
          #cloud-config
          runcmd:
            - echo "Vendor data executed"
      devices:
        cloud-init:
          source: cloud-init:config
          type: disk
        iso:
          source: /var/lib/k8s_images/node-k8s-1.33.7.iso
          type: disk
          boot.priority: "10"
        root:
          path: /
          pool: default
          type: disk
          boot.priority: "2"
        eth0:
          name: eth0
          network: incus-br1
          type: nic
      profiles:
        - default
      ephemeral: false