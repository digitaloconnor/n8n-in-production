Build a new n8n workflow from a description.

When invoked, ask the user:
1. What should this workflow do? (business purpose, trigger, steps, output)
2. What category does it belong to? (e.g. secops, support, devops)
3. What is the kebab-case name? (e.g. slack-alert-on-error)

Then produce two artifacts:

**1. Workflow JSON** (`workflows/<category>/<name>.json`)
- Valid n8n workflow export format
- Include `name`, `nodes`, `connections`, `settings`, `staticData` fields
- Leave `id` blank (will be assigned by n8n on first deploy)
- Use realistic node types matching the described integrations

**2. Markdown write-up** (`workflows/<category>/<name>.md`)
- Follow the template in `docs/workflow-template.md` exactly
- Fill in all sections based on the workflow you designed

After writing both files, remind the user to:
- Review the JSON and adjust credentials/node IDs as needed
- Run `./scripts/deploy.sh workflows/<category>/<name>.json` to push to n8n
