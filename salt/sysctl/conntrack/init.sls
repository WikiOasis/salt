/etc/modules-load.d/nf_conntrack.conf:
  file.managed:
    - contents: nf_conntrack
    - user: root
    - group: root
    - mode: '0644'

/etc/sysctl.d/99-conntrack.conf:
  file.managed:
    - contents: |
        net.netfilter.nf_conntrack_max=131072
    - user: root
    - group: root
    - mode: '0644'

apply_conntrack_sysctl:
  cmd.run:
    - name: modprobe nf_conntrack && sysctl -p /etc/sysctl.d/99-conntrack.conf
    - onchanges:
      - file: /etc/sysctl.d/99-conntrack.conf
    - require:
      - file: /etc/modules-load.d/nf_conntrack.conf
