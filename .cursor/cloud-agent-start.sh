#!/usr/bin/env bash
# Postgres, Redis, and the Rails 8 dummy. Runs on every boot. Skips the app if it is already up.
set -euo pipefail
[ ! -d '/agent/repos/flatpack' ] || cd '/agent/repos/flatpack' || exit $?

export PATH="/usr/local/bin:${PATH}"

sudo service postgresql start
sudo service redis-server start

if ! tmux has-session -t flatpack-dev 2>/dev/null; then
  tmux new-session -d -s flatpack-dev -c /agent/repos/flatpack/test/dummy -- \
    bash -lc 'bin/dev > /tmp/flatpack-dev.log 2>&1'
fi
