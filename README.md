# nas-homelab-base

A reusable starting point for homelab projects that deploy a Docker stack to an Asustor (or any SSH-accessible) NAS. Click **Use this template** on GitHub to spawn a new project from this base.

## What you get out of the box

- **`deploy.sh`** — one command syncs the repo over rsync, tears down the old stack, brings up the new one, verifies health.
- **NAS connection helpers** — `nas-shell.sh`, `nas-exec.sh`, `view-logs.sh`, `view-report.sh`, and a `scripts/setup-ssh-alias.sh` that wires up `ssh nas` in your `~/.ssh/config`.
- **Orchestrator skeleton** — Node.js cron runner (`node-cron`) with a generic logger, axios wrapper, and a heartbeat job that writes `status.json` every hour so the dashboard is alive on day one.
- **Report dashboard** — a tiny static HTML page that fetches `status.json` and renders a key/value grid. Bring your own charts if you need them; `examples/speedtest/report/index.html` shows a Chart.js version.
- **Reference implementation** in `examples/speedtest/` — the full AirVPN/qBittorrent/speedtest orchestrator this template was extracted from. Read it when you want to see a real working project built on the same pattern.

## Quickstart

```bash
# 1. Use this template on GitHub → clone the new repo locally
git clone git@github.com:<you>/<your-project>.git
cd <your-project>

# 2. Configure NAS connection
cp .env.example .env
$EDITOR .env          # fill in NAS_HOST, NAS_PORT, NAS_USER, NAS_DEPLOY_PATH, SYSOP_SSH

# 3. One-time SSH ergonomics
./scripts/setup-ssh-alias.sh
ssh-keygen -t ed25519 -C "$(whoami)@$(hostname)"   # if you don't already have a key
# Upload ~/.ssh/id_ed25519.pub to the NAS via ADM → Account → SSH Keys
ssh nas               # should connect without a password

# 4. Deploy the (empty) stack to prove the pipeline works
./deploy.sh
./view-report.sh      # opens report/index.html in your browser
```

The dashboard will show a heartbeat timestamp updated hourly. Now you have a working stack — start adding your project's services to `docker-compose.yml` and cron jobs to `orchestrator/scheduler.js`.

## Layout

```
.
├── deploy.sh                   # sync + restart stack on NAS
├── view-report.sh              # rsync report/ from NAS, open in browser
├── view-logs.sh                # cat or follow today's log
├── nas-shell.sh                # interactive ssh nas
├── nas-exec.sh                 # docker exec into a container on the NAS
├── scripts/
│   ├── lib.sh                  # shared shell helpers (load_nas_env, etc.)
│   └── setup-ssh-alias.sh      # add `Host nas` block to ~/.ssh/config
├── orchestrator/               # node cron runner + logger + http client
├── docker-compose.yml          # orchestrator + nginx report server (add your services)
├── report/                     # static dashboard, reads status.json
├── shell-ui/                   # placeholder for the planned browser terminal UI
├── examples/
│   └── speedtest/              # full reference project this template was stripped from
└── documentation/
    ├── base-template-guide.md
    ├── deploy-reference.md
    └── reporting-reference.md
```

## Day-to-day commands

| What | How |
|---|---|
| Deploy your changes | `./deploy.sh` |
| Check what's running | `./deploy.sh --check` |
| SSH into the NAS | `./nas-shell.sh` (or `ssh nas` after running `setup-ssh-alias.sh`) |
| Run a command in the orchestrator container | `./nas-exec.sh node main.js --manual` |
| Read today's log | `./view-logs.sh` |
| Follow live orchestrator logs | `./view-logs.sh --follow` |
| Pull and open the dashboard | `./view-report.sh` |

Full reference in [documentation/deploy-reference.md](documentation/deploy-reference.md).

## License

Use it however you like.
