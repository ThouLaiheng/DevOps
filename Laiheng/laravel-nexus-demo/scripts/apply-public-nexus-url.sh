#!/usr/bin/env bash
# Rewrite Composer + npm Nexus URLs for your public tunnel (ngrok / cloudflared / public IP).
# Usage: NEXUS_PUBLIC_BASE=https://abc123.ngrok-free.app ./scripts/apply-public-nexus-url.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BASE="${NEXUS_PUBLIC_BASE:?Export NEXUS_PUBLIC_BASE (no trailing slash)}"
COMPOSER_REPO="${COMPOSER_REPO:-composer-proxy-laiheng}"
NPM_REPO="${NPM_REPO:-npm-proxy-laiheng}"

cd "$ROOT"
composer config --no-interaction --json repositories "$(cat <<JSON
{
  "packagist.org": false,
  "nexus-composer": {
    "type": "composer",
    "url": "${BASE}/repository/${COMPOSER_REPO}/"
  }
}
JSON
)"
composer config --no-interaction secure-http false

cat > "$ROOT/.npmrc" <<EOF
registry=${BASE}/repository/${NPM_REPO}/
strict-ssl=false
EOF

echo "Updated composer repositories + .npmrc to use ${BASE}"
