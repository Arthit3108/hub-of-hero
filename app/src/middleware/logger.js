'use strict';

const pino = require('pino');
const config = require('../config');

const logger = pino({
  level: config.logLevel,
  formatters: {
    level: (label) => ({ level: label })
  },
  base: {
    service: 'hub-of-heroes-api',
    version: config.version,
    env: config.env
  },
  timestamp: pino.stdTimeFunctions.isoTime
});

module.exports = logger;
