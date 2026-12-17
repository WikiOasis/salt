{%- set codename = grains['oscodename'] %}
{%- set version = salt['pillar.get']('mariadb:version', '11.8.10') %}

mariadb_repo_prereqs:
  pkg.installed:
    - pkgs:
      - ca-certificates
      - curl
      - gnupg

mariadb_apt_key:
  cmd.run:
    - name: curl -fsSL https://mariadb.org/mariadb_release_signing_key.pgp -o /usr/share/keyrings/mariadb-keyring.pgp
    - creates: /usr/share/keyrings/mariadb-keyring.pgp
    - require:
      - pkg: mariadb_repo_prereqs

/etc/apt/sources.list.d/mariadb.list:
  file.managed:
    - user: root
    - group: root
    - mode: '0644'
    - contents: |
        deb [signed-by=/usr/share/keyrings/mariadb-keyring.pgp] https://archive.mariadb.org/mariadb-{{ version }}/repo/debian {{ codename }} main
    - require:
      - cmd: mariadb_apt_key

mariadb_apt_update:
  cmd.run:
    - name: apt-get update -qq
    - onchanges:
      - file: /etc/apt/sources.list.d/mariadb.list
