#!/bin/bash
# Install the official harness locally and start a Docker-compatible engine.
set -eu
root=$(cd "$(dirname "$0")" && pwd)
if [ ! -x "$root/.runtime/harbor/bin/python" ]; then
  python3 -m venv "$root/.runtime/harbor"
fi
"$root/.runtime/harbor/bin/python" -m pip install 'harbor==0.28.0'
"$root/create-linux-env.sh"
if ! docker compose version >/dev/null 2>&1; then
  if [ "$(uname -s)" != Darwin ]; then
    echo 'Install the Docker Compose plugin, then rerun this command.' >&2
    exit 2
  fi
  brew install docker-compose
  plugins="${DOCKER_CONFIG:-$HOME/.docker}/cli-plugins"
  mkdir -p "$plugins"
  if [ ! -e "$plugins/docker-compose" ]; then
    ln -s "$(brew --prefix)/opt/docker-compose/bin/docker-compose" "$plugins/docker-compose"
  fi
fi
docker compose version
"$root/.runtime/harbor/bin/harbor" --version
