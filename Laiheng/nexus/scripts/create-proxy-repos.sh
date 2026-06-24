#!/usr/bin/env bash
# Creates Composer, npm, and Maven *proxy* repositories via Nexus 3 REST API.
# Note: Composer proxy repositories require Nexus Repository Pro; OSS returns 404.
# Usage:
#   export NEXUS_URL=http://127.0.0.1:8085
#   export NEXUS_USER=admin
#   export NEXUS_PASS='<initial or current admin password>'
#   ./create-proxy-repos.sh
#
# Maven repository name defaults to maven-proxy-laiheng (change MAVEN_REPO_NAME).
set -euo pipefail

NEXUS_URL="${NEXUS_URL:-http://127.0.0.1:8085}"
NEXUS_USER="${NEXUS_USER:-admin}"
NEXUS_PASS="${NEXUS_PASS:?Set NEXUS_PASS to the current Nexus admin password}"

COMPOSER_REPO="${COMPOSER_REPO:-composer-proxy-laiheng}"
NPM_REPO="${NPM_REPO:-npm-proxy-laiheng}"
MAVEN_REPO="${MAVEN_REPO:-maven-proxy-laiheng}"

NEXUS_AUTH="${NEXUS_USER}:${NEXUS_PASS}"

post_json() {
  local path="$1"
  local body="$2"
  curl -sS -w "\nHTTP:%{http_code}\n" -u "${NEXUS_AUTH}" \
    -X POST "${NEXUS_URL}${path}" \
    -H "Content-Type: application/json" \
    -d "${body}"
}

# Composer proxy -> Packagist
post_json "/service/rest/v1/repositories/composer/proxy" "$(cat <<EOF
{
  "name": "${COMPOSER_REPO}",
  "online": true,
  "storage": {
    "blobStoreName": "default",
    "strictContentTypeValidation": true
  },
  "proxy": {
    "remoteUrl": "https://repo.packagist.org",
    "contentMaxAge": 1440,
    "metadataMaxAge": 1440
  },
  "negativeCache": { "enabled": true, "timeToLive": 1440 },
  "httpClient": {
    "blocked": false,
    "autoBlock": true,
    "connectionTimeout": 20000,
    "retries": 0
  }
}
EOF
)" || true

# npm proxy -> registry.npmjs.org
post_json "/service/rest/v1/repositories/npm/proxy" "$(cat <<EOF
{
  "name": "${NPM_REPO}",
  "online": true,
  "storage": {
    "blobStoreName": "default",
    "strictContentTypeValidation": true
  },
  "proxy": {
    "remoteUrl": "https://registry.npmjs.org",
    "contentMaxAge": 1440,
    "metadataMaxAge": 1440
  },
  "negativeCache": { "enabled": true, "timeToLive": 1440 },
  "httpClient": {
    "blocked": false,
    "autoBlock": true,
    "connectionTimeout": 20000,
    "retries": 0
  }
}
EOF
)" || true

# Maven proxy -> Maven Central (custom name for coursework)
post_json "/service/rest/v1/repositories/maven/proxy" "$(cat <<EOF
{
  "name": "${MAVEN_REPO}",
  "online": true,
  "storage": {
    "blobStoreName": "default",
    "strictContentTypeValidation": true
  },
  "proxy": {
    "remoteUrl": "https://repo1.maven.org/maven2/",
    "contentMaxAge": 1440,
    "metadataMaxAge": 1440
  },
  "negativeCache": { "enabled": true, "timeToLive": 1440 },
  "httpClient": {
    "blocked": false,
    "autoBlock": true,
    "connectionTimeout": 20000,
    "retries": 0
  },
  "maven": {
    "versionPolicy": "MIXED",
    "layoutPolicy": "STRICT"
  }
}
EOF
)" || true

echo "Done. List repositories:"
curl -sS -u "${NEXUS_AUTH}" "${NEXUS_URL}/service/rest/v1/repositories" | head -c 4000
echo
