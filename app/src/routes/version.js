'use strict';

const express = require('express');
const config = require('../config');

const router = express.Router();

// GET /version
// ใช้พิสูจน์ว่า rollback ทำงานจริง: เห็น version เปลี่ยนจาก 1.0.1 -> 1.0.0
router.get('/', (req, res) => {
  res.json({
    version: config.version,
    env: config.env,
    node: process.version,
    timestamp: new Date().toISOString()
  });
});

module.exports = router;
