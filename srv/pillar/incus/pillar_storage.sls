incus:
  # ======================================================================
  # Storage Pools Configuration
  # ======================================================================
  storage_pools:
    # Directory-based storage pool
    local:
      ensure: present  # present or absent
      driver: dir
      config:
        source: /var/lib/incus/storage-pools/local
      description: Local directory storage pool