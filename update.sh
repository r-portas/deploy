#!/usr/bin/env bash
# Pulls the latest changes, then rebuilds and restarts the app.
set -euo pipefail

# Run from the repo root regardless of where the script is invoked from
cd "$(dirname "$0")"

git pull --ff-only

# Build explicitly since the image is built from source, `up -d` alone reuses the old image.
# --pull refreshes the base images, otherwise a stale cached Bun or Alpine is reused
docker compose build --pull
docker compose up -d

# Drop the previous image, which is left dangling after a rebuild
docker image prune -f
