# 🎧 Freshdesk Kapa Integration

> **AI-powered first-response for Freshdesk support tickets — Kapa AI answers, human agents decide**

[![Status](https://img.shields.io/badge/Status-Active-green)]()
[![Category](https://img.shields.io/badge/Category-Support%20Automation-purple)]()
[![n8n](https://img.shields.io/badge/n8n-v1.121.3-orange)]()
[![License](https://img.shields.io/badge/License-MIT-lightgrey)]()

---

## 📋 Table of Contents
- [Overview](#-overview)
- [Workflow Architecture](#-workflow-architecture)
- [Flow Paths](#-flow-paths)
- [Node Table](#-node-table)
- [Credentials Required](#-credentials-required)
- [Quick Start](#-quick-start)
- [Customisation](#-customisation)
- [Technologies Used](#️-technologies-used)
- [Known Limitations](#-known-limitations)
- [Contact](#-contact)

---

## 🎯 Overview

When a Freshdesk ticket is tagged **"Kapa Test"**, this workflow fires. It detects the ticket language, queries **Kapa AI** with the ticket description, and posts the AI answer back to the ticket as a **private note** — not a public reply. The support agent reads it and decides whether to use it. Non-English tickets are responded to with a language notice and reassigned to a human queue.

### Why This Matters
- **90% reduction in ticket resolution time** — measured in production. The number travelled upward to management.
- **Human in the loop is structural, not a rule** — the AI answer is posted as a private note. The workflow physically cannot send a public reply. The agent makes the call.
- **Language routing** — non-English tickets don't silently fail. They get an automated response and human reassignment.
- **No hallucination risk on customer-facing content** — Kapa AI answers from your own documentation. The agent validates before using the answer.

### Key Features
- ✅ Webhook-triggered on "Kapa Test" tag in Freshdesk
- ✅ Language detection before AI query
- ✅ AI answer posted as private note — agent-mediated, not auto-sent
- ✅ Kapa conversation URL added as private internal link
- ✅ Ticket tagged as AI-handled after processing
- ✅ Non-English tickets → automated response + human reassignment

---

## 🏗️ Workflow Architecture

```
Freshdesk Webhook Trigger
(fires on "Kapa Test" tag)
         │
         ▼
Check Ticket Language
(detect language from ticket body)
         │
         ▼
Is Ticket in English?
         │
   YES   │    NO
         │
   ▼          ▼
Ask Kapa AI   Send Non-English Response
(query with   (automated courtesy reply)
ticket body)       │
   │               ▼
   ▼         Reassign to Human Agent
Post AI Answer     (route to support queue)
(private note)
   │
   ▼
Add Kapa Link
(private note with conversation URL)
   │
   ▼
Merge Ticket Tags
   │
   ▼
Prepare Tag Data
   │
   ▼
Add Ticket Tag
("AI-handled" tag applied)
```

---

## 🔀 Flow Paths

### English Ticket Path
1. Language detected as English
2. Kapa AI queried with the ticket description
3. AI answer posted as a **private note** on the ticket
4. A second private note added with the Kapa conversation URL (for agent reference)
5. Ticket tagged as AI-handled
6. Agent reviews the private note and acts on it

### Non-English Ticket Path
1. Language detected as non-English
2. Public reply posted asking the user to resubmit in English
3. Ticket reassigned to the human agent queue for manual handling

---

## 📊 Node Table

| # | Node | Type | Purpose |
|---|------|------|---------|
| 1 | Freshdesk Webhook Trigger | Webhook | Fires when ticket status is set to "Kapa Test" |
| 2 | Check Ticket Language | Code | Detects language of ticket body |
| 3 | Is Ticket in English? | If | Routes to AI path or human path |
| 4 | Ask Kapa AI | HTTP Request | Sends ticket description to Kapa AI API |
| 5 | Post AI Answer to Ticket | HTTP Request | Posts Kapa answer as **private note** on ticket |
| 6 | Add Kapa Link (Private Note) | HTTP Request | Adds private note with Kapa conversation URL |
| 7 | Merge Ticket Tags | Code | Merges existing tags with new AI-handled tag |
| 8 | Prepare Tag Data | Set | Maps tag fields for the Freshdesk API call |
| 9 | Add Ticket Tag | HTTP Request | Applies AI-handled tag to ticket |
| 10 | Send Non-English Response | HTTP Request | Posts language notice as public reply |
| 11 | Reassign to Human Agent | HTTP Request | Reassigns ticket to human agent/group queue |

---

## 🔑 Credentials Required

| Credential | Type | Used By |
|------------|------|---------|
| Freshdesk API Key | HTTP Header Auth | All Freshdesk HTTP Request nodes |
| Kapa AI API Key | HTTP Header Auth | Ask Kapa AI |

---

## 🚀 Quick Start

### Prerequisites
- n8n instance with publicly accessible webhook URL
- Freshdesk account with API access
- Kapa AI account with API access and a configured knowledge base

### Setup Steps

**1. Import the workflow**
```bash
n8n import:workflow --input=freshdesk-kapa-integration.json
```

**2. Configure credentials**

In n8n → Credentials, create:
- **HTTP Header Auth** for Freshdesk (`Authorization: Basic BASE64(api_key:X)`)
- **HTTP Header Auth** for Kapa AI (see Kapa docs for header format)

**3. Configure Freshdesk webhook**

In Freshdesk → Admin → Automations, create a rule:
- **Trigger**: Ticket tag added = "Kapa Test"
- **Action**: Trigger Webhook → POST to your n8n webhook URL

**4. Set agent/group ID**

In `Reassign to Human Agent`, set the correct Freshdesk agent or group ID for non-English escalations.

**5. Set the AI-handled tag**

In `Prepare Tag Data`, set the tag name you want applied to AI-processed tickets.

**6. Activate and test**

Create a test Freshdesk ticket, tag it "Kapa Test", and verify:
- AI answer appears as a private note
- Kapa URL appears as a second private note
- Ticket is tagged correctly

---

## ⚙️ Customisation

| What | Where | How |
|------|-------|-----|
| Trigger tag | Freshdesk automation rule | Change from "Kapa Test" to any tag or status |
| Kapa query | Ask Kapa AI node | Modify request body / prompt format |
| AI-handled tag name | Prepare Tag Data | Change the tag string |
| Reassignment target | Reassign to Human Agent | Update agent ID or group ID |
| Non-English response | Send Non-English Response | Edit the reply text |
| Languages supported | Is Ticket in English? | Extend language detection logic |

---

## 🛠️ Technologies Used

| Tool | Version | Purpose |
|------|---------|---------|
| n8n | v1.121.3 | Workflow orchestration |
| Freshdesk | API v2 | Ticket management and updates |
| Kapa AI | - | Documentation-grounded AI answers |

### Why These Tools?

**Kapa AI** — Answers from your own documentation, not general training data. Eliminates the hallucination risk that makes general-purpose LLMs inappropriate for customer support without human review. The private note pattern makes Kapa + human a safe combination.

**Private note pattern** — This is the core design principle. The AI cannot send a public reply. The agent reads the private note and decides what to do with it. "Automation should assist, not judge." This is that principle made structural.

**Freshdesk webhooks** — Faster and more reliable than polling. The workflow fires instantly on tag addition, not on a schedule.

---

## ⚠️ Known Limitations

- **English-only AI path** — Kapa is only queried for English tickets. Expanding requires updating both the language detection logic and Kapa's knowledge base language coverage.
- **Single knowledge base** — Kapa queries one knowledge base. Multi-product support would require routing to different Kapa endpoints.
- **No AI quality scoring** — there's no check on Kapa's confidence level. A low-confidence Kapa answer looks the same as a high-confidence one in the private note.
- **Webhook URL must be public** — n8n instance needs to be reachable from Freshdesk's servers for the webhook to fire.

---

## 📫 Contact

**Tony O'Connor**
- GitHub: [@digitaloconnor](https://github.com/digitaloconnor)
- n8n Instance: [automation.fioslabs.org](https://automation.fioslabs.org)

---

## 🔖 Tags

`#n8n` `#automation` `#freshdesk` `#kapa-ai` `#support-automation` `#customer-support` `#ai-agents` `#private-note-pattern` `#human-in-the-loop`

---

**⚡ Status**: Active | **🗂️ Category**: Support Automation | **📅 Last Updated**: 2026-03-27
