# Key-only SSH on every server.

ssh_key_only:
  file.managed:
    - name: /etc/ssh/sshd_config.d/00-key-only.conf
    - source: salt://ssh/files/00-key-only.conf
    - makedirs: True
    - user: root
    - group: root
    - mode: '0644'

# The marker is only touched after a successful reload, so a failed one is
# retried on the next apply even though the drop-in has not changed.
ssh_key_only_reload:
  cmd.run:
    - name: sshd -t && systemctl reload ssh && touch /etc/ssh/.key-only-loaded
    - unless: test /etc/ssh/.key-only-loaded -nt /etc/ssh/sshd_config.d/00-key-only.conf
    - require:
      - file: ssh_key_only

# Fails the highstate if sshd would still accept anything but a key, for example
# because sshd_config no longer includes sshd_config.d.
ssh_key_only_effective:
  cmd.run:
    - name: echo 'sshd does not enforce key-only login' >&2; exit 1
    - unless: >-
        config="$(sshd -T)" &&
        echo "$config" | grep -qx 'passwordauthentication no' &&
        echo "$config" | grep -qx 'kbdinteractiveauthentication no' &&
        echo "$config" | grep -qx 'authenticationmethods publickey'
    - require:
      - cmd: ssh_key_only_reload
