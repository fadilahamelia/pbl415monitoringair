const telemetryService = require('../services/telemetry.service');

function getSensorHistory(req, res) {
  res.json({
    success: true,
    data: telemetryService.getSensorHistory(req.query.period),
  });
}

module.exports = { getSensorHistory };