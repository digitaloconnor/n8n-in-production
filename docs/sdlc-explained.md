# What We Just Built — Explained Simply

This document explains every SDLC change made to this project in plain English. No jargon. If something is unfamiliar, it gets an analogy.

---

## The Big Picture

Before these changes, this project was like a folder on your desktop. You could add files, edit them, delete them — and if anything went wrong, it was just gone. There was no safety net.

What we added is a **professional safety net** — the same kind of system used by software teams at big companies. It has four main jobs:

1. **Remember everything** — every change is recorded forever (Git)
2. **Check your work automatically** — before anything gets "official", a robot checks it (CI/CD)
3. **Force a review step** — nothing goes live without passing through a gate (Pull Requests)
4. **Make common tasks one command** — no more remembering long commands (Makefile)

---

## 1. Git — "The Time Machine"

**What it is:** Git is a tool that takes a snapshot of your files every time you say so. Each snapshot (called a **commit**) is stored forever. You can go back to any snapshot at any point.

**What we did:** We ran `git init` inside your project folder. This turned the folder into a Git repository — it now tracks every change.

**The analogy:** Imagine you're writing a novel. Without Git, you save one file called `novel.docx` and just keep overwriting it. With Git, every time you finish a chapter, you save a named snapshot: "Chapter 3 done", "Fixed the ending", "Added the villain". You can go back to any of those at any time.

**What you'll notice:** A hidden `.git` folder now exists in your project. You'll never need to touch it directly — Git manages it.

**The nested .git problem:** Each of your individual workflows (like `email-phishing-detection`) already had its own little Git inside it. That caused a conflict — you can't have a Git inside a Git without doing it properly. We removed those inner Gits (the history is safe on GitHub) so the parent repo could track everything cleanly.

---

## 2. GitHub — "The Cloud Backup + Team Noticeboard"

**What it is:** GitHub is a website that stores your Git repository online. It also adds a bunch of collaboration tools on top (Pull Requests, Issues, Actions).

**What we did:** We created a public repo at `github.com/digitaloconnor/n8n-in-production` and pushed everything there. Your whole project — every workflow, every script, every doc — is now backed up online and version-controlled.

**The analogy:** Git is like a diary you write in. GitHub is like putting that diary in a safety deposit box in a bank. Even if your laptop catches fire, the diary is safe.

**Per-workflow repos still exist:** Each workflow like `email-phishing-detection` still has its own GitHub repo (for your portfolio). These are kept in sync automatically — more on that below.

---

## 3. Branches — "Drafts vs Published"

**What it is:** A branch is a parallel version of your project where you can make changes without affecting the "official" version.

**What we set up:**

| Branch name | What it's for |
|-------------|--------------|
| `main` | The official, tested version. What's "in production". |
| `feat/<workflow-name>` | A draft where you build a new workflow |
| `fix/<workflow-name>` | A draft where you fix a broken workflow |

**The analogy:** Think of `main` as the published version of a magazine. You don't write directly into the published version — you write a draft first, get it checked, and then it gets published. `feat/` branches are your drafts.

**What this means for you:** When you run `/process-workflow` now, it automatically creates a `feat/<name>` branch and puts your new workflow there. It won't go live until you merge the PR (explained next).

**Branch protection:** We turned on a setting on GitHub that says: **nothing can be added to `main` unless it passes the automatic checks**. Even you can't skip this. It's a discipline enforcer.

---

## 4. Pull Requests — "The Review Gate"

**What it is:** A Pull Request (PR) is a formal request to move your draft (`feat/` branch) into the published version (`main`). Before the merge happens, checks run automatically.

**What we set up:**
- Every new workflow creates a PR automatically
- The PR has a checklist (from your own `tony.md` standards) that must be ticked off
- The PR won't merge until the CI checks pass (explained next)

**The analogy:** Imagine you're a journalist. You write an article (feature branch), then submit it to your editor (open a PR). The editor runs it through spell-check automatically (CI), and you have a checklist of things to verify before it goes to print. Only when everything is ticked does it get published (`main`).

