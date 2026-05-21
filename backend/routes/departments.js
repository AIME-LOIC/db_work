const express = require('express');
const db = require('../db');
const router = express.Router();

router.get('/', async (req, res) => {
  const [rows] = await db.query('SELECT * FROM departments');
  res.json(rows);
});

router.post('/', async (req, res) => {
  const { name, description } = req.body;
  const [r] = await db.query('INSERT INTO departments (name,description) VALUES (?,?)', [name, description]);
  res.json({ id: r.insertId, message: 'Department added' });
});

router.delete('/:id', async (req, res) => {
  await db.query('DELETE FROM departments WHERE id=?', [req.params.id]);
  res.json({ message: 'Department deleted' });
});

module.exports = router;
