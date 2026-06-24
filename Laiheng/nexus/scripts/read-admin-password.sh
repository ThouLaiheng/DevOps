#!/usr/bin/env bash
# Prints the one-time admin password, or falls back to NEXUS_PASS if Nexus
# has already been initialized and the temp file is gone.
set -euo pipefail

if docker inspect -f '{{.State.Running}}' nexus3 >/dev/null 2>&1 \
  && docker exec nexus3 test -f /nexus-data/admin.password >/dev/null 2>&1; then
  docker exec nexus3 cat /nexus-data/admin.password
  exit 0
fi

if [[ -n "${NEXUS_PASS:-}" ]]; then
  printf '%s\n' "$NEXUS_PASS"
  exit 0
fi

echo "No admin.password file found. Nexus has likely already been initialized; set NEXUS_PASS to the current admin password." >&2
exit 1