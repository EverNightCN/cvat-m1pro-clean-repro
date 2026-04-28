#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

echo "Stopping CVAT with serverless components..."
docker compose -f docker-compose.yml -f components/serverless/docker-compose.serverless.yml down

echo
echo "Shutdown command completed."
