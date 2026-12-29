#!/bin/bash
# grafana-setup.sh — Grafana + Prometheus + Node Exporter + cAdvisor setup
# Usage: GF_PASS=yourpassword ./grafana-setup.sh
#
# What this does:
#   1. Waits for Grafana to be ready (up to 30s)
#   2. Adds Prometheus as default datasource
#   3. Imports dashboard #1860 (Node Exporter Full)
#   4. Imports dashboard #193  (Docker / cAdvisor)

set -euo pipefail

GF_PASS="${GF_PASS:?set GF_PASS}"
GF_HOST="${GF_HOST:-http://127.0.0.1:3000}"
GF_USER="${GF_USER:-admin}"
AUTH="${GF_USER}:${GF_PASS}"
PROMETHEUS_URL="${PROMETHEUS_URL:-http://127.0.0.1:9090}"

echo "[+] Waiting for Grafana at ${GF_HOST}..."
for i in $(seq 1 10); do
  if curl -sf "${GF_HOST}/api/health" 2>/dev/null | grep -q '"database": "ok"'; then
    echo "[+] Grafana ready"
    break
  fi
  sleep 3
done

echo "[+] Adding Prometheus datasource..."
curl -sf -u "$AUTH" -X POST "${GF_HOST}/api/datasources" \
  -H 'Content-Type: application/json' \
  -d "{"name":"Prometheus","type":"prometheus","url":"${PROMETHEUS_URL}","access":"proxy","isDefault":true}" \
  2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('message','ok'))" 2>/dev/null

import_dashboard() {
  local ID="$1" REV="${2:-latest}" LABEL="$3"
  local URL="https://grafana.com/api/dashboards/${ID}/revisions/${REV}/download"
  local TMP="/tmp/dash_${ID}.json"
  echo "[+] Importing dashboard #${ID} (${LABEL})..."
  curl -sf "$URL" -o "$TMP" 2>/dev/null
  local PAYLOAD
  PAYLOAD=$(python3 -c "import json; d=json.load(open('${TMP}')); d.pop('id',None); print(json.dumps({'dashboard':d,'overwrite':True,'folderId':0}))")
  curl -sf -u "$AUTH" -X POST "${GF_HOST}/api/dashboards/import" \
    -H 'Content-Type: application/json' -d "$PAYLOAD" 2>/dev/null \
    | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('status','done'))" 2>/dev/null
  rm -f "$TMP"
}

import_dashboard 1860 37  "Node Exporter Full"
import_dashboard 193  latest "Docker / cAdvisor"

echo "[+] Setup complete. Open ${GF_HOST} and login with admin / $GF_PASS"
