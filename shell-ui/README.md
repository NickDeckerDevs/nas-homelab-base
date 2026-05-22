# shell-ui (placeholder)

Not built yet. Planned: a browser-served interface with a button row for one-shot actions (trigger a job, restart a container, dump status) plus a live log tailer.

When this exists it will be served by the orchestrator on a separate port (e.g. `:3001`) and `docker-compose.yml` will expose it. For now this folder is a marker so the structure matches the master plan in the root.

Until then, the same outcomes are reachable via:

- `./nas-exec.sh node main.js --manual` — trigger a one-shot run
- `./view-logs.sh --follow` — live log
- `./nas-exec.sh docker compose restart orchestrator` — restart from your laptop
