# {emoji} {Workflow Name}

> **{One-line description of what it does and why it matters}**

[![Status](https://img.shields.io/badge/Status-Active-green)]()
[![Category](https://img.shields.io/badge/Category-{Category}-{color})]()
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

{1-2 paragraph description of what the workflow does end-to-end.}

### Why This Matters
- **{Point 1}** — {explanation}
- **{Point 2}** — {explanation}
- **{Point 3}** — {explanation}

### Key Features
- ✅ {Feature 1}
- ✅ {Feature 2}
- ✅ {Feature 3}

---

## 🏗️ Workflow Architecture

```
{Trigger Node}
      │
      ▼
{Processing Node}
      │
      ▼
{Decision Node}
      │
   YES │  NO
      │   │
      ▼   ▼
{Output}  {Alt output}
```

---

## 📊 Node Table

| Node | Type | Purpose |
|------|------|---------|
| {Node name} | {n8n node type} | {What it does} |

---

## 🔑 Credentials Required

| Credential | Type | Used By |
|------------|------|---------|
| {Service} API Key | HTTP Header Auth | {Node name} |

---

## 🚀 Quick Start

### Prerequisites
- n8n instance (self-hosted or cloud)
- {Other prerequisites}

### Setup Steps

**1. Import the workflow**
```bash
n8n import:workflow --input={workflow-name}.json
```

**2. Configure credentials**

In n8n → Credentials, create:
- {Credential 1}
- {Credential 2}

**3. {Other setup steps}**

**4. Test before activating**

{What to test and what good output looks like.}

---

## ⚙️ Customisation

| What | Where | How |
|------|-------|-----|
| {Setting} | {Node name} | {How to change it} |

---

## 🛡️ Error Handling

{How errors are caught, what happens when nodes fail, any retry logic, alert escalation.}

---

## 🛠️ Technologies Used

| Tool | Version | Purpose |
|------|---------|---------|
| n8n | v1.121.3 | Workflow orchestration |
| {Tool} | {version} | {Purpose} |

### Why These Tools?

**{Tool}** — {Why this tool was chosen over alternatives. What problem it solves. Any trade-offs.}

---

## ⚠️ Known Limitations

- {Limitation 1}
- {Limitation 2}

---

## 📝 Changelog

See [changelog.md](changelog.md) for full version history.

**Latest:** {version} — {date} — {one-line summary}

---

## 📫 Contact

**Tony O'Connor**
- GitHub: [@digitaloconnor](https://github.com/digitaloconnor)
- n8n Instance: [automation.fioslabs.org](https://automation.fioslabs.org)

---

## 🔖 Tags

`#n8n` `#automation` `#{tag}` `#{tag}` `#{tag}`

---

**⚡ Status**: Active | **🗂️ Category**: {Category} | **📅 Last Updated**: {YYYY-MM-DD}
