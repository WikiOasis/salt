# WikiOasis Wrapped (https://github.com/WikiOasis/Wrapped), the end-of-year
# story at wrapped.wikioasis.org, on apps-us-east-021. The code, its build and
# its migrations are deployed by slop (`slop deploy -p wrapped`); this state
# owns the machine around it, the same split as salt/tsportal.
#
# Configuration lives in pillar/wrapped; secrets in pillar/private. The vhost
# is salt/nginx/files/wrapped.conf.jinja and the schema is created by
# mariadb.wrapped_db on db-other-us-east-011.
#
# There is no worker or scheduler: sessions and the story cache are files under
# storage/, the queue is sync, and the only write the app ever does to its
# database is the yearly `wrapped:import`.

include:
  - php

{%- set p = salt['pillar.get']('wrapped', {}) %}
{%- set path = p.get('path', '/srv/wrapped') %}
{%- set import_dir = p.get('import_dir', '/srv/wrapped-import') %}
{%- set php = '/usr/bin/php' ~ salt['pillar.get']('php:version', '8.4') %}

{{ path }}:
  file.directory:
    - user: www-data
    - group: www-data
    - mode: '0755'
    - makedirs: True

wrapped-secrets:
  test.check_pillar:
    - present:
      - wrapped:app_key
      - tsportal:db_password
      - wrapped:oauth_client_id
      - wrapped:oauth_client_secret

{{ path }}/.env:
  file.managed:
    - source: salt://wrapped/files/wrapped.env.jinja
    - template: jinja
    - user: www-data
    - group: www-data
    - mode: '0640'
    - show_changes: False
    - require:
      - file: {{ path }}
      - test: wrapped-secrets

# slop excludes storage/ and bootstrap/cache from the sync, so they are only
# ever created here. Sessions and cached stories live under storage/framework.
wrapped-writable:
  file.directory:
    - names:
      - {{ path }}/storage
      - {{ path }}/storage/app
      - {{ path }}/storage/framework/cache/data
      - {{ path }}/storage/framework/sessions
      - {{ path }}/storage/framework/views
      - {{ path }}/storage/logs
      - {{ path }}/bootstrap/cache
    - user: www-data
    - group: www-data
    - mode: '0775'
    - makedirs: True
    - require:
      - file: {{ path }}

# slop runs `artisan optimize` after every deploy, which caches the .env.
# Re-cache whenever salt rewrites it (a year bump, a rotated TSPortal DB
# password) so the change takes effect without a redeploy. Skipped before the
# first deploy, when there is no artisan to run yet.
wrapped-optimize:
  cmd.run:
    - name: {{ php }} {{ path }}/artisan optimize
    - runas: www-data
    - cwd: {{ path }}
    - onlyif: test -f {{ path }}/artisan
    - onchanges:
      - file: {{ path }}/.env
    - require:
      - file: wrapped-writable

# Group-writable by www-data so anyone in the group can drop the year's .sql
# files in without sudo; the import itself runs as www-data.
{{ import_dir }}:
  file.directory:
    - user: www-data
    - group: www-data
    - mode: '2775'
    - makedirs: True
