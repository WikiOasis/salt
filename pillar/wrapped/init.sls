# Non-secret configuration for WikiOasis Wrapped
# (https://github.com/WikiOasis/Wrapped), the end-of-year story at
# wrapped.wikioasis.org. Runs on apps-us-east-021 behind the `wrapped` haproxy
# backend; the vhost is salt/nginx/files/wrapped.conf.jinja and the code is
# deployed by slop (`slop deploy -p wrapped`).
#
# Secrets (app_key, oauth_client_id, oauth_client_secret) live in
# pillar/private/init.sls — see pillar/private/init.sls.example for the shape.
# There is no Wrapped database password: it borrows TSPortal's user (below).
#
# Like TSPortal, PHP is not configured here: Wrapped shares the apps* php-fpm
# pool, so the version and socket come from the `php` pillar.

wrapped:
  domain: wrapped.wikioasis.org
  path: /srv/wrapped
  repo: https://github.com/WikiOasis/Wrapped.git
  rev: main

  # Which year the app shows. Bump this and apply `wrapped` on apps* once the
  # next year's export has been imported. The state re-runs `artisan
  # optimize` whenever the .env changes, so the cached config picks it up.
  year: 2026

  # /demo plays the story with the Figma mock-up data to anyone. Handy on a
  # staging copy, never wanted here.
  demo: false

  # The precomputed stats. Written once a year by `wrapped:import` from the
  # .sql files GenerateWrappedData produces on the wikis, read on every
  # request after that. mariadb.wrapped_db creates the schema and grants it to
  # TSPortal's user, which Wrapped signs in as; the user name comes from
  # pillar/tsportal db:user and the password from tsportal:db_password, so
  # there is nothing to set here for either.
  db:
    name: wrapped
    host: db-other-us-east-011.ovvin.wonet

  # Where the export's .sql files are dropped on the apps box before
  # `php artisan wrapped:import <dir>/*.sql`. Owned by www-data so the import
  # can run as the same user as the app.
  import_dir: /srv/wrapped-import

  # Sign-in is MediaWiki OAuth 2.0 against the central wiki, not Authentik:
  # Wrapped is for every editor, and the profile's `sub` is the CentralAuth id
  # the stats are keyed on. The consumer is registered at
  # Special:OAuthConsumerRegistration/propose/oauth2 on meta with the callback
  # https://wrapped.wikioasis.org/auth/callback and "User identity
  # verification only"; its id and secret are in pillar/private.
  oauth:
    base_url: https://meta.wikioasis.org/w/rest.php

  log_level: info
