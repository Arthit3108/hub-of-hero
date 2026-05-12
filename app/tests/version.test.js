'use strict';

process.env.NODE_ENV = 'test';

const request = require('supertest');
const app = require('../src/index');

describe('GET /version', () => {
  it('should return version info', async () => {
    const res = await request(app).get('/version');
    expect(res.statusCode).toBe(200);
    expect(res.body).toHaveProperty('version');
    expect(res.body).toHaveProperty('node');
    expect(res.body).toHaveProperty('timestamp');
  });
});

describe('GET / (welcome)', () => {
  it('should return welcome with endpoints listed', async () => {
    const res = await request(app).get('/');
    expect(res.statusCode).toBe(200);
    expect(res.body).toHaveProperty('endpoints');
    expect(res.body.endpoints).toHaveProperty('heroes');
    expect(res.body.endpoints).toHaveProperty('health');
  });
});

describe('GET /metrics', () => {
  it('should return Prometheus format', async () => {
    const res = await request(app).get('/metrics');
    expect(res.statusCode).toBe(200);
    expect(res.headers['content-type']).toContain('text/plain');
    expect(res.text).toContain('http_requests_total');
  });
});

describe('Unknown route', () => {
  it('should return 404', async () => {
    const res = await request(app).get('/this-does-not-exist');
    expect(res.statusCode).toBe(404);
  });
});
