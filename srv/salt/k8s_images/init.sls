{% set software_version = salt['pillar.get']('k8s_images:software_version', 'v0.4.3-rc2') %}
{% set k8s_version = salt['pillar.get']('k8s_images:kube_version', '1.33.7') %}

/var/lib/k8s_images/node-k8s-{{ k8s_version }}.iso:
  file.managed:
    - source: https://github.com/SomeBlackMagic/kube-livecd/releases/download/{{ software_version }}/node-k8s-{{ k8s_version }}.iso
    - skip_verify: True
    - makedirs: True
