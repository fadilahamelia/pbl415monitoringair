const telemetryService = require('../services/telemetry.service');

async function getLatestDashboard(req, res) {
  const data = await telemetryService.getLatestDashboard(req.query.period);
  res.json({
    success: true,
    data,
  });
}


module.exports = { getLatestDashboard };