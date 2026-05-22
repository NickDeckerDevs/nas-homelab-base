// Generic config skeleton. Add project-specific values below the divider.
// All paths default to `/data/...` to match the volume mount in docker-compose.yml.

const path = require('path');

const DATA_PATH    = process.env.DATA_PATH    || '/data';
const LOGS_PATH    = process.env.LOGS_PATH    || path.join(DATA_PATH, 'logs');
const REPORT_PATH  = process.env.REPORT_PATH  || path.join(DATA_PATH, 'report');
const STATUS_PATH  = process.env.STATUS_PATH  || path.join(REPORT_PATH, 'status.json');

const LOG_LEVEL = process.env.LOG_LEVEL || 'info';

// ── Project-specific config goes below ───────────────────────────────────────
// Example:
// const MY_API_BASE = process.env.MY_API_BASE || 'http://example.com';
// const DRAIN_HOUR  = parseInt(process.env.DRAIN_HOUR || '3', 10);

module.exports = {
  DATA_PATH,
  LOGS_PATH,
  REPORT_PATH,
  STATUS_PATH,
  LOG_LEVEL,
};
