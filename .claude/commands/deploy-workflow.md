Deploy a workflow JSON file to the n8n instance at automation.fioslabs.org.

When invoked:

1. If a file path was provided as an argument, use it. Otherwise ask the user which workflow to deploy (list available JSON files in `workflows/`).

2. **Branch guard** — check the current branch:
   ```bash
   git branch --show-current
   ```
   If the current branch is NOT `main`, warn:
   > "You are on branch `<name>`, not `main`. Deploying from a feature branch pushes unreviewed changes to production. Continue? (yes/no)"
   Stop unless the user explicitly confirms.

3. Verify the `.env` file exists with `N8N_API_KEY` set. If not, prompt the user to create it from `.env.example`.

4. Run the deploy script:
   ```bash
   ./scripts/deploy.sh <path-to-workflow.json>
   ```

5. Report the result: workflow name and ID if successful, or the error if not.

6. Remind the user to verify the workflow in the n8n UI at https://automation.fioslabs.org.

**Tip**: For production deployments, prefer the GitHub Actions route — merge the PR to `main`, then trigger **Actions → Deploy Workflow** with the workflow path. This keeps the deploy auditable in the Actions log.
