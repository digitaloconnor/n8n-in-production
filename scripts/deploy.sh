#!/usr/bin/env bash
# Push a local workflow JSON to the n8n instance.
# Usage: ./scripts/deploy.sh <path-to-workflow.json>
set -euo pipefail

WORKFLOW_FILE="${1:?Usage: deploy.sh <path-to-workflow.json>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/../.env"

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck source=/dev/null
  source "$ENV_FILE"
fi

: "${N8N_API_KEY:?N8N_API_KEY is not set. Copy .env.example to .env and fill it in.}"
: "${N8N_BASE_URL:?N8N_BASE_URL is not set.}"

WORKFLOW_ID=$(python3 -c "import json,sys; d=json.load(open('$WORKFLOW_FILE')); print(d.get('id',''))")

# n8n API only accepts these fields — strip everything else
PAYLOAD=$(python3 -c "
import json, sys
d = json.load(open('$WORKFLOW_FILE'))
allowed = {'name', 'nodes', 'connections', 'settings', 'staticData'}
body = {k: v for k, v in d.items() if k in allowed}
# n8n API rejects unknown settings fields
allowed_settings = {'executionOrder', 'saveManualExecutions', 'callerPolicy', 'errorWorkflow', 'timezone'}
if 'settings' in body and body['settings']:
    body['settings'] = {k: v for k, v in body['settings'].items() if k in allowed_settings}
print(json.dumps(body))
")

CF_HEADERS=()
if [[ -n "${CF_ACCESS_CLIENT_ID:-}" ]]; then
  CF_HEADERS=(-H "CF-Access-Client-Id: $CF_ACCESS_CLIENT_ID" -H "CF-Access-Client-Secret: $CF_ACCESS_CLIENT_SECRET")
fi

if [[ -z "$WORKFLOW_ID" ]]; then
  echo "No 'id' field found in $WORKFLOW_FILE — creating new workflow..."
  echo "$PAYLOAD" | curl -sk -X POST \
    -H "X-N8N-API-KEY: $N8N_API_KEY" \
    -H "Content-Type: application/json" \
    "${CF_HEADERS[@]}" \
    -d @- \
    "$N8N_BASE_URL/api/v1/workflows" | python3 -c "import json,sys; d=json.load(sys.stdin); print(f\"Created: {d.get('name')} (id={d.get('id')})\")"
else
  echo "Updating workflow id=$WORKFLOW_ID..."
  echo "$PAYLOAD" | curl -sk -X PUT \
    -H "X-N8N-API-KEY: $N8N_API_KEY" \
    -H "Content-Type: application/json" \
    "${CF_HEADERS[@]}" \
    -d @- \
    "$N8N_BASE_URL/api/v1/workflows/$WORKFLOW_ID" | python3 -c "import json,sys; d=json.load(sys.stdin); print(f\"Updated: {d.get('name')} (id={d.get('id')})\")"
fi
