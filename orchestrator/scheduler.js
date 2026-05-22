// Skeleton scheduler — register your project's cron jobs here.
// node-cron syntax: 'minute hour day-of-month month day-of-week'
//   '0 3 * * *'   = every day at 3:00 AM
//   '0 * * * *'   = every hour on the hour
//   '*/15 * * * *'= every 15 minutes

const cron = require('node-cron');
const fs = require('fs-extra');
const logger = require('./logger');
const config = require('./config');

function writeHeartbeat() {
  fs.ensureDirSync(config.REPORT_PATH);
  const status = {
    timestamp: new Date().toISOString(),
    healthy: true,
  };
  fs.writeJsonSync(config.STATUS_PATH, status, { spaces: 2 });
  logger.info(`heartbeat → ${config.STATUS_PATH}`);
}

function start() {
  logger.info('scheduler: starting');

  // Heartbeat every hour — proves the pipeline is alive even before you wire
  // up real jobs. Remove or replace once you have project-specific jobs.
  cron.schedule('0 * * * *', writeHeartbeat);

  // Write an initial heartbeat on boot so the dashboard isn't blank.
  writeHeartbeat();

  // ── Add your project's cron jobs below ─────────────────────────────────────
  // cron.schedule('0 3 * * *', () => {
  //   require('./drainLandingZone').run();
  // });
}

module.exports = { start, writeHeartbeat };
