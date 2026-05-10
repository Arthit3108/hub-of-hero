'use strict';

const express = require('express');
const pinoHttp = require('pino-http');

const config = require('./config');
const logger = require('./middleware/logger');
const { metricsMiddleware } = require('./middleware/metrics');

const heroesRouter = require('./routes/heroes');
const healthRouter = require('./routes/health');
const versionRouter = require('./routes/version');
const metricsRouter = require('./routes/metrics');

const app = express();

// Middleware
app.use(express.json());
app.use(pinoHttp({ logger }));
app.use(metricsMiddleware);

// Welcome
app.get('/', (req, res) => {
  res.json({
    message: 'Welcome to The Hub of Heroes API',
    version: config.version,
    endpoints: {
      heroes: '/api/heroes',
      health: '/health',
      version: '/version',
      metrics: '/metrics'
    }
  });
});

// Routers
app.use('/api/heroes', heroesRouter);
app.use('/health', healthRouter);
app.use('/version', versionRouter);
app.use('/metrics', metricsRouter);

// 404
app.use((req, res) => {
  res.status(404).json({ error: 'Not Found', path: req.path });
});

// Error handler
// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  logger.error({ err }, 'Unhandled error');
  res.status(500).json({ error: 'Internal Server Error' });
});

// Start server (skip ตอน test)
if (require.main === module) {
  const server = app.listen(config.port, () => {
    logger.info(
      { port: config.port, version: config.version, env: config.env },
      'Server started'
    );
  });

  // Graceful shutdown - สำคัญมากตอน rolling update
  const shutdown = (signal) => {
    logger.info({ signal }, 'Shutting down gracefully');
    server.close(() => {
      logger.info('Server closed');
      process.exit(0);
    });
    setTimeout(() => {
      logger.error('Forced shutdown after timeout');
      process.exit(1);
    }, 10000).unref();
  };

  process.on('SIGTERM', () => shutdown('SIGTERM'));
  process.on('SIGINT', () => shutdown('SIGINT'));
}

module.exports = app;
