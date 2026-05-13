Generate a markdown write-up for an n8n workflow from its JSON export.

When invoked:
1. If a file path was provided as an argument, read that JSON. Otherwise ask the user which workflow JSON to document (list available files in `workflows/`).
2. Read the workflow JSON and extract:
   - Workflow name, active status
   - All nodes: name, type, and purpose
   - Connections between nodes (to build the diagram)
   - Any credential references
3. Generate a markdown file following `docs/workflow-template.md` exactly:
   - Derive the workflow diagram from node connections
   - Fill in the Nodes table from the node list
   - Fill in Credentials from credential references in the JSON
   - Write a clear "What It Does" summary from the workflow structure
   - Set Last Updated to today's date
4. Write the output to `workflows/<category>/<name>.md` alongside the JSON file.
5. If a markdown file already exists at that path, ask before overwriting.
