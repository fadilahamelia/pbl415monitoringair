const express = require('express');

const { getSensorHistory } = require('../../controllers/sensor.controller');

const router = express.Router();

router.get('/history', getSensorHistory);

module.exports = router;