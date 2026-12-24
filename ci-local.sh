#!/usr/bin/env bash
# Local CI gates (ci-cost-1 fu-41). Mirrors build.yml (`bundle install` + `bundle exec
# middleman build`) on ruby 3.0, the newest of its matrix, in Docker (the repo's own image
# is on an EOL Debian and no longer builds). Needs Docker.
set -euo pipefail
cd "$(dirname "$0")"
command -v docker >/dev/null || { echo "ci-local.sh: docker is required" >&2; exit 1; }
echo "== bundle install + middleman build (build.yml)"
docker run --rm -v "$PWD:/src:ro" ruby:3.0 bash -ec '
  a=$(uname -m); [ "$a" = aarch64 ] && a=arm64 || a=x64
  curl -fsSL https://nodejs.org/dist/v20.18.1/node-v20.18.1-linux-$a.tar.gz | tar xz -C /usr/local --strip-components=1
  cp -r /src /work && cd /work
  bundle config set deployment true
  bundle install --jobs 4 --retry 3 --quiet
  bundle exec middleman build'
