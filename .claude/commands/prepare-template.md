# /prepare-template

Audit a workflow JSON against the n8n template submission guidelines, auto-fix everything possible, and produce a checklist of what still needs manual attention before submission.

---

## Inputs

- **With argument**: `$ARGUMENTS` is a file path (relative or absolute) to a workflow JSON.
- **Without argument**: look for a single JSON in `workflows/production/`. If multiple found, list them and ask which to process.

Read the target JSON file before doing anything else.

---

## The Checklist

Run every check below. Mark each as ✅ PASS, ⚠️ WARN, or ❌ FAIL.

### 1. Title / Name

| Rule | Check |
|------|-------|
| Action-verb format: `[Verb] [thing] [to/on/in/from] [where]` | Parse the name |
| Sentence-style capitalisation (first word only + proper nouns) | Check casing |
| No version numbers (`V1.0`, `v2`, `- FIXED`, `- FINAL`, etc.) | Scan for version patterns |
| No emojis in title | Scan first char and throughout |
| No hype words (`AMAZING`, `ULTIMATE`, `!!!`) | Keyword scan |
| Main integrations mentioned | Check node types vs title |

**Auto-fix**: Strip version numbers. Remove leading emojis. Suggest a corrected action-verb title — apply it after confirming with the user unless it's a trivial fix (only version number removed).

### 2. Node Names

| Rule | Check |
|------|-------|
| No default names | Scan for: `HTTP Request`, `HTTP Request1`, `Set`, `Set1`, `If`, `If1`, `Code`, `Code1`, `Merge`, `Webhook`, `Schedule Trigger`, `Execute Workflow`, `NoOp` as the full node name |
| Names describe purpose, not type | Spot-check 3 nodes |
| No trailing numbers on meaningful names (e.g. `RSS Feed2`) | Regex: `\w+\d+$` |

**Auto-fix**: Remove trailing numbers from RSS/webhook/trigger node names where the name is otherwise meaningful (e.g. `Graham Cluley RSS2` → `Graham Cluley RSS`). Flag all remaining generic names — list them, do not auto-rename.

### 3. Sticky Notes

| Rule | Check |
|------|-------|
| Yellow sticky (color 3) present with full workflow explanation | Scan nodes for `type: n8n-nodes-base.stickyNote` with `color: 3` |
| White/neutral step stickies present (color 4 or no color) | Count section stickies |
| Sticky content matches actual workflow output (no wrong integration names) | Read sticky content vs actual output nodes |
| No typos in sticky content | Scan for common ones: "Telgram", "Slakc", "Gogle", etc. |
| No `<HTML tags>` in sticky content | Regex scan |
| `## H2` headings used (not `# H1`) | Check heading levels |

**Auto-fix**: Fix typos found in sticky content. Fix `# H1` → `## H2`. Strip any `<HTML>` tags. Correct wrong integration names if detectable from node types (e.g. sticky says "Slack" but output node is `n8n-nodes-base.telegram`).

**Flag if missing**: Yellow overview sticky, section stickies. Do not add them — that requires understanding the workflow logic. Add to the manual checklist.

### 4. Personal Identifiers

Scan all node parameters and meta for these patterns:

| Type | Pattern | Action |
|------|---------|--------|
| Telegram chat IDs | Numeric string in `chatId` field | Replace with `YOUR_TELEGRAM_CHAT_ID` |
| Email addresses | `@` in parameter values | Replace with `your@email.com` |
| Google Sheets IDs | `/d/[A-Za-z0-9_-]{20,}/` in URLs | Replace with `YOUR_SHEET_ID` |
| Webhook URLs | Full webhook URLs containing instance domain | Replace with `YOUR_WEBHOOK_URL` |
| Slack channel IDs | `C[A-Z0-9]{8,}` pattern | Replace with `YOUR_SLACK_CHANNEL_ID` |
| Instance ID in meta | `meta.instanceId` field | Set to `""` |
| Credential IDs | `credentials.*.id` fields | Set all to `""` |
| Webhook IDs | `webhookId` fields on nodes | Remove the field |
| Real names in parameters | Hard to auto-detect | Flag for manual review |

**Auto-fix**: Apply all replacements above to the JSON. Report every substitution made.

### 5. Credential Hygiene

| Rule | Check |
|------|-------|
| No API keys hardcoded in HTTP Request node headers/params | Scan HTTP Request nodes for `Authorization`, `api-key`, `apiKey`, `token` in parameters |
| Credentials use named n8n credential objects | Check nodes use `credentials: {}` block not raw keys |

**Auto-fix**: Cannot safely auto-fix hardcoded keys — flag as ❌ FAIL and add to manual checklist with the node name and field.

### 6. Config / Set Fields Node

| Rule | Check |
|------|-------|
| A Set/Edit Fields node named `Config` (or similar) groups all user-configurable variables | Look for a Set node early in the flow named `Config`, `Settings`, `Variables`, or `Setup` |

**Flag if missing**: Add to manual checklist. Recommend which variables should go in it (anything that was replaced with a `YOUR_*` placeholder).

### 7. Error Handling

| Rule | Check |
|------|-------|
| Workflow-level error workflow configured | Check `settings.errorWorkflow` field |
| Individual nodes have `onError: continueRegularOutput` where appropriate | Scan RSS/HTTP nodes |

**Flag if missing**: Add to manual checklist. Cannot auto-add an error workflow reference (requires knowing the target workflow ID).

### 8. Community Nodes

| Rule | Check |
|------|-------|
| If any node type does not start with `n8n-nodes-base.` or `@n8n/n8n-nodes-langchain.` | Scan all node types |

**Flag if found**: The workflow requires a community node and needs a disclaimer in the description and a workflow screenshot. List the community nodes found.

### 9. Description Readiness

This check is informational only — it assesses whether the yellow sticky content (if present) covers the required sections:

- Who it's for
- How it works
- How to set up
- Requirements
- How to customise

Score each section present/missing and report.

---

## Auto-Fix Execution

After running all checks:

1. Apply all auto-fixes to the in-memory JSON (do not write yet)
2. Show a diff summary: list every change made
3. Ask for confirmation before writing: `Write updated JSON to [file path]? (y/n)`
4. On confirmation: write the updated JSON back to the same file, preserving formatting

---

## Output Report

After writing, output a clean report in two sections:

### ✅ Fixed automatically
List every change made with before → after values.

### 📋 Manual checklist before submission
Numbered list of everything that still needs human attention. Be specific — name the node, field, or section. Include the guideline it relates to.

Example format:
```
1. ❌ No yellow overview sticky note — add one covering: who it's for, how it works, setup steps, requirements, customisation
2. ❌ Error workflow not configured — go to Settings → Error Workflow in n8n and attach an error handler
3. ❌ No Config node — create a Set Fields node named "Config" with: TELEGRAM_CHAT_ID, (any other YOUR_* placeholders)
4. ⚠️ Generic node names: "Set", "If1" — rename to describe their purpose
5. ⚠️ Community node detected: n8n-nodes-base.someNode — add self-hosted disclaimer to description
```

---

## Optional: Push to n8n

After the report, ask: `Push updated workflow to your n8n instance? (y/n)`

If yes: use the n8n MCP `n8n_update_full_workflow` or the deploy script to push the cleaned JSON.
If no: done.
