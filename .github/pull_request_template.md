## Summary

<!-- One sentence: what this workflow does and why it was added or changed. -->

## Workflow checklist

- [ ] Every node renamed — no defaults (`HTTP Request`, `Set`, `If`, `Code`, `Webhook`, `Schedule Trigger`, `NoOp`)
- [ ] Yellow sticky note present with full workflow description
- [ ] Section-level sticky notes for each major step
- [ ] Node count ≤ 20 (or sub-workflows used for complexity)
- [ ] No hardcoded API keys — n8n credentials used throughout
- [ ] Personal identifiers stripped (emails, Telegram IDs, Google Sheets IDs, webhook URLs)
- [ ] `.env.example` reflects all required credentials
- [ ] `README.md` updated (architecture diagram, node table, quick start)
- [ ] `changelog.md` updated with new version entry
- [ ] `test-data.json` reflects current expected inputs
- [ ] CI checks passing (`validate`, `secret-scan`)

## Deploy

After merge, trigger the deploy via **Actions → Deploy Workflow** with the workflow path.
