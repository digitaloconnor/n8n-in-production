# 🧚 Job Fairy — Multi-Board Job Search

> **Searches 10 Irish and global job boards daily, scores every listing with Claude AI against Tony O'Connor's profile, saves all leads to Notion, and sends a Telegram summary of high-scoring matches.**

[![Status](https://img.shields.io/badge/Status-Inactive-red)]()
[![Category](https://img.shields.io/badge/Category-Job%20Search-blue)]()
[![n8n](https://img.shields.io/badge/n8n-v1.121.3-orange)]()
[![License](https://img.shields.io/badge/License-MIT-lightgrey)]()

---

## 📋 Table of Contents
- [Overview](#-overview)
- [Workflow Architecture](#-workflow-architecture)
- [Node Table](#-node-table)
- [Credentials Required](#-credentials-required)
- [Quick Start](#-quick-start)
- [Customisation](#-customisation)
- [Error Handling](#-error-handling)
- [Technologies Used](#️-technologies-used)
- [Known Limitations](#-known-limitations)
- [Changelog](#-changelog)
- [Contact](#-contact)

---

## 🎯 Overview

Job Fairy runs every morning at 8am and fans out across 10 job boards simultaneously — Indeed Ireland, LinkedIn, and IrishJobs.ie via Apify actors, plus ITSearch, TechCareers, Morgan McKinley, Jobgether, Jobsora, RecruitIreland, and Jobs.ie via direct HTTP scraping. Every listing is normalised to a standard schema, then deduplicated against the Notion Job Applications Tracker so already-seen URLs are never processed twice.

Each new job is scored 1–10 by Claude Sonnet 4.6 using Tony's IT Operations CV and a structured rubric covering role fit, salary (€45k floor), location (Cork/hybrid preferred), and company profile (modern SaaS/cloud stack). Listings scoring 7 or above receive a tailored cover letter draft. All scored jobs — high and low — are saved to Notion as Leads. A single Telegram message summarises the day's high-scoring finds with links.

### Why This Matters
- **Coverage** — One scheduled run replaces manually checking 10 separate job boards every day
- **Signal over noise** — Claude filters out management roles, field positions, sub-floor salary, and non-EU remote listings before they ever reach the Notion inbox
- **Ready to apply** — 7+ jobs arrive in Notion with a cover letter draft already written, so the gap between "found" and "applied" is as short as possible

### Key Features
- ✅ 10 job boards searched in parallel each run
- ✅ Apify-backed scraping for Indeed, LinkedIn, and IrishJobs.ie (handles anti-bot)
- ✅ Claude Sonnet 4.6 scoring with Tony's actual CV and criteria embedded in the prompt
- ✅ Cover letters generated only for 7+ jobs — no wasted tokens
- ✅ URL-based deduplication against live Notion database
- ✅ All leads saved to Notion with Status = Lead; high scorers include cover letter
- ✅ Daily Telegram summary with job title, company, score, and URL
- ✅ Failed HTTP scrapers don't break the run — `continueRegularOutput` on all HTTP nodes

---

## 🏗️ Workflow Architecture

```
Daily 8am (Schedule Trigger)
      │
      ├──────────────────────────────────────────────────┐
      │                                                  │
  APIFY BRANCHES (parallel)            HTTP BRANCHES (parallel)
      │                                                  │
  ┌───┴────────────────┐          ┌─────────────────────┘
  │                    │          │
Indeed    LinkedIn    IrishJobs   ITSearch · TechCareers · Morgan McKinley
Run → Data → Norm   Run→Data→Norm   Jobgether · Jobsora · RecruitIreland · Jobs.ie
  │                    │          HTTP Request → Parse (regex)
  └────────┬───────────┘               │
           │                           │
    Merge 1 (Indeed + LinkedIn)        │
           │ ←─── IrishJobs ───────────┤
    Merge 2 (+ IrishJobs)             │
           │ ←─── ITSearch ────────────┤
    Merge 3 (+ ITSearch)              │
           │ ←─── TechCareers ─────────┤
    Merge 4 (+ TechCareers)           │
           │ ←─── Morgan McKinley ─────┤
    Merge 5 (+ Morgan McKinley)        │
           │ ←─── Jobgether ───────────┤
    Merge 6 (+ Jobgether)             │
           │ ←─── Jobsora ─────────────┤
    Merge 7 (+ Jobsora)               │
           │ ←─── RecruitIreland ──────┤
    Merge 8 (+ RecruitIreland)         │
           │ ←─── Jobs.ie ─────────────┘
    Merge 9 (+ Jobs.ie)
           │
    Filter — Remove Empty
           │
    Notion — Check Existing URL (per item)
           │
    Filter — New Jobs Only
           │
    Claude — Score Job (1–10)
           │
    Parse — Score
           │
    IF — Score 7+
     YES │        NO │
         │           │
  Claude Cover    Notion Save
    Letter        Lead (<7)
         │
  Parse Cover Letter
         │
  Notion — Save Lead (7+)
         │
  Aggregate — 7+ Jobs
         │
  Format — Telegram Message
         │
  Telegram — Send Summary
```

---

## 📊 Node Table

| Node | Type | Purpose |
|------|------|---------|
| Daily 8am | Schedule Trigger | Fires every day at 08:00 |
| Indeed — Run Actor | Apify | Runs `MXLpngmVpE8WTESQr` (Indeed IE scraper) for Cork IT roles, waits for completion |
| Indeed — Get Dataset | Apify | Fetches items from the completed run's dataset |
| Indeed — Normalise | Code | Maps Indeed fields → standard schema (title, company, jobUrl, description, salary, location, isRemote, source) |
| LinkedIn — Run Actor | Apify | Runs `curious_coder/linkedin-jobs-scraper` for Cork IT roles |
| LinkedIn — Get Dataset | Apify | Fetches LinkedIn run dataset |
| LinkedIn — Normalise | Code | Maps LinkedIn fields → standard schema (handles field name variations across actor versions) |
| IrishJobs — Run Actor | Apify | Runs `fatihtahta/irishjobs-ie-scraper` (~$4/1k jobs) |
| IrishJobs — Get Dataset | Apify | Fetches IrishJobs run dataset |
| IrishJobs — Normalise | Code | Maps IrishJobs fields → standard schema |
| ITSearch — HTTP Request | HTTP Request | GET `itsearch.ie/jobs/?q=IT+Support+Engineer&l=Cork` |
| ITSearch — Parse | Code | Regex extracts job links and titles from HTML response |
| TechCareers — HTTP Request | HTTP Request | GET `techcareers.ie/jobs/?q=IT+Support+Engineer&l=Cork` |
| TechCareers — Parse | Code | Regex extracts job links and titles from HTML response |
| Morgan McKinley — HTTP Request | HTTP Request | GET `morganmckinley.com/ie/jobs?q=IT+Support+Engineer&l=Cork` |
| Morgan McKinley — Parse | Code | Regex extracts job links, titles, and company names from HTML |
| Jobgether — HTTP Request | HTTP Request | GET `jobgether.com/offer?q=IT+Support+Engineer&location=Ireland` |
| Jobgether — Parse | Code | Regex extracts offer links and titles from HTML |
| Jobsora — HTTP Request | HTTP Request | GET `ie.jobsora.com/?q=IT+Support+Engineer&l=Cork` |
| Jobsora — Parse | Code | Regex extracts job links and titles from HTML |
| RecruitIreland — HTTP Request | HTTP Request | GET `recruitireland.com/jobs/?q=IT+Support+Engineer&location=Cork` |
| RecruitIreland — Parse | Code | Regex extracts job links and titles from HTML |
| Jobs.ie — HTTP Request | HTTP Request | GET `jobs.ie/jobs/?q=IT+Support+Engineer&l=Cork` (may be blocked) |
| Jobs.ie — Parse | Code | Regex extraction with explicit block detection |
| Merge 1–9 | Merge (Append) | Chained merge nodes that synchronise all 10 branches into one stream |
| Filter — Remove Empty | Code | Strips placeholder items emitted by scrapers that returned 0 results |
| Notion — Check Existing URL | HTTP Request | POST to Notion API `/databases/.../query` with URL filter; returns existing pages for this job URL |
| Filter — New Jobs Only | Filter | Passes only items where Notion returned 0 results (URL not seen before) |
| Claude — Score Job | HTTP Request | POST to Anthropic API; system prompt contains Tony's CV summary and scoring rubric; returns `{score, reasoning, salary_flag}` |
| Parse — Score | Code | Extracts score, reasoning, salary_flag from Claude's JSON response |
| IF — Score 7+ | IF | Routes score ≥ 7 to cover letter branch; score < 7 to direct Notion save |
| Claude — Cover Letter | HTTP Request | POST to Anthropic API; system prompt contains Tony's profile and cover letter rules; returns `{cover_letter}` |
| Parse — Cover Letter | Code | Extracts cover_letter text from Claude's JSON response |
| Notion — Save Lead (7+) | HTTP Request | POST to Notion API `/pages`; creates Lead with cover letter, score, reasoning |
| Notion — Save Lead (<7) | HTTP Request | POST to Notion API `/pages`; creates Lead with score and reasoning, no cover letter |
| Aggregate — 7+ Jobs | Aggregate | Collects all 7+ items into a single array for the Telegram message |
| Format — Telegram Message | Code | Builds a Markdown-formatted summary message listing each 7+ job with title, company, score, and URL |
| Telegram — Send Summary | Telegram | Sends the daily summary to Tony's Telegram chat |

---

## 🔑 Credentials Required

| Credential | Type | Where |
|------------|------|-------|
| Apify account | Apify API (existing credential `2fHVRWxcN3E28QOq`) | Indeed, LinkedIn, IrishJobs run/dataset nodes |
| Anthropic API key | Environment variable `ANTHROPIC_API_KEY` | Claude — Score Job, Claude — Cover Letter |
| Notion integration token | Environment variable `NOTION_TOKEN` | Notion — Check Existing URL, Notion — Save Lead (7+), Notion — Save Lead (<7) |
| Telegram Bot | Telegram credential | Telegram — Send Summary |

---

## 🚀 Quick Start

### Prerequisites
- n8n instance (self-hosted with Apify community node installed)
- Apify account with API key (free tier covers Indeed + LinkedIn; IrishJobs ~$4/1k)
- Anthropic API key (Claude Sonnet 4.6)
- Notion integration with access to the Job Applications Tracker database
- Telegram bot token + your chat ID

### Setup Steps

**1. Import the workflow**
```bash
./scripts/deploy.sh workflows/job-search/job-fairy/job-fairy.json
```

**2. Set environment variables in n8n**

Settings → Environment Variables:
```
ANTHROPIC_API_KEY=sk-ant-...
NOTION_TOKEN=secret_...
```

**3. Configure Telegram**

In the **Telegram — Send Summary** node:
- Select or create a Telegram Bot credential (enter your bot token)
- Set `chatId` to your Telegram chat ID (get it by messaging `@userinfobot`)

**4. Verify Apify actor IDs**

Check that these actors exist on apify.com/store:
- `MXLpngmVpE8WTESQr` (Indeed IE scraper) — should already work from the original workflow
- `curious_coder/linkedin-jobs-scraper` — verify still published
- `fatihtahta/irishjobs-ie-scraper` — verify still published

**5. Verify Notion property names**

The workflow writes to these Notion properties: `Company` (title), `Job Title`, `Job URL`, `Status`, `Location`, `Work Type`, `Date Found`, `Salary Range`, `Source`, `Cover Letter`, `Notes`. Names must match your database exactly (case-sensitive). Adjust in the two Notion Save Lead nodes if needed.

**6. Test before activating**

Run manually with the trigger disabled. Confirm:
- At least one Apify branch returns jobs
- Notion dedup query returns valid JSON (check for auth errors)
- Claude scoring returns a valid score JSON
- At least one job appears in Notion as a Lead
- Telegram message arrives

---

## ⚙️ Customisation

| What | Where | How |
|------|-------|-----|
| Search keywords | Indeed — Run Actor `customBody` | Edit the `query` field |
| Search location | All scraper nodes | Change `l=Cork` / `location=Cork` in query params |
| Score threshold for cover letter | IF — Score 7+ | Change the right-hand value from `7` |
| Days of posting (Indeed) | Indeed — Run Actor `customBody` | Change `fromDays` (default: `"1"`) |
| Max results per board | Each scraper's `customBody` or `maxRows` | Reduce to cut Apify costs; increase for broader coverage |
| Add a second search term | Add a second run of each scraper or extend OR query | Clone the Apify branch with a different `query` value |
| Notion database | Notion nodes | Change database ID in the URL/body of all three Notion HTTP nodes |
| CV content in Claude prompt | Claude — Score Job `body` | Update the `system` field with updated CV text |

---

## 🛡️ Error Handling

- **HTTP scrapers**: All 7 HTTP Request nodes have `onError: continueRegularOutput` — a blocked or failed site emits an empty item and the workflow continues
- **Empty scrapers**: `Filter — Remove Empty` strips placeholder `{ _empty: true }` items before dedup, so empty branches don't generate Claude API calls
- **Apify failures**: If an actor run fails, the `Get Dataset` node will receive an error. Consider enabling `Continue On Fail` on the two Apify dataset nodes if actor reliability becomes an issue
- **Claude parse errors**: Both Parse nodes (Score, Cover Letter) have try/catch; parse failures default to score=0 or empty cover letter rather than crashing the run
- **Notion dedup**: If the Notion API returns an error (auth issue, rate limit), the Filter node will see unexpected data. The `results.length` check may pass or fail unpredictably — monitor the first few runs
- **No 7+ jobs**: If no jobs score 7+, the Aggregate node receives 0 items and the Telegram message reads "No high-scoring new jobs found today."

---

## 🛠️ Technologies Used

| Tool | Version | Purpose |
|------|---------|---------|
| n8n | v1.121.3 | Workflow orchestration |
| Apify | — | Managed scraping for Indeed, LinkedIn, IrishJobs.ie |
| Claude Sonnet 4.6 | claude-sonnet-4-6 | Job scoring and cover letter generation |
| Notion API | 2022-06-28 | Deduplication source and lead database |
| Telegram Bot API | — | Daily summary notification |

### Why These Tools?

**Apify** — Handles anti-bot detection, headless rendering, and rate limiting for the three busiest job boards. Free tier covers Indeed and LinkedIn at this scale. Far cheaper and more reliable than maintaining custom scrapers.

**Claude Sonnet 4.6** — Used instead of GPT because it handles nuanced, multi-criteria scoring well and Tony already uses it extensively. Prompt caching would reduce cost further if the system prompt grows.

**Notion API (direct HTTP)** — Used directly rather than the n8n Notion node to get precise control over the filter body for deduplication queries and property payloads for page creation.

---

## ⚠️ Known Limitations

- **HTTP scraper accuracy** — The 7 regex-based scrapers extract URLs and titles from raw HTML. If a site updates its markup, extractions may silently return 0 results. Test each branch periodically and update regexes as needed
- **LinkedIn actor variability** — The LinkedIn actor ID (`curious_coder/linkedin-jobs-scraper`) is a community actor that may change or be removed. Verify before each use
- **IrishJobs.ie cost** — `fatihtahta/irishjobs-ie-scraper` costs ~$4/1,000 jobs. At 50 results/day × 30 days = ~$6/month
- **Jobs.ie blocking** — Jobs.ie is likely to return a blocked response. This is handled gracefully but means that board may never contribute results
- **Notion property name sensitivity** — Property names in the Notion write nodes must match your database exactly, including capitalisation
- **No salary parsing** — Salary text is stored as a string. There is no numeric extraction or comparison; Claude interprets it from context
- **Description truncation** — Descriptions are capped at 3,000 characters to stay within Claude token limits. Long job descriptions are cut off

---

## 📝 Changelog

See [changelog.md](changelog.md) for full version history.

**Latest:** v1.0.0 — 2026-04-28 — Initial build; replaced single-board Indeed workflow with 10-board multi-scraper, Claude scoring, Notion output, and Telegram notifications

---

## 📫 Contact

**Tony O'Connor**
- GitHub: [@digitaloconnor](https://github.com/digitaloconnor)
- n8n Instance: [automation.fioslabs.org](https://automation.fioslabs.org)

---

## 🔖 Tags

`#n8n` `#automation` `#job-search` `#apify` `#claude-ai` `#notion` `#telegram` `#ireland`

---

**⚡ Status**: Inactive (configure credentials before activating) | **🗂️ Category**: job-search | **📅 Last Updated**: 2026-04-28
