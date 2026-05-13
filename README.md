# n8n-in-production

Version-controlled n8n workflow library for [automation.fioslabs.org](https://automation.fioslabs.org).

Each workflow lives as a JSON export alongside a markdown write-up. Shell scripts handle deployment via the n8n REST API. Claude Code skills assist with building, deploying, and documenting workflows.

## Workflows

| Workflow | Category | Status |
|----------|----------|--------|
| [Email Phishing Detection](workflows/secops/email-phishing-detection.md) | SecOps | Active |
| [Freshdesk Kapa Integration](workflows/support/freshdesk-kapa-integration.md) | Support | Active |

## Quick Start

```bash
cp .env.example .env
# Add your N8N_API_KEY
./scripts/list-workflows.sh
```

## Deploying a Workflow

```bash
./scripts/deploy.sh workflows/secops/email-phishing-detection.json
```

## Pulling a Workflow from n8n

```bash
./scripts/pull.sh <workflow-id> secops email-phishing-detection
```

## Adding a New Workflow

1. Export the workflow JSON from n8n (⋮ → Download)
2. Place in `workflows/<category>/<kebab-name>.json`
3. Copy `docs/workflow-template.md` → `workflows/<category>/<kebab-name>.md` and fill in
4. Deploy: `./scripts/deploy.sh <path>`
5. Commit and push

## Project Layout

```
workflows/      workflow JSON exports + markdown docs
scripts/        n8n API deployment scripts
docs/           templates and reference docs
.claude/        Claude Code settings and skills
```