**What the PR checklist covers:**
- All nodes renamed (no "HTTP Request 1" nonsense)
- Yellow sticky note present
- No hardcoded API keys
- Personal info stripped
- README and changelog updated
- Test data present

---

## 5. GitHub Actions CI/CD — "The Robot Quality Inspector"

**What it is:** GitHub Actions is a system that runs automated checks on your code whenever something happens (like you open a PR). "CI/CD" stands for Continuous Integration / Continuous Deployment — it just means "automatically check and deploy things".

**The analogy:** Imagine a factory quality inspector who stands at the end of the production line. Every item that comes through gets automatically checked against a list. If something fails the check, it gets pulled off the line before it ships.

**We set up four robots:**

### Robot 1: `validate.yml` — The Quality Inspector
Runs every time you open a PR or push to `main`.

Checks every changed workflow JSON file for:
- **Valid JSON** — is the file even readable?
- **n8n structure** — does it have `name`, `nodes`, `connections`, `settings`?
- **Node naming** — are any nodes still called "HTTP Request" or "Set" (generic names)?
- **Sticky notes** — is there at least one yellow sticky note?
- **Node count** — more than 20 nodes? It warns you.
- **Credential hygiene** — did you accidentally paste an API key in there?

If any check fails, the PR is blocked. The fix must happen before merge.

### Robot 2: `secret-scan.yml` — The Security Guard
Runs on every push to the repo.

Uses a tool called Gitleaks to scan every file for things that look like passwords or API keys. Even if you deleted the key in the next commit, it'll find it in history. If it finds anything, it fails loudly.

This is your safety net against accidentally committing a `.env` file or pasting an API key into a workflow JSON.

### Robot 3: `deploy.yml` — The Deployment Button
This one doesn't run automatically — **you trigger it manually** on GitHub.

Go to: `Actions → Deploy Workflow → Run workflow` and type in the path to the workflow you want to deploy. It will:
1. Run the quality checks first
2. If they pass, deploy it to your n8n instance at `automation.fioslabs.org`

This replaces manually running `./scripts/deploy.sh` from your terminal. The advantage is it's logged — you can see the history of every deployment.

### Robot 4: `sync-workflow-repo.yml` — The Portfolio Updater
Runs automatically when something merges to `main`.

Your individual workflow repos (like `github.com/digitaloconnor/email-phishing-detection`) are your public portfolio. This robot keeps them in sync — when you update a workflow in the monorepo, it automatically pushes the changes to the individual repo too. You never have to manually `git push` inside a workflow subfolder again.

**Note:** This robot needs a `GH_PAT` secret to be set (a personal access token). Without it, the sync is skipped. See the setup note at the bottom.

---

## 6. `scripts/validate-workflow.sh` — "The Same Inspector, But Local"

The same quality checks the CI robot runs? You can run them yourself before even pushing.

```bash
make validate WORKFLOW=workflows/secops/email-phishing-detection/email-phishing-detection.json
```

Output looks like:
```
  [PASS] JSON syntax valid
  [PASS] All nodes have descriptive names
  [PASS] Yellow sticky note present
  [WARN] .env.example not found
  Result: 9 passed, 1 warnings, 0 failed
```

Run this before opening a PR to catch problems before the robot does.

---

## 7. Pre-commit Hooks — "The Last Check Before You Save"

**What it is:** A pre-commit hook is a script that runs automatically every time you type `git commit`. If the script finds a problem, the commit is blocked.

**What we set up (`.pre-commit-config.yaml`):**
- **JSON syntax check** — if any staged `.json` file is broken, commit blocked
- **`.env` guard** — if you accidentally try to commit your `.env` file (with real API keys), commit blocked with a clear message
- **Credential pattern check** — looks for things that look like API keys in workflow JSONs
- **Trailing whitespace** — minor code hygiene

**How to install it (one-time):**
```bash
brew install pre-commit
pre-commit install
```

After that, it runs silently in the background every time you commit.

**The analogy:** It's like autocorrect on your phone, but for code safety. It catches the obvious mistakes before they leave your machine.

---

## 8. The Makefile — "Shortcuts for Everything"

