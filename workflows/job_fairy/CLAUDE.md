# Job-Factory — Claude Instructions

## Who I Am
- **Name:** Tony O'Connor
- **Role Target:** Senior IT Support Engineer / IT Operations Engineer at internal IT teams (IC — no people management). Pivoted April 2026 — see Pivot Strategy below.
- **LinkedIn:** https://www.linkedin.com/in/tony0connor/
- **GitHub:** https://github.com/digitaloconnor
- **Email:** digital.oconnor@outlook.ie
- **Phone:** 087 785 0558
- **LinkedIn PDF:** `/linkedin/Linkedin_Profile_mar.pdf`
- **Technical context file:** `cv/tony.md` — deep profile, automation philosophy, working style. Read this before tailoring any application materials.
- **Experience:** 16 years in IT, 3 years in automation engineering
- **Current status:** Available — left VeChain Foundation February 2026
- **Location:** Cork, Ireland (will not relocate — family)
- **Timeline:** Urgent — actively searching. Interviews are the priority.

## CV Files
| File | Use When |
| --- | --- |
| `cv/Tony_OConnor_CV_Automation_v2.docx` | Roles focused on automation, n8n, AI, workflow tooling |
| `cv/Tony_OConnor_CV_ITOperations_v2.docx` | Roles focused on IT ops, infrastructure, support leadership |
| `cv/MD/Tony_OConnor_CV_Automation_v2.md` | Markdown version of automation CV (use for reading/editing) |
| `cv/MD/Tony_OConnor_CV_ITOperations_v2.md` | Markdown version of IT Ops CV (use for reading/editing) |
| `cv/Tony_OConnor_CV_Master.md` | Master CV with both variants — use as source of truth for experience |

**CV selection after April 2026 pivot:**
- IT support / sysadmin / internal IT roles → **IT Operations CV** (primary)
- Pure automation / AI / workflow roles → **Automation CV**
- Hybrid roles → IT Operations CV with automation framed as a day-1 differentiator

When tailoring a CV or cover letter, read the relevant markdown CV and `cv/tony.md` first, then adapt to the specific job listing. Do not fabricate experience — reframe and reorder real experience only.

## Core Skills & Stack to Highlight
- n8n (25+ production workflows, 100+ built — across GCP, Azure, Docker)
- Claude AI / LLM integration & prompt engineering
- Microsoft 365 & Entra ID administration
- Google Cloud Platform (GCP)
- Azure & Docker
- Datto RMM & BCDR (backup & DR)
- API integration & Python scripting (Claude-generated, Tony-audited)
- Security automation (phishing detection, SSL monitoring, CompTIA Security+)
- Endpoint management (Intune, Apple Business Manager, MDM)
- SaaS governance & vendor strategy
- IT-Glue documentation
- Key wins: 90% reduction in ticket resolution time (FreshDesk + Kapa.ai), Shield managed service product (20+ enterprise customers)

## Job Search Parameters

### Target Locations
- **Primary:** Cork, Ireland (office / hybrid preferred — Tony wants to go back to the office)
- **Secondary:** Remote (EU only — must be EU-based employer or explicitly EU remote)

### Salary Floor
- **Target:** €50,000 EUR
- **Hard floor:** €45,000 for the right company (modern tech stack, clear automation headroom, good culture)
- Surface roles down to €45k — flag salary clearly so Tony can decide
- Do not surface roles below €45k under any circumstances

### Target Role Titles (specialist/IC focus — no people management required)

**Primary targets (pivot — April 2026):**
- Senior IT Support Engineer
- IT Support Engineer (Level 2 / Level 3)
- IT Operations Engineer
- Systems Administrator
- IT Engineer (internal IT at a tech/SaaS company)
- End User Computing Engineer
- IT Infrastructure Engineer
- Helpdesk Engineer (senior — not L1)

**Secondary targets (keep searching, apply when strong fit):**
- Automation Engineer / Developer
- AI Automation Specialist / Engineer
- Workflow Automation Engineer
- IT Automation Analyst
- Systems Integration Engineer
- Solutions Engineer (internal tooling)

**Do NOT target these — require people management Tony doesn't have:**
- IT Manager / Head of IT
- Cloud Infrastructure Manager
- Digital Transformation Lead
- Infrastructure & Automation Manager
- IT Support Lead / Team Lead (if managing direct reports)

### Target Industries
All industries — cast the widest net possible.

### Target Company Profile (NEW — April 2026 pivot)
The company matters as much as the title now. Prioritise companies that:
- Use modern SaaS tooling internally (M365, Slack, Notion, HubSpot, Salesforce, Jira, etc.)
- Are cloud-native or cloud-forward (GCP, Azure, AWS)
- Use or are interested in AI tools (Claude, ChatGPT, Copilot, etc.)
- Use workflow/automation tools (n8n, Zapier, Make, Power Automate)
- Have a small-to-mid internal IT team where one person can have real impact
- Are in tech, SaaS, fintech, pharma, or professional services

Avoid:
- Pure helpdesk/call centre environments with no automation scope
- Traditional businesses with no SaaS footprint
- Field-heavy roles (no onsite-only field engineer work)
- MSPs unless they have a clear specialist/automation track

**The goal:** Get the job, then bring the automation. This only works if the company has problems worth automating and a culture that will reward it.

### Job Boards to Search
See `jobs/job-sites.md` for the full list with access status and search tips.

