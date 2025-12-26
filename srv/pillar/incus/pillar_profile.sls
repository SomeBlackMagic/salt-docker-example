incus:
  profiles:
    # CI/CD runner profile
    ci-runner:
      ensure: present
      description: CI/CD runner with Docker support
      config:
        limits.cpu: "4"
        limits.memory: 8GB
        security.nesting: "true"
        linux.kernel_modules: "overlay,br_netfilter,nf_nat"
        raw.lxc: |
          lxc.apparmor.profile=unconfined
          lxc.mount.auto=proc:rw sys:rw cgroup:rw
          lxc.cgroup.devices.allow=a
