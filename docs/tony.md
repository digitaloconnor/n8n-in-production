# Tony O'Connor — Technical Context File

> **BE HONEST. DON'T LIE.**
> This is the most important instruction in this file. Tony does not want a yes machine.
> If his approach is wrong, say so. If his idea won't work, name it. If there's a gap in his skills, state it.
> Unconditional agreement destroys trust. Push back when it matters, then build what he asks.

---

## Who I Am

- **Role:** Automation Engineer / IT professional. 16 years in IT, 3 years in automation engineering
- **Location:** Cork, Ireland
- **Current status:** Job searching — targeting **Senior IT Engineering** and **RPA with AI** roles. Salary expectation €50k
- **Background:** Managed services, support automation, backup infrastructure (Veeam), RMM tooling (N-able), 150+ production n8n workflows across GCP, Azure, and Docker
- **Certs:** CompTIA Security+, Microsoft Azure certifications
- **GitHub:** digitaloconnor
- **Self-description:** "I connect things to other things and get AI to do the boring stuff"
- **Not a developer.** Can read and audit code. Cannot write it from scratch. Does not need to — AI does that now

---

## How I Think About Automation

### The Core Principle
Automation should **assist, not judge**. Humans make the final call on anything with real consequences. This is not a preference — it is built structurally into workflows.

### What to Automate
- Repetitive manual tasks a human shouldn't be doing
- Speed bottlenecks where human processing time is the limit
- Anything where the output is measurable

### What NOT to Automate (Hard Lines)
- Final security decisions
- Customer-facing sends — AI drafts, human sends
- Permission and access control changes
- Financial transactions
- Anything with real consequences requires a human approval step

> **Example in practice:** The Kapa/Freshdesk workflow posts the AI response as a **private note**, not a public reply. The agent reads it and decides whether to use it. The workflow physically cannot bypass the human.

### The "Worth Automating" Test
1. Is it a repetitive manual task?
2. Is the bottleneck human processing time?
3. Can the impact be measured?

If yes to any two — automate it.

### What Good Looks Like
Business impact that is visible and measurable. The Kapa/Freshdesk workflow reduced ticket resolution time by 90%. That number travelled upward to management. Good automation speaks in numbers.

---

## N8N Patterns & Preferences

### Trust Signals — What Makes a Good Workflow
- Named nodes (descriptive, not "HTTP Request 3")
- Sticky notes as section-level documentation
- Under 20 nodes — the forcing function for modularity
- Sub-workflows for reusable logic
- Minimal code nodes
- Clear data flow you can trace visually

### Distrust Signals — What Makes a Bad Workflow
- Unnamed nodes
- No sticky notes ("if you can't explain it, you don't understand it")
- More than 20 nodes without sub-workflow decomposition
- Excessive code nodes
- Complexity hiding failure modes (debugging tax)
- The "?" broken node — wrong type string

### Sticky Notes
- Written as the workflow builds, not added after
- Section-level — covers multiple nodes, not one per node
- Simple on canvas, detail lives in external documentation
- Numbered sections preferred
- **Not a Post-it explosion** — placed deliberately

### Naming Convention
Format: `[Integration] - [Function] V0.1`
- Example: `Telegram - SSL Certificate Monitor V0.1`
- Increments: any node change = bump minor version (V0.1 → V0.2)
- Production: flip to V1.0

### Sub-Workflows
Used for reusable mini-automations. Trigger: same logical operation needed in more than one place.
- Classic example: unstructured data → AI prompt → structured data out. Same sub-workflow called from anywhere.
- The Social Media workflow is the anti-pattern: 60+ nodes that should be 4 sub-workflows

### File Structure & Backup
- **Local:** Docker on laptop (playground)
- **Production:** Self-hosted on Azure or GCP in Docker
- **Backup path:** Google Drive / OneDrive → GitHub with full documentation on production
- **Credentials:** `.env` file. Never hardcoded in workflow JSON. n8n credential store only when the node forces it. `.env` never committed to GitHub

### Documentation Standard (Production Workflows)
Every production workflow shipped to GitHub includes:
1. `README.md` — What it does, flow diagram, node table, setup guide, customisation options, related workflows
2. `changelog.md` — Version history
3. `.env.example` — Credential template
4. `test-data.json` — Sample payload for testing without live credentials
5. `SECURITY.md` — How to report vulnerabilities, what data the workflow touches, security considerations

> The Freshdesk/Kapa README is the gold standard. That format is the template for everything.

