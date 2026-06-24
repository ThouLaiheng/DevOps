#!/usr/bin/env bash
set -euo pipefail
N="${NEXUS_URL:-http://127.0.0.1:8085}"
echo "Waiting for Nexus at ${N} ..."
for i in $(seq 1 120); do
  if curl -sf -o /dev/null "${N}/service/rest/v1/status/writable" 2>/dev/null; then
    echo "Nexus is up."
    exit 0
  fi
  sleep 3
done
echo "Timeout waiting for Nexus." >&2
exit 1
