const app = require('./app');
const pool = require('./config/db');
const env = require('./config/env');

async function start() {
  await pool.query('SELECT 1');
  app.listen(env.port, '0.0.0.0', () => {
    console.log(`SmartCampus API running on http://0.0.0.0:${env.port}`);
  });
}

start().catch((error) => {
  console.error('Failed to start SmartCampus API:', error.message);
  process.exit(1);
});
