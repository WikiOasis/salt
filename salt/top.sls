base:
  '*':
    - base
    - users
    - snoopy
    - motd
    - monitoring.nrpe
    - monitoring.nrpe_common
    - monitoring.nrpe_salt
    - monitoring.node_exporter
    - monitoring.otelcol
    - mwdeploy.retire_shim
    - sysctl.swappiness
    - sal.client
  'apps*':
    - php
    - nginx
    - sentry_relay
    - tsportal
    - wrapped
    - wikioasis_support
    - slop.user
    - monitoring.nrpe_nginx
    - monitoring.nrpe_wikioasis_support
    - monitoring.nrpe_php
    - monitoring.phpfpm_exporter
    - monitoring.phpopcache_exporter
  'auth*':
    - authentik
    - monitoring.nrpe_authentik
  'db*':
    - mariadb
    - mariadb.monitoring_user
    - mariadb.prometheus_user
    - mariadb.backup
    - mariadb.nrpe_backup
    - monitoring.mysqld_exporter
  'db-other-us-east-011*':
    - mariadb.tsportal_db
    - mariadb.wrapped_db
    - mariadb.wikioasis_support_db
    - mariadb.sal_db
  'metal*':
    - metal
    - monitoring.nrpe_metal
  'proxy*':
    - haproxy
    - sysctl.conntrack
    - monitoring.nrpe_haproxy
    - monitoring.haproxy_exporter
    - mwdeploy.retire_proxy
  'monitoring*':
    - monitoring
    - monitoring.director
    - monitoring.nrpe_nginx
    - monitoring.prometheus
    - monitoring.grafana
    - monitoring.statsd_exporter
    - monitoring.cloudflare_exporter
    - incidentio_sync
  'staging*':
    - mediawiki
    - slop.master
    - mwdeploy.retire_rsyncd

  'mw* or mediawiki* or task* or staging* or apps*':
    - match: compound
    - slop
    - mwdeploy.retire_legacy

  'mw*':
    - mediawiki.target

  'mw* or staging*':
    - match: compound
    - php
    - nginx
    - sentry_relay
    - monitoring.nrpe_nginx
    - monitoring.nrpe_php
    - monitoring.nrpe_mediawiki
    - monitoring.phpfpm_exporter
    - monitoring.phpopcache_exporter
  'task*':
    - php
    - nginx
    - sentry_relay
    - mediawiki.target
    - mediawiki.jobrunner
    - fandom_import
    - monitoring.nrpe_nginx
    - monitoring.nrpe_php
    - monitoring.phpfpm_exporter
    - monitoring.phpopcache_exporter

  'opensearch*':
    - opensearch
    - monitoring.nrpe_opensearch
    - monitoring.opensearch_exporter
  'redis*':
    - redis
    - monitoring.nrpe_redis
    - monitoring.redis_exporter
  'salt*':
    - monitoring.nrpe_salt_master
    - mwdeploy.retire_portal
    - sal.server
    - monitoring.nrpe_sal_server
  '*-us-east-0[0-9][0-9]*':
    - metal.vm_ipv6
