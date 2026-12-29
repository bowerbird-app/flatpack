#!/usr/bin/env bash
# System packages and Ruby for Flatpack. Runs once per environment build, before install.
set -euo pipefail
cd /tmp

export DEBIAN_FRONTEND=noninteractive

sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  build-essential=12.10ubuntu1 \
  pkg-config=1.8.1-2build1 \
  libpq-dev=16.16-0ubuntu0.24.04.1 \
  libyaml-dev=0.2.5-1build1 \
  libssl-dev=3.0.13-0ubuntu3.18 \
  libreadline-dev=8.2-4build1 \
  zlib1g-dev=1:1.3.dfsg-3.1ubuntu2.3 \
  libffi-dev=3.4.6-1build1 \
  libvips42t64=8.15.1-1.1build4 \
  libvips-tools=8.15.1-1.1build4 \
  postgresql=16+257build1.1 \
  postgresql-contrib=16+257build1.1 \
  postgresql-16=16.16-0ubuntu0.24.04.1 \
  redis-server=5:7.0.15-1ubuntu0.24.04.6 \
  ca-certificates=20261130ubuntu0.24.04.1 \
  curl=8.5.0-2ubuntu10.17 \
  xz-utils=5.6.1+really5.4.5-1ubuntu0.4

ruby_tarball="/tmp/ruby-3.3.14-ubuntu-24.04-x64.tar.gz"
ruby_url="https://github.com/ruby/ruby-builder/releases/download/ruby-3.3.14/ruby-3.3.14-ubuntu-24.04-x64.tar.gz"
ruby_sha256="22e83e840b66c0e3c02d451d55687c71aee8fc7ce0d13f48a966f792ac3b2d5c"

curl -fsSL -o "$ruby_tarball" "$ruby_url"
echo "${ruby_sha256}  ${ruby_tarball}" | sha256sum -c -

# ruby-builder binstubs shebang this prefix, and libruby lives in its lib directory.
ruby_prefix="/opt/hostedtoolcache/Ruby/3.3.14/x64"
sudo mkdir -p "$ruby_prefix"
sudo tar -xzf "$ruby_tarball" -C "$ruby_prefix" --strip-components=1
echo "${ruby_prefix}/lib" | sudo tee /etc/ld.so.conf.d/ruby-3.3.14.conf >/dev/null
sudo ldconfig

for cmd in ruby gem bundle bundler irb rake rdbg erb racc rbs rdoc ri syntax_suggest typeprof; do
  sudo ln -sfn "${ruby_prefix}/bin/${cmd}" "/usr/local/bin/${cmd}"
done

sudo /usr/local/bin/gem install bundler -v 4.0.10 --no-document
