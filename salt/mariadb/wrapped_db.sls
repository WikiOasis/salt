# Schema for WikiOasis Wrapped (https://github.com/WikiOasis/Wrapped). Lives
# here next to tsportal and sal for the same reason: a small app schema with
# nothing to do with the db-c1 MediaWiki cluster. Applied to
# db-other-us-east-011 only (see salt/top.sls).
#
# Wrapped has no database user of its own: it signs in as TSPortal's
# (pillar/tsportal db:user, password tsportal:db_password), which this state
# only grants the `wrapped` schema to. Creating and rotating that user stays
# with mariadb.tsportal_db. It saves a secret, at the cost that TSPortal's
# credentials can also read and write Wrapped's stats; if that stops being
# acceptable, give Wrapped its own user here and in pillar/wrapped.
#
# ALL on the schema rather than SELECT: migrations run as this user from slop,
# and `wrapped:import` replays the export's DELETE/INSERT files with it.

include:
  - mariadb.tsportal_db

{%- set db_name = salt['pillar.get']('wrapped:db:name', 'wrapped') %}
{%- set db_user = salt['pillar.get']('tsportal:db:user', 'tsportal') %}

wrapped_db:
  cmd.run:
    - name: >
        mysql -e
        "CREATE DATABASE IF NOT EXISTS {{ db_name }} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
    - unless: >
        mysql -e "SHOW DATABASES LIKE '{{ db_name }}';" | grep -q {{ db_name }}
    - require:
      - pkg: install_mariadb
      - service: mariadb

wrapped_db_grant:
  cmd.run:
    - name: >
        mysql -e
        "GRANT ALL PRIVILEGES ON {{ db_name }}.* TO '{{ db_user }}'@'%';
        FLUSH PRIVILEGES;"
    - unless: >
        mysql -N -e "SHOW GRANTS FOR '{{ db_user }}'@'%';" | grep -qF 'GRANT ALL PRIVILEGES ON `{{ db_name }}`.*'
    - require:
      - cmd: wrapped_db
      - cmd: tsportal_db_user
