# Base template guide

This template gives you the boring parts of a homelab project: SSH ergonomics, deploy script, cron runner, logger, status writer, dashboard. You bring the project logic.

## The mental model

Three machines, three roles:

- **Your laptop** — where you edit code and run `./deploy.sh`.
- **The NAS** — runs the docker stack 24/7. You should rarely need to SSH in manually.
- **The browser** — opens the report dashboard locally (synced via `view-report.sh`).

The orchestrator container is the brain. It runs `node main.js`, which calls `scheduler.start()`, which registers your cron jobs with `node-cron`. Each job typically:
1. Does its work (rsync files, hit an API, run a docker command).
2. Logs via `require('./logger')` — output goes to both stdout and `/data/logs/YYYY-MM-DD.log`.
3. Optionally updates `/data/report/status.json` so the dashboard reflects the new state.

## Starting a new project from this template

1. **Use this template** on GitHub → clone locally.
2. `cp .env.example .env` and fill in NAS connection details + your project's vars.
3. Run `./scripts/setup-ssh-alias.sh` if you haven't already (only needed once per workstation).
4. Edit `docker-compose.yml` to add your project's services. Add their container names to `STACK_CONTAINERS` in `.env`.
5. Write the orchestrator logic:
   - Add modules under `orchestrator/` (e.g. `drainLandingZone.js`, `apiClient.js`).
   - Register cron jobs in `orchestrator/scheduler.js`.
   - Extend `orchestrator/config.js` with project-specific values (read from `process.env`).
6. Run `./deploy.sh`. Watch logs with `./view-logs.sh --follow` and the dashboard with `./view-report.sh`.

## What to change vs leave alone

**Leave alone unless you have a real reason:**
- `scripts/lib.sh` — every helper depends on the functions here.
- `orchestrator/logger.js`, `orchestrator/httpClient.js` — generic, well-tested, no project assumptions.
- The `deploy.sh` lifecycle (sync → teardown → poll → up → verify). Change the variables, not the structure.

**Customize freely:**
- `orchestrator/config.js`, `orchestrator/scheduler.js`, anything new under `orchestrator/`.
- `docker-compose.yml` services list.
- `report/index.html` — replace the key/value grid with whatever your project needs. See `examples/speedtest/report/index.html` for a Chart.js version.
- `STACK_CONTAINERS` in `.env`.

## Where to look for examples

`examples/speedtest/` is a complete project: it spins up a Gluetun WireGuard container, pauses qBittorrent during tests, runs `speedtest-cli` through the tunnel, aggregates results, and renders rich Chart.js dashboards. Read it for patterns on:
- Driving docker containers from Node via `dockerode` (see `gluetunManager.js`).
- Calling external HTTP APIs with the shared `httpClient` (see `airvpnStatus.js`, `qbtClient.js`).
- Aggregating and persisting time-series data (`aggregator.js`, `resultsWriter.js`, `snapshotWriter.js`).
- A multi-tab dashboard with Chart.js (`report/index.html`).
