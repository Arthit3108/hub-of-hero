'use strict';

const express = require('express');
const config = require('../config');

const router = express.Router();

// GET /health - Full health check
// CD pipeline จะ poll endpoint นี้หลัง deploy
// ถ้า return non-200 = trigger rollback
router.get('/', (req, res) => {
  // SIMULATE_FAILURE flag สำหรับ demo rollback
  // คน B จะ deploy app ที่ตั้ง flag นี้ -> /health 503 -> rollback ทำงาน
  if (config.simulateFailure) {
    return res.status(503).json({
      status: 'unhealthy',
      reason: 'simulated_failure',
      version: config.version
    });
  }

  res.json({
    status: 'healthy',
    version: config.version,
    uptime: process.uptime(),
    timestamp: new Date().toISOString()
  });
});

// GET /health/live - Liveness (process ยังรันอยู่ไหม)
router.get('/live', (req, res) => {
  res.json({ status: 'alive' });
});

// GET /health/ready - Readiness (พร้อมรับ traffic ไหม)
router.get('/ready', (req, res) => {
  if (config.simulateFailure) {
    return res.status(503).json({ status: 'not_ready' });
  }
  res.json({ status: 'ready' });
});

module.exports = router;
