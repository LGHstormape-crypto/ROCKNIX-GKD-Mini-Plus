#!/bin/bash
# Rebuild one package inside the build container: make docker-shell COMMAND="gkd-image/build-pkg.sh <pkg>"
export PROJECT=ROCKNIX DEVICE=RK3566 ARCH=aarch64 THREADCOUNT=4 CONCURRENCY_MAKE_LEVEL=8
./scripts/clean "$1" && ./scripts/build "$1"
