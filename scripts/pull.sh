#!/usr/bin/env bash
# Pull a workflow from n8n and save it locally.
# Usage: ./scripts/pull.sh <workflow-id> <category> <workflow-name>
# Example: ./scripts/pull.sh abc123 secops email-phishing-detection
set -euo pipefail

WORKFLOW_ID="${1:?Usage: pull.sh <workflow-id> <category> <workflow-name>}"
CATEGORY="${2:?Provide a category folder, e.g. secops or support}"
WORKFLOW_NAME="${3:?Provide a kebab-case name, e.g. email-phishing-detection}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/../.env"
OUTPUT_DIR="$SCRIPT_DIR/../workflows/$CATEGORY"

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck source=/dev/null
  source "$ENV_FILE"
fi

: "${N8N_API_KEY:?N8N_API_KEY is not set. Copy .env.example to .env and fill it in.}"
: "${N8N_BASE_URL:?N8N_BASE_URL is not set.}"

mkdir -p "$OUTPUT_DIR"
OUTPUT_FILE="$OUTPUT_DIR/$WORKFLOW_NAME.json"

CF_HEADERS=()
if [[ -n "${CF_ACCESS_CLIENT_ID:-}" ]]; then
  CF_HEADERS=(-H "CF-Access-Client-Id: $CF_ACCESS_CLIENT_ID" -H "CF-Access-Client-Secret: $CF_ACCESS_CLIENT_SECRET")
fi

curl -s -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "${CF_HEADERS[@]}" \
  "$N8N_BASE_URL/api/v1/workflows/$WORKFLOW_ID" \
  | python3 -c "import json,sys; d=json.load(sys.stdin); print(json.dumps(d, indent=2))" \
  > "$OUTPUT_FILE"

echo "Saved to $OUTPUT_FILE"
