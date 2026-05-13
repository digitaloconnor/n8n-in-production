# n8n-in-production

n8n workflow library for automation.fioslabs.org — version-controlled JSON definitions with deployment scripts and Claude Code skills.

## Project Structure

```
workflows/
  inbox/                  # drop new workflow JSONs here for processing
  <category>/
    <workflow-name>/
      <workflow-name>.json  # n8n workflow export (with sticky notes)
      README.md             # what it does, diagram, node table, setup
      changelog.md          # version history
      .env.example          # credential template
      test-data.json        # sample test payloads
      SECURITY.md           # data handling, vulnerability reporting
scripts/
  deploy.sh               # push workflow JSON → n8n instance
  pull.sh                 # pull workflow JSON ← n8n instance
  list-workflows.sh       # list all workflows in n8n instance
docs/
  tony.md                 # n8n philosophy — read before any workflow work
  workflow-template.md    # standard template for manual write-ups
.claude/
  commands/               # Claude slash skills (see below)
```

## Workflow Categories

| Category | Description |
|----------|-------------|
| `secops` | Security operations and threat detection |
| `support` | Customer support and ticketing automation |
| `devops` | Deployments, CI/CD, infrastructure monitoring |
| `monitoring` | Uptime, health checks, scheduled reports |
| `data` | ETL, scraping, aggregation, reporting |
| `comms` | Slack bots, email automations, notifications |
| `ai-agents` | Multi-step AI reasoning, LLM pipelines |

## Naming Convention

- Files: `kebab-case.json` / `kebab-case.md`
- Match the filename to the workflow name in n8n (lowercased, hyphens for spaces)

## Environment Setup

```bash
cp .env.example .env
# fill in N8N_API_KEY and N8N_BASE_URL
```

## Scripts

```bash
./scripts/list-workflows.sh                                    # list all workflows
./scripts/deploy.sh workflows/secops/email-phishing-detection.json  # push to n8n
./scripts/pull.sh <workflow-id> secops email-phishing-detection      # pull from n8n
```

## Claude Skills

| Skill | Trigger | What it does |
|-------|---------|--------------|
| `/process-workflow` | drop JSON in `workflows/inbox/` | audit, add sticky notes, generate all docs, create GitHub repo, deploy to n8n |
| `/build-workflow` | describe a workflow | drafts JSON + matching docs |
| `/deploy-workflow` | specify a workflow file | runs deploy.sh |
| `/generate-docs` | specify a workflow JSON | generates markdown write-up |
| `/prepare-template` | specify a workflow JSON | audits against n8n template submission guidelines, auto-fixes names/identifiers/typos, outputs manual checklist |

## Adding a New Workflow (Full Pipeline)

1. Export the workflow JSON from n8n (⋮ → Download)
2. Drop it in `workflows/inbox/`
3. Run `/process-workflow`
4. Review the PR — CI must pass before merge
5. Merge to `main` — portfolio repo auto-syncs via CI
6. Trigger deploy: **Actions → Deploy Workflow** with the workflow path

---

## Development Workflow (SDLC)

### Branch Strategy

| Branch | Purpose |
|--------|---------|
| `main` | Stable, CI-passing workflows only. Never push directly. |
| `feat/<workflow-name>` | New workflow development |
| `fix/<workflow-name>` | Corrections to existing workflows |

### PR Flow

Every change to a workflow goes through a PR:

```bash
git checkout -b feat/<workflow-name>
# make changes
git add workflows/<category>/<workflow-name>/
git commit -m "feat(<workflow-name>): description"
gh pr create
```

CI checks run automatically on every PR:
- **`validate`** — JSON syntax, node naming, sticky notes, credential hygiene
- **`secret-scan`** — scans for leaked API keys or credentials

### Local Commands

```bash
make validate WORKFLOW=workflows/secops/ssl-cert-monitor/ssl-cert-monitor.json
make lint              # validate all workflows
make deploy WORKFLOW=  # deploy a single workflow
make list              # list workflows on n8n instance
make new CAT=secops NAME=my-workflow  # scaffold a new workflow folder
```

### Pre-commit Hooks

Install once:
```bash
brew install pre-commit   # or: pip install pre-commit
pre-commit install
```

Hooks run on every `git commit`: JSON syntax, credential pattern detection, `.env` guard.

### GitHub Actions

| Action | Trigger | What it does |
|--------|---------|--------------|
| `validate.yml` | PR / push to main | Quality checks on changed workflow JSONs |
| `secret-scan.yml` | Every push | Scans for leaked credentials |
| `deploy.yml` | Manual (`workflow_dispatch`) | Deploys a workflow to n8n |
| `sync-workflow-repo.yml` | Merge to main | Pushes changed workflow folders to their individual GitHub repos |

---

## n8n Template Submission Standards

These rules apply whenever building, auditing, or generating docs for any workflow intended for the n8n template library.

### Title Format

Use sentence-style capitalization. Structure: `Action verb` + `thing being manipulated` + `to/on/in/from` + `where`.

- Good: `One-way contact sync from Pipedrive to HubSpot`
- Bad: `🚀 AMAZING AI Workflow That Will Change Your Life!!!`

No emojis in titles. No hype. Include the main nodes used.

### Description (~200 words)

Write in clear English. Use Markdown only — no `<HTML tags>`. Use `## H2 headings` (not H1) to divide sections.

Suggested sections:
- Who it's for
- How it works / What it does
- How to set up
- Requirements
- How to customize

### Sticky Notes (mandatory)

Every workflow must include sticky notes:
- **Yellow sticky** — full workflow explanation (mirrors the description). Always present.
- **White/neutral stickies** — one per major step or section to guide the user through the workflow.

Sticky notes may embed YouTube videos and images.

### Workflow Structure

- Rename every node to describe its purpose (no default names like "HTTP Request1").
- Use a **Set Fields node** to group all variables the user needs to configure.
- Design for a user who may be new to n8n — minimize friction, aim for plug-and-play.

### Security & Hygiene

- Never hardcode API keys in HTTP nodes — use n8n credentials.
- Strip all personal identifiers before export: Google Sheets IDs, Telegram channel IDs, real email addresses, webhook URLs tied to your account, etc.
- Use `.env.example` to document required credentials.

### Community Nodes

If the workflow uses a community node:
- Add a disclaimer that it requires a self-hosted n8n instance.
- Include a workflow screenshot at the top of the description (previews won't render on cloud).
