const express = require('express');
const cors = require('cors');

const dashboardRoutes = require('./routes/v1/dashboard.routes');
const sensorRoutes = require('./routes/v1/sensors.routes');
const deviceRoutes = require('./routes/v1/device.routes');
const telemetryRoutes = require('./routes/v1/telemetry.routes');

function createApp() {
  const app = express();
  const apiPrefix = process.env.API_PREFIX || '/api/v1';

  app.use(cors());
  app.use(express.json());

  app.get('/health', (req, res) => {
    res.json({ success: true, message: 'HydroSmart backend is running' });
  });

  app.use(`${apiPrefix}/dashboard`, dashboardRoutes);
  app.use(`${apiPrefix}/sensors`, sensorRoutes);
  app.use(`${apiPrefix}/device`, deviceRoutes);
  app.use(`${apiPrefix}/telemetry`, telemetryRoutes);

  app.use((req, res) => {
    res.status(404).json({
      success: false,
      message: `Route not found: ${req.method} ${req.originalUrl}`,
    });
  });

  return app;
}

module.exports = { createApp };