'use strict';

process.env.NODE_ENV = 'test';

const request = require('supertest');
const app = require('../src/index');
const config = require('../src/config');

afterEach(() => {
  config.simulateFailure = false;
});

describe('GET /health', () => {
  it('should return 200 with status healthy when normal', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('healthy');
    expect(res.body).toHaveProperty('version');
    expect(res.body).toHaveProperty('uptime');
  });

  it('should return 503 when SIMULATE_FAILURE is on (rollback trigger)', async () => {
    config.simulateFailure = true;
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(503);
    expect(res.body.status).toBe('unhealthy');
    expect(res.body.reason).toBe('simulated_failure');
  });
});

describe('GET /health/live', () => {
  it('should return 200 alive', async () => {
    const res = await request(app).get('/health/live');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('alive');
  });
});

describe('GET /health/ready', () => {
  it('should return 200 ready when normal', async () => {
    const res = await request(app).get('/health/ready');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('ready');
  });

  it('should return 503 not_ready when SIMULATE_FAILURE is on', async () => {
    config.simulateFailure = true;
    const res = await request(app).get('/health/ready');
    expect(res.statusCode).toBe(503);
  });
});
