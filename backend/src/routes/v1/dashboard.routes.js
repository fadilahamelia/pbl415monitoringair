const express = require('express');

const { getLatestDashboard } = require('../../controllers/dashboard.controller');

const router = express.Router();

router.get('/latest', getLatestDashboard);

module.exports = router;