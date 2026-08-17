#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update -qq
sudo apt-get install -y -qq \
  git curl build-essential sqlite3 libsqlite3-dev \
  libssl-dev libreadline-dev zlib1g-dev libyaml-dev libffi-dev autoconf bison

if [ ! -d "$HOME/.rbenv" ]; then
  git clone --depth 1 https://github.com/rbenv/rbenv.git "$HOME/.rbenv"
  git clone --depth 1 https://github.com/rbenv/ruby-build.git "$HOME/.rbenv/plugins/ruby-build"
fi

export PATH="$HOME/.rbenv/bin:$PATH"
# shellcheck disable=SC1090
eval "$(rbenv init - bash)"

if ! rbenv versions --bare | grep -qx '2.0.0-p648'; then
  rbenv install -s 2.0.0-p648
fi

cd /workspace
rbenv local 2.0.0-p648

if ! gem list bundler -i -v 1.17.3 >/dev/null 2>&1; then
  gem install bundler -v 1.17.3 --no-document
fi

bundle _1.17.3_ install --without production

if [ ! -f db/development.sqlite3 ]; then
  bundle exec rake db:setup
fi