**What it is:** A `Makefile` is a file that defines short command aliases. Instead of remembering long commands, you just type `make <thing>`.

**What we set up:**

| Command | What it does |
|---------|-------------|
| `make validate WORKFLOW=path/to/file.json` | Check one workflow for quality issues |
| `make lint` | Check ALL workflows at once |
| `make deploy WORKFLOW=path/to/file.json` | Deploy a workflow to n8n |
| `make list` | List all workflows on your n8n instance |
| `make pull ID=abc CAT=secops NAME=my-workflow` | Pull a workflow down from n8n |
| `make new CAT=secops NAME=my-workflow` | Scaffold a new empty workflow folder with all the right files |

**The analogy:** Think of it as a TV remote. Instead of getting up, walking to the TV, finding the right button — you just press one button on the remote.

---

## 9. PR Template and Issue Templates — "Forms"

**PR Template (`.github/pull_request_template.md`):** Every time you open a PR, GitHub automatically fills the description with a checklist. You don't have to remember what to check — the form tells you. All the standards from your `tony.md` are in there.

**Issue Templates (`.github/ISSUE_TEMPLATE/`):** If you (or anyone) opens a GitHub Issue on the repo, they're shown a form:

- **New workflow request** — what problem does it solve, what integrations, what category, what priority
- **Bug report** — which workflow broke, what error, how to reproduce it, what version of n8n

**The analogy:** Instead of a blank piece of paper, you get a form with boxes to fill in. Makes it harder to forget important information.

---

## 10. Updated Claude Skills

Two of your slash commands were updated to match the new SDLC flow:

**`/process-workflow` (updated):**
- Old: created files → deployed to n8n directly
- New: creates files → creates a feature branch → commits → opens a PR
- The deploy step now happens after the PR is reviewed and merged

**`/deploy-workflow` (updated):**
- Added a branch guard: if you're not on `main`, it warns you before deploying
- Prevents accidentally deploying half-finished work from a feature branch

---

## The New Flow, Start to Finish

Here's the full picture of what happens when you add a new workflow now:

```
You export JSON from n8n
        ↓
Drop it in workflows/inbox/
        ↓
Run /process-workflow in Claude
        ↓
Claude audits it, adds sticky notes, generates docs
        ↓
Claude creates a feature branch (feat/<name>)
        ↓
Claude opens a Pull Request
        ↓
CI robots run automatically:
  ✓ JSON syntax check
  ✓ Node naming check
  ✓ Sticky note check
  ✓ Credential hygiene check
  ✓ Secret scan
        ↓
You review the PR checklist and tick off the boxes
        ↓
You merge the PR to main
        ↓
Portfolio sync robot runs — pushes to individual GitHub repo
        ↓
You go to Actions → Deploy Workflow → trigger deploy
        ↓
Workflow is live on automation.fioslabs.org
```

---

## One Thing Still To Do

The portfolio sync robot (`sync-workflow-repo.yml`) needs a **Personal Access Token** to push to your individual workflow repos. You need to create one and give it to GitHub as a secret.

**Steps:**
1. Go to `github.com/settings/tokens` → Generate new token (classic)
2. Give it `repo` scope (full control of private repositories)
3. Copy the token
4. Run in your terminal:
   ```bash
   gh secret set GH_PAT --repo digitaloconnor/n8n-in-production
   ```
5. Paste the token when prompted

Without this, the sync is just skipped — nothing breaks, the individual repos just don't auto-update.

---

## Summary

| What | Before | After |
|------|--------|-------|
| Version control | None (just files) | Full Git history, every change recorded |
| Backup | None | GitHub monorepo |
| Quality checks | Manual (if at all) | Automatic on every PR |
| Secret protection | `.gitignore` only | Pre-commit hooks + gitleaks on CI |
| Deploy process | Run a script manually | PR → merge → trigger Actions |
| Portfolio repos | Manual git push inside each folder | Auto-sync on merge to main |
| Common tasks | Remember long commands | `make validate`, `make deploy`, etc. |
| New workflow flow | Audit → docs → deploy | Audit → docs → PR → review → merge → deploy |
