# /process-workflow

Process a raw n8n workflow JSON from the inbox: audit it, add sticky notes, generate all documentation, create a dedicated GitHub repo, and deploy to the n8n instance.

---

## Philosophy Reference

Before doing anything, read `docs/tony.md`. Every decision in this skill is filtered through that document. Key rules that affect this skill:

- Sticky notes: section-level only, not per-node, not a Post-it explosion. Numbered sections. Simple on canvas.
- Naming: `[Integration] - [Function] V0.1` format
- Under 20 nodes — flag if exceeded, recommend sub-workflow decomposition
- Named nodes only — flag any generic names ("HTTP Request 1", "Set", "If", etc.)
- BE HONEST. If the workflow has problems, say so before proceeding.

---

## Step 1 — Find the Workflow

Look for `.json` files in `workflows/inbox/`. Ignore `.gitkeep`.

- If multiple files found: list them and ask which to process.
- If none: tell the user to drop a workflow JSON into `workflows/inbox/` first.
- Read the JSON file.

---

## Step 2 — Audit Against Philosophy

Analyse the workflow and report honestly before doing any other work:

| Check | Pass Condition | Action if Fail |
|-------|---------------|----------------|
| Node count | ≤ 20 nodes | Flag it. Recommend sub-workflow decomposition. Proceed anyway unless Tony says stop. |
| Node names | No generic names (HTTP Request N, Set, If, Code, etc.) | List the unnamed nodes. Flag. Proceed unless Tony says stop. |
| Naming convention | Matches `[Integration] - [Function] V0.1` | Note the current name. Suggest corrected name. |
| Sticky notes | Any existing | Note them so you don't duplicate. |
| Code nodes | Count them | Flag if excessive (>3 without clear justification). |

Report this audit as a short table before proceeding. If there are blocking issues, wait for Tony's go-ahead.

---

## Step 3 — Add Sticky Notes to the JSON

Add section-level sticky notes to the workflow JSON. Rules:

- Analyse node connections to identify 3–5 logical sections (Trigger, Processing, Decision/Routing, Output/Action, Error Handling if present)
- One sticky note per section — covers multiple nodes, not one per node
- Number sections: `## 1. Trigger`, `## 2. Processing`, etc.
- Content: explain the SECTION purpose and key decisions, not individual node settings
- Position: place each sticky note above/beside its section using node position data. Offset: `[section_min_x - 20, section_min_y - 220]` with width 300, height 180
- Color: 4 (blue) for all sections. Use 1 (yellow) only for a genuine warning.
- Do NOT add more than 5 sticky notes regardless of workflow complexity

Sticky note node format:
```json
{
  "id": "<uuid>",
  "name": "Sticky Note",
  "type": "n8n-nodes-base.stickyNote",
  "typeVersion": 1,
  "position": [x, y],
  "parameters": {
    "content": "## N. Section Title\n\nWhat this section does and why.",
    "height": 180,
    "width": 300,
    "color": 4
  }
}
```

Generate UUIDs in the format `xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx`.

---

## Step 4 — Determine Category and Name

**Category** — infer from workflow purpose:
- `secops` — security, threat detection, phishing, certificates, vulnerability monitoring
- `support` — ticketing, customer comms, Freshdesk, helpdesk automation
- `devops` — deployments, CI/CD, infrastructure monitoring
- `monitoring` — uptime, health checks, scheduled reports
- `data` — ETL, scraping, aggregation, reporting
- `comms` — Slack bots, email automations, notifications
- `ai-agents` — multi-step AI reasoning, LLM pipelines

**Name** — convert workflow name to kebab-case. Drop the version suffix.
Example: `Email Phishing Detection with Slack Notifications- V2 (Fixed)` → `email-phishing-detection`

If the workflow name doesn't follow the `[Integration] - [Function] V0.1` convention, suggest the corrected name and use the corrected kebab-case version.

---

## Step 5 — Create Folder and Save Updated Workflow

Create: `workflows/<category>/<workflow-name>/`

Save the updated JSON (with sticky notes added) as:
`workflows/<category>/<workflow-name>/<workflow-name>.json`

---

## Step 6 — Generate the 5 Documentation Files

All files go in `workflows/<category>/<workflow-name>/`.

### README.md

Follow the portfolio style in `docs/workflow-template.md` exactly. Every README must have:

