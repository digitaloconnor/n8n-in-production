# How to Upgrade n8n

n8n runs in Docker on your Mac, tunneled to the web via Cloudflare. The compose file uses `n8nio/n8n:latest`, so upgrading is a pull-and-restart — no file edits required.

**Docker Compose file:** `/Users/tonyoconnor/Documents/Projects/Local-n8n/docker-compose.yml`

---

## Steps

**1. Pull the latest image**

```bash
cd ~/Documents/Projects/Local-n8n && docker compose pull n8n
```

**2. Restart the container**

```bash
docker compose up -d n8n
```

**3. Confirm the new version**

```bash
docker logs n8n --tail 30
```

Look for `Version: x.x.x` in the output. Then verify at **automation.fioslabs.org → Settings → About n8n**.

---

## Notes

- Data lives in named Docker volumes (`n8n_data`, `postgres_data`) and is untouched by this process.
- n8n runs any required database migrations automatically on first boot after upgrade.
- After a major version jump, check **Settings → Community Nodes** — some may need reinstalling.
- The `version` attribute warning from Docker Compose is harmless (deprecated field in the compose file).
