#!/usr/bin/env bash
# Builds, tests and packages the committed version for Linux in a container: linux-box.sh VERSION. Needs podman.
set -euo pipefail
cd "$(dirname "$0")/.."
podman build -q -t leporello-build -f packaging/Containerfile packaging >/dev/null
mkdir -p dist
git archive HEAD | podman run --rm -i -v "$PWD/dist:/out" leporello-build bash -euc '
  mkdir /src && tar x -C /src && cd /src
  ./install.sh
  (cd app && blood test) & tests=$!
  python3 tools/smoke.py build/leporello
  wait $tests
  packaging/linux.sh "$1"
  cp dist/* /out/' _ "$1"
