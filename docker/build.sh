#!/usr/bin/env bash
# Build (and optionally push) the workshop image.
#   docker/build.sh            build  segfault610/numpy-to-silicon:{TAG,latest}
#   docker/build.sh --push     build + push to Docker Hub (needs `docker login`)
set -euo pipefail
REPO="${REPO:-segfault610/numpy-to-silicon}"
TAG="${TAG:-$(date +%Y.%m)}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

[ -d "$ROOT/docker/.pdk/sky130A" ] || "$ROOT/docker/fetch_pdk.sh"
docker build --build-arg VERSION="$TAG" -f "$ROOT/docker/Dockerfile" -t "$REPO:$TAG" -t "$REPO:latest" "$ROOT"
docker images "$REPO"

if [ "${1:-}" = "--push" ]; then
  docker push "$REPO:$TAG"
  docker push "$REPO:latest"
  echo "pushed: https://hub.docker.com/r/$REPO"
fi
