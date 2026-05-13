Deploy a workflow JSON file to the n8n instance at automation.fioslabs.org.

When invoked:
1. If a file path was provided as an argument, use it. Otherwise ask the user which workflow to deploy (list available JSON files in `workflows/`).
2. Verify the `.env` file exists with `N8N_API_KEY` set. If not, prompt the user to create it from `.env.example`.
3. Run the deploy script:

```bash
./scripts/deploy.sh <path-to-workflow.json>
```

4. Report the result: workflow name and ID if successful, or the error if not.
5. Remind the user to verify the workflow in the n8n UI at https://automation.fioslabs.org.
