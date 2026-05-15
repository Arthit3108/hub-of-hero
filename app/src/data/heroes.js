'use strict';

// In-memory data storage
// หมายเหตุ: data จะหายเมื่อ restart - เหมาะกับ demo CI/CD ที่เน้น pipeline ไม่ใช่ persistence
let heroes = [];
let nextId = 1;

function reset() {
  heroes = [
    { id: 1, name: 'Iron Coder', power: 'Debug everything', team: 'Avengers' },
    { id: 2, name: 'Captain Deploy', power: 'Zero downtime deployments', team: 'Avengers' },
    { id: 3, name: 'Doctor Docker', power: 'Containerize anything', team: 'X-Men' },
    { id: 4, name: 'The Pipeline', power: 'Automate all the things', team: 'X-Men' },
    { id: 5, name: 'The demo pipeline', power: 'Automate all the things', team: 'Demo' }
  ];
  nextId = 6;
}

// Initialize ตอน import
reset();

function getAll() {
  return heroes;
}

function getById(id) {
  return heroes.find((h) => h.id === parseInt(id, 10));
}

function create({ name, power, team }) {
  const hero = {
    id: nextId++,
    name,
    power,
    team: team || 'Independent'
  };
  heroes.push(hero);
  return hero;
}

function remove(id) {
  const index = heroes.findIndex((h) => h.id === parseInt(id, 10));
  if (index === -1) return false;
  heroes.splice(index, 1);
  return true;
}

module.exports = {
  getAll,
  getById,
  create,
  remove,
  reset
};
