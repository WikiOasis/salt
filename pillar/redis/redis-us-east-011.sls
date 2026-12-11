redis:
  bind: 0.0.0.0
  maxmemory: 11gb
  maxmemory_policy: allkeys-lru
  save:
    - ""