incus:
  enable: True
  repo:
    enable: True
  pkg:
    deps:
      - bridge-utils
      - gdisk
      - thin-provisioning-tools
  global:
    lxcfs:
      enable: True

  server_settings:
    config:
      # ------------------------------------------------------------------
      # Core Settings (core.*)
      # ------------------------------------------------------------------
      # HTTPS API server configuration
      core.https_address: "[::]:8443"                    # Listen address for HTTPS (IPv6/IPv4)
      # core.https_address: "0.0.0.0:8443"              # IPv4 only
      # core.https_address: "192.168.1.100:8443"        # Specific interface
