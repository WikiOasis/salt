mariadb:
  version: 11.8.10
  datadir: /var/lib/mysql
  key_buffer_size: 128M
  max_allowed_packet: 1G
  thread_stack: 192K
  thread_cache_size: 8
  max_connections: 100
  table_cache: 64
  expire_logs_days: 10
  innodb:
    buffer_pool_size: 1G
    log_file_size: 2G
    flush_log_at_trx_commit: 1
    file_per_table: true
    snapshot_isolation: false
