# Deploy reference

## One-time workstation setup

1. **Generate an SSH key** if you don't already have one:
   ```bash
   ssh-keygen -t ed25519 -C "$(whoami)@$(hostname)"
   ```
2. **Upload the public key to the NAS**: ADM → Account → SSH Keys → paste `~/.ssh/id_ed25519.pub`.
3. **Configure the `nas` SSH alias**:
   ```bash
   ./scripts/setup-ssh-alias.sh
   ```
   This appends a `Host nas` block to `~/.ssh/config` using values from `.env`. Idempotent — safe to re-run.
4. **Confirm it works**:
   ```bash
   ssh nas               # should connect without a password
   ./deploy.sh --check   # should connect and list containers (may be empty)
   ```

## Per-project setup

```bash
cp .env.example .env
```

Fill in at minimum:

| Var | Notes |
|---|---|
| `NAS_HOST` | LAN IP of the NAS, e.g. `10.1.10.254` |
| `NAS_PORT` | SSH port (Asustor default is 8322) |
| `NAS_USER` | Usually `sysop` on Asustor |
| `NAS_DEPLOY_PATH` | Where this project lives on the NAS, e.g. `/volume1/Docker/my-project` |
| `SYSOP_SSH` | Your NAS sudo password (used to run `docker compose` as root over SSH) |
| `STACK_CONTAINERS` | Space-separated `container_name:` values from `docker-compose.yml` |

## How `deploy.sh` works

1. **Load + validate** `.env` via `scripts/lib.sh::load_nas_env`. Refuses to run if any required NAS var is missing or still has a `<placeholder>`.
2. **Rsync** the repo to `$NAS_DEPLOY_PATH/`, excluding `.git`, `node_modules`, `.env.example`.
3. **Ensure data dirs** exist: `data/snapshots`, `data/report`, `data/logs`.
4. **Sync `report/`** into `data/report/` so the nginx container serves the latest dashboard.
5. **`docker compose down`** + `docker rm -f` the containers listed in `STACK_CONTAINERS` (`|| true` so it's safe even on first deploy).
6. **Poll** every 3 seconds (up to 30s) until those containers are gone.
7. **`docker compose up -d --build`** and verify the listed containers are running.

To inspect only, without deploying: `./deploy.sh --check`.

## Helper scripts (all read from `.env`)

| Script | Purpose |
|---|---|
| `./nas-shell.sh` | Interactive SSH into the NAS |
| `./nas-exec.sh <cmd>` | `docker exec` into the `orchestrator` container; use `-c <name>` for a different container |
| `./view-logs.sh` | Print today's log from `data/logs/` |
| `./view-logs.sh --follow` | Stream live stdout from the orchestrator container |
| `./view-logs.sh 2026-05-21` | Print a specific day's log |
| `./view-report.sh` | rsync `data/report/` locally and open `report/index.html` in your browser |

## Troubleshooting

- **`ERROR: .env not found`** — you forgot `cp .env.example .env`.
- **`Permission denied (publickey)`** — public key not uploaded to NAS, or SSH key path in `~/.ssh/config` is wrong.
- **`Sudo: a password is required`** — `SYSOP_SSH` in `.env` is wrong or empty.
- **Containers don't start** — `./deploy.sh --check` to confirm, then `./view-logs.sh --follow` to see why. Often a missing env var or volume path.
- **Stack name collision** — make sure no other project on the NAS uses the same container names (`STACK_CONTAINERS` and `docker-compose.yml` `container_name:` values).
