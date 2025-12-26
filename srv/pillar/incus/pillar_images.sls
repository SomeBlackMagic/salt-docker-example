incus:
  images:
    ubuntu2204:
      aliases:
        - container_ubuntu_stable
        - container_ubuntu_22
      source:
        type: image
        protocol: simplestreams
        server: https://images.linuxcontainers.org
        alias: ubuntu/22.04
      auto_update: true
      public: false

    ubuntu2204-vm:
      aliases:
        - vm_ubuntu_stable
        - vm_ubuntu_22
      source:
        type: image
        protocol: simplestreams
        server: https://images.linuxcontainers.org
        alias: ubuntu/22.04/desktop/amd64
      auto_update: true
      public: false
