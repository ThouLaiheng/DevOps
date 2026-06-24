#!/usr/bin/env bash
# Partner: run from YOUR Laravel project root (where composer.json lives).
# export NEXUS_PUBLIC_BASE=https://your-partners-host (ngrok URL or http://LAN-IP:8085), no trailing slash
set -euo pipefail
ROOT="$(pwd)"
test -f "${ROOT}/composer.json" || { echo "Run from Laravel root (composer.json missing)." >&2; exit 1; }

BASE="${NEXUS_PUBLIC_BASE:?Set NEXUS_PUBLIC_BASE (no trailing slash)}"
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

cat > "${ROOT}/.npmrc" <<EOF
registry=${BASE}/repository/${NPM_REPO}/
strict-ssl=false
EOF

echo "Partner project uses ${BASE} (composer + npm)."

