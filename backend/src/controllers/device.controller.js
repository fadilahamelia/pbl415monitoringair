const telemetryService = require('../services/telemetry.service');

function getDeviceStatus(req, res) {
  res.json({
    success: true,
    data: telemetryService.getDeviceStatus(),
  });
}

module.exports = { getDeviceStatus };