1. **Header** — `# {emoji} {Workflow Name}` + blockquote one-liner
2. **Badges** — shields.io: Status, Category (with colour), n8n version, MIT license
3. **Table of Contents** — with emoji anchors matching section headers
4. **🎯 Overview** — 1–2 paragraphs of what it does end-to-end, then "Why This Matters" (3 bullet points explaining the design decisions and business value), then "Key Features" (✅ bullets)
5. **🏗️ Workflow Architecture** — ASCII diagram derived from node connections
6. **📊 Node Table** — every non-sticky node with Type and Purpose
7. **🔑 Credentials Required** — from credential references in the JSON
8. **🚀 Quick Start** — prerequisites + numbered setup steps including CLI import command
9. **⚙️ Customisation** — table of tunable parameters (What / Where / How)
10. **🛡️ Error Handling** — what happens when things fail
11. **🛠️ Technologies Used** — table + "Why These Tools?" section explaining each choice
12. **⚠️ Known Limitations** — honest list of what doesn't work or isn't production-ready
13. **📝 Changelog** — link to changelog.md + one-line latest summary
14. **📫 Contact** — Tony O'Connor + GitHub + n8n instance
15. **🔖 Tags** — backtick hashtags covering integrations and category
16. **Status footer** — `**⚡ Status**: Active | **🗂️ Category**: {x} | **📅 Last Updated**: {date}`

Badge colour guide by category:
- SecOps → `red`
- Support Automation → `purple`
- Comms → `blue`
- DevOps → `yellow`
- Monitoring → `lightblue`
- Data → `green`
- AI Agents → `blueviolet`

### changelog.md
```
## v[X.Y] — YYYY-MM-DD
- Initial production release
- [Note any key design decisions from the workflow structure]

## v0.1 — [estimate earlier date]
- Initial build
```
Extract version from workflow name if present. Default to `v1.0` if the name suggests production.

### .env.example
Extract every credential reference from the JSON. For each one, add commented environment variables:
```
# [Service Name]
SERVICE_API_KEY=
SERVICE_CLIENT_ID=
SERVICE_SECRET=
```
Add header: `# Copy to .env and fill in values. Never commit .env to version control.`

### test-data.json
Generate 2–3 representative test payloads based on the workflow's trigger type and expected inputs. Include an `_expected` field per test case describing the expected routing/output.

### SECURITY.md
Structure:
1. **Reporting Vulnerabilities** — GitHub Issues or LinkedIn (digitaloconnor). No credentials or sensitive data in reports.
2. **Data Handled** — What data the workflow touches. Be specific about what is/isn't sent to external services.
3. **Security Controls** — encrypted credential storage, no hardcoded keys, .env excluded from version control, relevant OAuth notes
4. **Network Exposure** — inbound vs outbound traffic profile

---

## Step 7 — Create Feature Branch and Commit

Create a feature branch on the monorepo, commit the new workflow folder, and open a PR.

```bash
git checkout -b feat/<workflow-name>
git add workflows/<category>/<workflow-name>/
git commit -m "feat(<workflow-name>): initial release — <one-line description>"
```

Then open the PR:
```bash
gh pr create \
  --title "feat: add <workflow-name>" \
  --body "$(cat <<'EOF'
## Summary

<one-line description of what this workflow does>

## Workflow checklist

- [ ] Every node renamed — no defaults
- [ ] Yellow sticky note present with full workflow description
- [ ] Section-level sticky notes for each major step
- [ ] Node count ≤ 20 (or sub-workflows used)
- [ ] No hardcoded API keys
- [ ] Personal identifiers stripped
- [ ] `.env.example` reflects all required credentials
- [ ] `README.md` complete
- [ ] `changelog.md` has v1.0 entry
- [ ] `test-data.json` populated
- [ ] CI checks passing

## Deploy

After merge, trigger deploy via **Actions → Deploy Workflow**.
EOF
)"
```

---

## Step 8 — Create Individual GitHub Repo (empty)

Create the per-workflow portfolio repo. Do NOT push to it — the `sync-workflow-repo` CI job will populate it automatically when the PR merges to main.

```bash
gh repo create digitaloconnor/<workflow-name> \
  --public \
  --description "n8n workflow: <one-line description>"
```

Report the GitHub repo URL. Note that it will be populated after the PR merges.

---

## Step 9 — Clean Up Inbox

Remove the original file from `workflows/inbox/`:
```bash
rm "workflows/inbox/<original-filename>.json"
git add workflows/inbox/
git commit --amend --no-edit
```

---

## Final Report

Output a summary:
- Audit findings (pass/fail/flagged)
- Category assigned
- Sticky notes added (list section titles)
- PR URL (ready to review + merge)
- Individual GitHub repo URL (will be populated after merge)
- Deploy instruction: merge PR, then trigger **Actions → Deploy Workflow** with path `workflows/<category>/<workflow-name>/<workflow-name>.json`
- Any issues that need Tony's attention
