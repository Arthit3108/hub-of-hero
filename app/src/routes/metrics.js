'use strict';

const express = require('express');
const { register } = require('../middleware/metrics');

const router = express.Router();

// GET /metrics - Prometheus scrape endpoint (ทีม 3 จะใช้)
router.get('/', async (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(await register.metrics());
});

module.exports = router;