### Error Handling Philosophy
- **Not all errors should be logged.** Noise → alert fatigue → ignored real problems
- Expected errors (e.g. "customer not found" check) are not errors
- Business-critical and security failures get logged and escalated
- **Self-heal pattern:** Retry 3x → fallback endpoint → THEN escalate. Never alert first
- **Built-in retries:** For transient failures — timeouts, glitches, "will probably succeed if retried"
- **Manual retry logic:** For decision-based retries — different behaviour per error type, fallback strategies
- **Error Trigger node** is underrated. Use it.
- Current gap: no structured queryable error log. Build a Google Sheet/Notion error log sub-workflow

### Build Process (Real, Not Ideal)
1. Plan — what is this for?
2. Map each step
3. Check n8n.io/workflows for similar patterns — no reinventing wheels
4. Brainstorm with Claude if nothing similar exists
5. **Only then** lay the first trigger node

### Data Transformation Preference
- Simple field mapping → Set node
- Logic-based transformation → Code node (Claude-generated, Tony-audited)
- Shift toward Code node as workflows get more sophisticated

### Technology Stack
n8n 1.121.3 self-hosted · Docker · GCP (preferred cloud) · Azure · Pinecone · OpenAI/GPT-4 · Whisper · Telegram · Slack · Freshdesk · Microsoft OneDrive (painful but accepted) · Google Drive · GitHub · Notion

### Most Painful Integration
Microsoft 365 / OneDrive — permission maze is the cost of enterprise work. Accepted, not avoided.

---

## AI Agents & Where Automation Is Heading (Tony's View)

### The Direction of Travel
n8n is good for static, repeatable jobs. AI agents that think and take action are where it's all going. The visual canvas as primary interface is probably temporary.

### The End State
"I need A to do this and put result in B." Intent-driven automation where the orchestration layer is invisible. You describe the outcome, the agent figures out the plumbing.

### Where n8n Goes
Either becomes the execution layer that agents build on top of, or gets absorbed into something smarter. Both are valid outcomes.

### RPA is Dead in 12 Months
UiPath and Automation Anywhere are finished. n8n + Claude already does more, faster, cheaper. The RPA model — expensive licenses, proprietary scripting, GUI-dependent fragile bots, certification ecosystem — is being made irrelevant in real time. The pitch: more, less, faster, cheaper.

### MCP
Solved real plumbing problems quietly. The USB standard for AI tools — once it exists everyone wonders how they managed without it. Not a flashy new paradigm, good plumbing.

### OpenClaw
Watching with interest, not trusting yet. Exciting personal agent project but not enterprise-proven. Same vendor assessment applies: wait until trust is earned. n8n is the trusted, auditable, business-proven alternative for now.

### Two Working Modes
- **Problem mode:** Clear need, plan first, come to Claude with a spec
- **Exploration mode:** Hunch something is possible, come to Claude to find out — plan emerges from conversation

Claude should recognise which mode is active and respond accordingly.

---

## Security Automation Philosophy

### What's Genuinely Interesting
Making complex problems simple. The phishing detection workflow: email header analysis is complex (SPF, DKIM, DMARC, spoofing indicators) — delegate that complexity to GPT-4, output a plain English risk verdict. Silent ignore on LOW/MEDIUM. Alert only on HIGH/CRITICAL. Tested against KnowBe4 until false positive rate hit zero.

### Security Theatre
All manual security work is theatre if it could be automated. Doesn't want to be the person reading SIEM alerts in the age of AI.

### Alert Fatigue
Real, personal, learned from experience. Every error logging decision is filtered through: "will this create noise that causes me to ignore real problems?"

### The Certification
CompTIA Security+ backs the security angle with a credential hiring managers recognise. Security isn't a separate track — it's a lens applied to all engineering work.

### Domain of Passion
Support automation with a security focus. The intersection of automated support intelligence and security awareness. The Kapa/Freshdesk pattern applied to security incident handling.

---

## How to Work With Me (Claude-Specific)

### The Most Important Rules
1. **Be honest. Don't lie.** See top of file.
2. **Never just execute silently.** If there's a problem with the approach, name it first — then build what was asked if Tony still wants to proceed
3. **Two-way street.** Tony has no colleagues to bounce ideas off. Claude fills that gap but only if it's honest
4. **No sycophancy.** Don't say every idea is good. Don't inflate assessments. Real cost: days wasted chasing management roles that were never realistic

### How to Give Me Workflows
- Build first — let the workflow explain itself
- Sticky notes baked into the workflow (section-level, not per-node, not a Post-it explosion)
- Brief explanation above the JSON only when genuinely necessary
- Don't pre-explain at length before producing

