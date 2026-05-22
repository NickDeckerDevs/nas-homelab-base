# Reporting reference

The orchestrator writes a single JSON file that the dashboard reads. Keep it that way — one source of truth, no API surface to maintain.

## Data flow

```
orchestrator/scheduler.js
  └─ cron('0 * * * *') → writeHeartbeat()
                          └─ writes /data/report/status.json

nginx report-server (in docker-compose.yml)
  └─ serves /data/report/ at http://<NAS_HOST>:9191

your laptop
  └─ ./view-report.sh
       └─ rsync /data/report/ → ./report/
       └─ open ./report/index.html
```

## status.json schema

The template ships with a minimal heartbeat shape. Extend it freely — the dashboard is a key/value grid, so any flat JSON renders sensibly.

**Minimal (out of the box):**
```json
{
  "timestamp": "2026-05-22T08:00:00.000Z",
  "healthy": true
}
```

**Real project example:**
```json
{
  "timestamp": "2026-05-22T08:00:00.000Z",
  "healthy": true,
  "last_drain": "2026-05-22T03:02:14.000Z",
  "files_moved_last_drain": 143,
  "landing_zone_gb": 2.4,
  "landing_zone_max_gb": 10,
  "library_gb": 847.3
}
```

**Special keys recognized by `report/index.html`:**

| Key | Behavior |
|---|---|
| `timestamp` | Shown as "Last updated: …" in the header |
| `healthy` | Boolean → green ✓ or red ✗ in the grid |

Everything else renders as a plain key/value row. Objects/arrays get stringified — replace `report/index.html` with custom rendering if you need richer visuals.

## Writing to status.json from your jobs

Use the helper exported from `scheduler.js`:

```js
const { writeHeartbeat } = require('./scheduler');
```

Or write directly with `fs-extra`:

```js
const fs = require('fs-extra');
const config = require('./config');

fs.ensureDirSync(config.REPORT_PATH);
fs.writeJsonSync(config.STATUS_PATH, {
  timestamp: new Date().toISOString(),
  healthy: true,
  // ...your fields
}, { spaces: 2 });
```

## Logs

Every `logger.info/warn/error/debug` call writes:
- To stdout (captured by `docker logs orchestrator`)
- To `/data/logs/YYYY-MM-DD.log` on the NAS

Read them with `./view-logs.sh`, `./view-logs.sh --follow`, or `./view-logs.sh 2026-05-21`.

## When the minimal dashboard isn't enough

`examples/speedtest/report/index.html` is a full Chart.js dashboard: multiple tabs, time-series charts, server tier heatmaps. Read it for patterns on:
- Loading multiple JSON files (`results.json`, `server-data.json`, snapshots index).
- Chart.js setup with dark theme + tabular-numeric axes.
- Tab switching without a framework.
- Computed columns (efficiency ratios, tier classification).

The pattern is the same — orchestrator writes JSON, browser fetches it — just with more data.
