'use strict';

module.exports = {
  port: parseInt(process.env.PORT, 10) || 3000,
  version: process.env.APP_VERSION || '1.0.0',
  env: process.env.NODE_ENV || 'development',
  logLevel: process.env.LOG_LEVEL || 'info',
  // Flag สำหรับ demo rollback - ทำให้ /health return 503
  simulateFailure: process.env.SIMULATE_FAILURE === 'true'
};
