#!/usr/bin/env bash
# Validates a workflow JSON against n8n quality standards.
# Usage: ./scripts/validate-workflow.sh <path-to-workflow.json>
# Exit 0 = pass, exit 1 = one or more checks failed.

set -euo pipefail

FILE="${1:-}"
if [[ -z "$FILE" ]]; then
  echo "Usage: $0 <workflow.json>" >&2
  exit 1
fi

if [[ ! -f "$FILE" ]]; then
  echo "File not found: $FILE" >&2
  exit 1
fi

PASS=0
FAIL=0
WARN=0

ok()   { echo "  [PASS] $1"; PASS=$((PASS+1)); }
fail() { echo "  [FAIL] $1"; FAIL=$((FAIL+1)); }
warn() { echo "  [WARN] $1"; WARN=$((WARN+1)); }

echo "Validating: $FILE"
echo "---"

# 1. JSON syntax
if jq empty "$FILE" 2>/dev/null; then
  ok "JSON syntax valid"
else
  fail "Invalid JSON"
  exit 1
fi

# 2. Required top-level keys
for key in name nodes connections settings; do
  if jq -e "has(\"$key\")" "$FILE" > /dev/null 2>&1; then
    ok "Has required key: $key"
  else
    fail "Missing required key: $key"
  fi
done

# 3. Default node names
DEFAULT_NAMES=("HTTP Request" "Set" "If" "Code" "Webhook" "Schedule Trigger" "NoOp" "Switch" "Merge" "Split In Batches")
BAD_NAMES=()
for name in "${DEFAULT_NAMES[@]}"; do
  count=$(jq --arg n "$name" '[.nodes[] | select(.name == $n)] | length' "$FILE" 2>/dev/null || echo 0)
  if [[ "$count" -gt 0 ]]; then
    BAD_NAMES+=("$name")
  fi
done
if [[ ${#BAD_NAMES[@]} -eq 0 ]]; then
  ok "All nodes have descriptive names"
else
  fail "Default node names found: ${BAD_NAMES[*]}"
fi

# 4. Yellow sticky note present (color 3)
sticky_count=$(jq '[.nodes[] | select(.type == "n8n-nodes-base.stickyNote" and .parameters.color == 3)] | length' "$FILE" 2>/dev/null || echo 0)
if [[ "$sticky_count" -gt 0 ]]; then
  ok "Yellow sticky note present"
else
  fail "No yellow (color=3) sticky note found — required for workflow overview"
fi

# 5. Node count
node_count=$(jq '.nodes | length' "$FILE" 2>/dev/null || echo 0)
sticky_total=$(jq '[.nodes[] | select(.type == "n8n-nodes-base.stickyNote")] | length' "$FILE" 2>/dev/null || echo 0)
functional_nodes=$((node_count - sticky_total))
if [[ "$functional_nodes" -le 20 ]]; then
  ok "Node count OK ($functional_nodes functional nodes)"
else
  warn "Node count is $functional_nodes (>20) — consider using sub-workflows"
fi

# 6. Credential hygiene — common plaintext secret patterns in values
if grep -qiE '"value"\s*:\s*"(sk-|Bearer [A-Za-z0-9]|AIza[A-Za-z0-9]|xox[baprs]-|ghp_|glpat-)' "$FILE" 2>/dev/null; then
  fail "Possible hardcoded credential detected in node value fields"
else
  ok "No obvious hardcoded credentials"
fi

# 7. .env.example exists alongside the JSON
DIR=$(dirname "$FILE")
if [[ -f "$DIR/.env.example" ]]; then
  ok ".env.example present"
else
  warn ".env.example not found in $DIR"
fi

echo "---"
echo "Result: $PASS passed, $WARN warnings, $FAIL failed"

if [[ "$FAIL" -gt 0 ]]; then
  exit 1
fi
exit 0
