const express = require('express');

const { getLatestTelemetry, postTelemetry } = require('../../controllers/telemetry.controller');

const router = express.Router();

router.post('/', postTelemetry);
router.get('/latest', getLatestTelemetry);

module.exports = router;