#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

NUCLIO_VERSION="${NUCLIO_VERSION:-1.15.19}"
NUCLIO_ARCH="${NUCLIO_ARCH:-arm64}"

echo "Starting CVAT with serverless components..."
echo "NUCLIO_VERSION=${NUCLIO_VERSION}"
echo "NUCLIO_ARCH=${NUCLIO_ARCH}"

NUCLIO_VERSION="$NUCLIO_VERSION" NUCLIO_ARCH="$NUCLIO_ARCH" \
docker compose -f docker-compose.yml -f components/serverless/docker-compose.serverless.yml up -d

echo
echo "Startup command completed."
echo "Check containers: docker ps --format \"table {{.Names}}\t{{.Status}}\" | grep -E \"cvat_|nuclio|traefik\""
echo "Check SAM state: PATH=\"$ROOT_DIR:\$PATH\" nuctl get function sam --platform local -o wide"
