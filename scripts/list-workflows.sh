#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/../.env"

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck source=/dev/null
  source "$ENV_FILE"
fi

: "${N8N_API_KEY:?N8N_API_KEY is not set. Copy .env.example to .env and fill it in.}"
: "${N8N_BASE_URL:?N8N_BASE_URL is not set.}"

CF_HEADERS=()
if [[ -n "${CF_ACCESS_CLIENT_ID:-}" ]]; then
  CF_HEADERS=(-H "CF-Access-Client-Id: $CF_ACCESS_CLIENT_ID" -H "CF-Access-Client-Secret: $CF_ACCESS_CLIENT_SECRET")
fi

curl -s -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "${CF_HEADERS[@]}" \
  "$N8N_BASE_URL/api/v1/workflows?limit=100" \
  | python3 -c "
import json, sys
data = json.load(sys.stdin)
workflows = data.get('data', data) if isinstance(data, dict) else data
print(f\"{'ID':<36}  {'ACTIVE':<6}  NAME\")
print('-' * 70)
for w in workflows:
    active = 'yes' if w.get('active') else 'no'
    print(f\"{w['id']:<36}  {active:<6}  {w['name']}\")
"
