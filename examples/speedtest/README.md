# examples/speedtest

A complete reference project built on the same pattern as this template. **Not** wired up to run — it lives here so you can copy patterns into your own project.

## What it does

Originally `vpn-speed-tester`: runs nightly AirVPN speed tests through a Gluetun WireGuard container while pausing qBittorrent for the duration, then aggregates results and renders dashboards.

## What to copy from

| Pattern | File |
|---|---|
| Driving docker containers from Node (`dockerode`) | `orchestrator/gluetunManager.js` |
| Calling external HTTP APIs via shared client | `orchestrator/airvpnStatus.js`, `orchestrator/qbtClient.js` |
| Aggregating + writing time-series JSON | `orchestrator/aggregator.js`, `orchestrator/resultsWriter.js`, `orchestrator/snapshotWriter.js` |
| Multi-tab Chart.js dashboard | `report/index.html` |
| Cron registration with a real workload | `orchestrator/scheduler.js` |
| Manual / infinite run modes | `orchestrator/runner.js` |
| docker-compose with a VPN sidecar and `network_mode: "service:..."` | `docker-compose.yml` |

## What NOT to copy

- The `.env.example` here still has AirVPN/qBittorrent vars — don't blend it with your project's `.env.example`.
- The `docker-compose.yml` references paths like `/volume1/Docker/vpn-speed-tester/...` — those won't resolve in a fresh project.

## Why it lives here

Stripping every example out left the template feeling thin — there was no "look at a real one" reference. Keeping it under `examples/` makes the patterns discoverable without polluting the top-level template.

If you want to actually run this project, clone the original `vpn-speed-tester` repo instead of trying to revive it from here.
