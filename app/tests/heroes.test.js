'use strict';

process.env.NODE_ENV = 'test';

const request = require('supertest');
const app = require('../src/index');
const heroesData = require('../src/data/heroes');

beforeEach(() => {
  // Reset data ก่อนแต่ละ test เพื่อให้ test independent
  heroesData.reset();
});

describe('GET /api/heroes', () => {
  it('should return list of seeded heroes', async () => {
    const res = await request(app).get('/api/heroes');
    expect(res.statusCode).toBe(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.length).toBe(4);
    expect(res.body[0]).toHaveProperty('name');
  });
});

describe('GET /api/heroes/:id', () => {
  it('should return hero by id', async () => {
    const res = await request(app).get('/api/heroes/1');
    expect(res.statusCode).toBe(200);
    expect(res.body.id).toBe(1);
    expect(res.body.name).toBe('Iron Coder');
  });

  it('should return 404 for non-existent hero', async () => {
    const res = await request(app).get('/api/heroes/9999');
    expect(res.statusCode).toBe(404);
  });
});

describe('POST /api/heroes', () => {
  it('should create a new hero', async () => {
    const res = await request(app)
      .post('/api/heroes')
      .send({ name: 'Test Hero', power: 'Testing', team: 'QA' });

    expect(res.statusCode).toBe(201);
    expect(res.body.name).toBe('Test Hero');
    expect(res.body.id).toBeGreaterThan(0);
  });

  it('should return 400 if name missing', async () => {
    const res = await request(app)
      .post('/api/heroes')
      .send({ power: 'Testing' });

    expect(res.statusCode).toBe(400);
  });

  it('should default team to Independent if not given', async () => {
    const res = await request(app)
      .post('/api/heroes')
      .send({ name: 'Lone Wolf', power: 'Solo' });

    expect(res.statusCode).toBe(201);
    expect(res.body.team).toBe('Independent');
  });
});

describe('DELETE /api/heroes/:id', () => {
  it('should delete an existing hero', async () => {
    const res = await request(app).delete('/api/heroes/1');
    expect(res.statusCode).toBe(204);

    const check = await request(app).get('/api/heroes/1');
    expect(check.statusCode).toBe(404);
  });

  it('should return 404 for non-existent hero', async () => {
    const res = await request(app).delete('/api/heroes/9999');
    expect(res.statusCode).toBe(404);
  });
});