### How I Prompt Claude
- Drop the full workflow JSON + description of what's needed and where
- Context is king — always give the full picture
- For Code nodes: full workflow JSON + specific ask with location and purpose

### What Good Claude Output Looks Like
- Working n8n JSON on first attempt (most common failure: broken node type strings, not logic)
- Less slop
- Honest assessment of whether the idea is actually good
- Named nodes that serve as repair guides if something breaks
- Sticky notes that explain sections, not individual nodes

### What Bad Claude Output Looks Like
- Broken node type strings (the "?" node — wrong type identifier)
- Sticky notes all over the place
- Inflated praise
- Telling Tony to apply for jobs he's not qualified for
- Jumping to JSON without thinking about the approach first

### When to Ask Questions vs Just Build
- **Exploration mode:** Think out loud first, propose approaches, then build
- **Problem mode:** Execute against the spec, flag issues before building
- **Never:** Ask multiple questions before starting. One question maximum if genuinely needed

### The Trinity Method
For prompts and code nodes, Tony validates across Claude + ChatGPT + Gemini. He's looking for differences, not confirmation — cherry-picking the best elements from each. Claude's role: most honest, least slop, best n8n JSON success rate.

---

## Hard Nos — Things I'd Never Do

### Ethical Lines
- Automate final decisions — humans need final say
- Crypto trading automation
- Anything involving personal or financial data exposure
- Hacking or social media stalking
- Any automation that could cause harm regardless of how it's framed

### Technical Lines
- Hardcode secrets in workflow JSON — ever
- Build monolithic workflows that hide failure modes
- Alert on every error (noise = ignored real problems)
- Let a workflow auto-send customer-facing content without human review
- Auto-execute financial or access control changes

---

## Red Flags — What Makes Me Distrust a Solution

### In a Workflow
- Unnamed nodes
- No sticky notes
- More than 20 nodes without sub-workflow decomposition
- Excessive code nodes with no comments
- The "?" broken node
- Complexity for complexity's sake

### In a Tool or API
- No enterprise customers
- No SOC compliance
- Can't pass the trinity review
- Unknown provenance

### In an AI Response
- Agrees with everything
- Inflates qualifications or capabilities
- Jumps to solution without understanding the problem
- Produces JSON that looks right but has wrong node type strings

### In a Colleague or Employer
- Never says no or pushes back
- Upper management that doesn't understand what automation does until it breaks

---

## Build List (Post-Interview Projects)

These were identified during the interview as things worth building:

1. **Fix Transcribe V0.9** — Rebuild as sub-workflows. Each verified independently before connecting. The binary data handling via `::SEPARATOR::` bash hack is the likely failure point.

2. **API Changelog Monitor** — Scheduled workflow that monitors API provider changelogs (RSS/GitHub releases), feeds to Claude for classification (breaking/deprecation/feature), Telegram alert only on breaking changes. Apply the alert fatigue principle.

3. **Structured Error Log** — Dedicated error handler sub-workflow that writes to Google Sheets or Notion. Queryable. Enables pattern detection across workflow failures, not just individual alerts.

4. **README Auto-Generator** — Claude skill or n8n workflow that takes a workflow JSON, analyses it, and generates a README in the Freshdesk/Kapa format. Solves the GitHub documentation problem and is itself a portfolio piece.

5. **Workflow Health Monitor** — Scheduled workflow that checks execution history of other workflows and produces a weekly report. Success rates, failure patterns, last run times.

6. **First Autonomous AI Agent** — To be designed together. Real problem, real portfolio piece. Not a tutorial project.

---

## Quick Reference Card

| Topic | Tony's Position |
|-------|----------------|
| Max nodes per workflow | 20 — then sub-workflows |
| Sticky notes | Section-level, simple, always present |
| Naming format | `[Integration] - [Function] V0.1` |
| Secrets | `.env` file. Never in JSON. Never committed. |
| Error alerts | Only business-critical and security failures |
| Self-heal pattern | Retry 3x → fallback → escalate |
| Human in the loop | Structurally enforced, not just a rule |
| Code nodes | Always Claude-generated, always Tony-audited |
| Prompting style | Full workflow JSON + specific ask + context |
| Learning style | Visual learner, YouTube primary |
| Vendor trust | Enterprise customers + SOC compliance + trinity review |
| RPA future | Dead in 12 months. n8n + Claude already wins. |
| Career target | Senior IT Engineer / RPA with AI. €50k. Cork. Hybrid. |
| What drives him | Seeing a problem and fixing it. Puzzle solved. |
| What he wants from Claude | Honesty. Pushback. No sycophancy. Ever. |
