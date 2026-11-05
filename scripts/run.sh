#!/usr/bin/env bash
# Start the workshop container (Linux / macOS).  Usage:  ./run.sh   (from any folder)
# Your work is saved in ./work next to where you run this.
IMAGE="${IMAGE:-segfault610/numpy-to-silicon:latest}"
mkdir -p work
docker run -it --rm --name numpy-to-silicon \
  -p 127.0.0.1:8888:8888 -p 127.0.0.1:6080:6080 \
  -v "$PWD/work:/home/student/work" \
  "$IMAGE" "$@"
