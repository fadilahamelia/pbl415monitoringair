const telemetryService = require('../services/telemetry.service');

async function postTelemetry(req, res) {
  const entry = await telemetryService.recordTelemetry(req.body);


  if (!entry) {
    return res.status(400).json({
      success: false,
      message: 'Payload sensor tidak valid. Kirim minimal satu nilai numerik: turbidity, ph, tds, atau temperature.',
    });
  }

  return res.status(201).json({
    success: true,
    message: 'Telemetry berhasil diterima.',
    data: entry,
  });
}

function getLatestTelemetry(req, res) {
  const latest = telemetryService.getLatestReading();

  return res.json({
    success: true,
    data: latest,
  });
}

module.exports = {
  postTelemetry,
  getLatestTelemetry,
};

