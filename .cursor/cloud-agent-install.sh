#!/usr/bin/env bash
# Gem install, databases, and the Tailwind build. Idempotent. Runs on every environment build.
set -euo pipefail
[ ! -d '/agent/repos/flatpack' ] || cd '/agent/repos/flatpack' || exit $?

export PATH="/usr/local/bin:${PATH}"

sudo service postgresql start
sudo service redis-server start
sudo -u postgres psql -v ON_ERROR_STOP=1 -c "ALTER USER postgres WITH PASSWORD 'postgres';"

bundle config set --local path vendor/bundle
bundle install

(
  cd test/dummy
  bundle config set --local path vendor/bundle
  bundle install
  bundle exec rails db:prepare
  RAILS_ENV=test bundle exec rails db:prepare
  bundle exec tailwindcss -i app/assets/tailwind/application.css -o app/assets/builds/application.css
  ln -sfn application.css app/assets/builds/tailwind.css
)

(
  cd test/dummy-rails-7
  bundle config set --local path vendor/bundle
  bundle install
  bundle exec rails db:prepare
)
