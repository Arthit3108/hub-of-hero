'use strict';

const express = require('express');
const heroesData = require('../data/heroes');

const router = express.Router();

// GET /api/heroes
router.get('/', (req, res) => {
  res.json(heroesData.getAll());
});

// GET /api/heroes/:id
router.get('/:id', (req, res) => {
  const hero = heroesData.getById(req.params.id);
  if (!hero) {
    return res.status(404).json({ error: 'Hero not found' });
  }
  res.json(hero);
});

// POST /api/heroes
router.post('/', (req, res) => {
  const { name, power, team } = req.body;
  if (!name || !power) {
    return res.status(400).json({ error: 'name and power are required' });
  }
  const hero = heroesData.create({ name, power, team });
  res.status(201).json(hero);
});

// DELETE /api/heroes/:id
router.delete('/:id', (req, res) => {
  const ok = heroesData.remove(req.params.id);
  if (!ok) {
    return res.status(404).json({ error: 'Hero not found' });
  }
  res.status(204).send();
});

module.exports = router;