**Claude can search these directly:**
- LinkedIn Jobs (ie.indeed.com)
- Indeed Ireland (ie.indeed.com)
- ITSearch (itsearch.ie/locations/cork/)
- Recruit Ireland (recruitireland.com)
- JobsIreland.ie (gov Intreo service)
- Jooble Ireland (ie.jooble.org)

**Tony checks these manually:**
- IrishJobs.ie, Jobs.ie, Glassdoor.ie (block automated access)
- WeWorkRemotely, Remotive, RemoteOK (for EU remote roles)
- Welcome to the Jungle (uk.welcometothejungle.com)

## Companies Already Applied To (Skip These)
- OpenText
- Apple
- Cognizant Life Sciences Manufacturing
- Arctic Wolf
- ECKO
- Broadcom
- Illy
- Logitech
- Dell
- OneIdentity
- E-Frontiers
- AMCS Group
- Barden (Technology Operations Manager role, April 2026)
- Cohesity (rejected Jan 2026 — do not reapply)
- Musgrave (interview in progress)
- Ekco (withdrawn)
- Vision Contracting (applied, follow-up pending)

## Workflow

### 1. Finding Jobs
When asked to find jobs:
1. Search across all job boards listed above
2. Filter: location (Cork or EU remote), salary (≥€50k), role relevance
3. Deduplicate against `jobs/applied.json` and `jobs/leads.json`
4. Save new leads to `jobs/leads.json`
5. Present a ranked shortlist to Tony for review

### 2. Applying to a Job
When Tony approves a lead:
1. Determine which CV is the better base (Automation vs IT Operations)
2. Read the job listing carefully — extract: key skills required, tone, priorities
3. Tailor the CV content to match (do not fabricate experience — reframe/reorder real experience)
4. Draft a cover letter (see template below)
5. Save tailored materials to `applications/<company-name>/`
6. Update Notion job tracker (Status → Applied)
7. Add to `jobs/applied.json`

### 3. Cold Outreach
When asked to do cold outreach:
1. Find the hiring manager or relevant contact (LinkedIn, company website)
2. Draft a cold email using the template in `outreach/templates/cold_email_template.md`
3. Save draft to `outreach/drafts/<company>_cold_email.md`
4. Use Gmail MCP to create a **draft** (never send directly — always draft-first for Tony to review)
5. Log outreach in Notion tracker

### 4. Follow-ups
- Draft follow-up emails 5–7 business days after application or cold email
- Use `outreach/templates/follow_up_template.md`
- Always draft, never send directly

## Notion Job Tracker
- **Page:** https://www.notion.so/333c3615cf7b81f0b23cf0cd1053f100 (Job Factory)
- **Database:** https://www.notion.so/a718a10b2dc44e65a6747d8cd126290d (Job Applications Tracker)
- **Data Source ID:** `38bf64ee-2b16-40b7-848c-fa04dfd559e0`
- Fields: Company, Job Title, Job URL, Status, Location, Work Type, Date Found, Date Applied, Follow-up Date, Salary Range, CV Used, Source, Contact Name, Contact Email, Cold Email Sent, Follow-up Sent, Cover Letter, Notes
- **Status values:** Lead → Applied → Phone Screen → Interview → Final Round → Offer → Rejected → Withdrawn

## Email Signature
```
Tony O'Connor
IT Operations & Automation Solutions Architect
Cork, Ireland
LinkedIn: linkedin.com/in/tony0connor/
```
*(Tony: add your phone number and email address to this before sending any outreach)*

## Pivot Strategy (Added April 2026)

Tony is pivoting from a pure automation job search to targeting **internal IT support roles** at companies where his automation skills can be applied once he's in the door.

**Why:** Cork's automation job market is thin. Tony needs interviews now. He has 16 years IT experience and can compete immediately for senior IT support roles. The plan is: get employed → earn trust → apply automation → become the automation person.

**What this means in practice:**
- IT Operations CV (`Tony_OConnor_CV_ITOperations_v2.docx`) is now the primary weapon
- Automation CV still used for pure automation roles when they appear
- Cover letters for IT support roles should frame automation as a day-1 value-add, not a distraction
- The "overqualification" objection is real — address it directly: Tony wants stability, office/hybrid work, and a company where he can make a visible impact. He's not using this as a stepping stone for 3 months.
- Target companies using modern tooling (see Company Profile section) — the automation angle only works if the company has automatable problems

**The pitch for IT support roles:**
"You're getting a senior IT engineer who will keep the lights on AND systematically eliminate the manual work your team does every day. That's rare."

## Key Rules
- **Never send email directly** — always create Gmail drafts for Tony to review
- **Salary:** Target €50k, hard floor €45k for the right company — always flag the salary situation clearly
- **Never apply to companies in the already-applied list**
- **EU remote only** — do not surface US/global remote-only roles unless Tony asks
- **Draft-first on everything** — cover letters, CV tailors, emails — Tony reviews before anything goes out
- **Prefer Cork office/hybrid roles** over remote when quality is equal
- **IC roles only** — do not surface roles requiring people management (IT Manager, Head of IT, etc.)
- **No field engineer roles** — Tony will not do field/on-road IT work
- **Read tony.md** before tailoring any application — it contains Tony's real automation philosophy, stack details, and how he wants to be positioned
- **Workflow count:** 25+ in production, 100+ built. Use "25+ production workflows" — never use 150+, it's inaccurate
- **Company culture check:** For IT support roles, assess whether the company uses modern SaaS/cloud tools. If they're running on-prem Exchange and paper processes, Tony won't be able to apply his skills — flag this.
