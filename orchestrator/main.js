const logger = require('./logger');
const scheduler = require('./scheduler');

const args = process.argv.slice(2);

if (args.includes('--manual')) {
  // Hook for a one-shot run triggered from the shell UI or the deploy box.
  // Replace this with your project's manual entry point.
  logger.info('orchestrator: manual mode (no job wired up yet)');
  process.exit(0);
} else {
  logger.info('orchestrator: scheduled mode');
  scheduler.start();
}
