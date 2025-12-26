incus:
  # ====================================================================
  # Networks
  # ====================================================================
  # Define Incus networks with full configuration support
  networks:
    # Bridge network example
    incus-br1:
      network_type: bridge
      description: Main bridge network for containers
      config:
        # IPv4 configuration
        ipv4.address: 10.100.0.1/24
        ipv4.nat: "true"
        ipv4.dhcp: "true"
        ipv4.dhcp.ranges: 10.100.0.100-10.100.0.200

        # IPv6 configuration
        ipv6.address: fd42:1234:5678::1/64
        ipv6.nat: "true"
        ipv6.dhcp: "true"

        # DNS configuration
        dns.domain: incus.local
        dns.mode: managed

        # Bridge specific
        bridge.driver: native
        bridge.mtu: "1500"