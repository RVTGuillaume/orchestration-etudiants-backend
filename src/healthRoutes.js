const { STATES } = require('mongoose');

const PING_TIMEOUT_MS = 1500;

function registerHealthRoutes(app, getConnection) {
  // Reuse only an in-flight check, never a cached successful outcome.
  let inFlight;

  async function mongoIsReady() {
    const connection = getConnection();
    const db = connection?.db;
    if (connection?.readyState !== STATES.connected || !db) return false;

    try {
      if (inFlight?.db !== db) {
        const current = { db };
        current.result = Promise.resolve()
          .then(() => db.command({ ping: 1 }, { timeoutMS: PING_TIMEOUT_MS }))
          .finally(() => {
            if (inFlight === current) inFlight = undefined;
          });
        inFlight = current;
      }
      const response = await inFlight.result;
      return response?.ok === 1 &&
        connection.readyState === STATES.connected && connection.db === db;
    } catch {
      // Health endpoints never expose errors, hosts or connection settings.
      return false;
    }
  }

  app.get('/health/live', (_req, res) => {
    res.set('Cache-Control', 'no-store').json({ status: 'alive' });
  });

  app.get('/health/ready', async (_req, res) => {
    const ready = await mongoIsReady();
    res.set('Cache-Control', 'no-store')
      .status(ready ? 200 : 503)
      .json({ status: ready ? 'ready' : 'not_ready' });
  });
}

module.exports = { registerHealthRoutes, PING_TIMEOUT_MS };
