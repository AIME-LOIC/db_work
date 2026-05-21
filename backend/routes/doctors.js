const express = require('express');
const db = require('../db');
const router = express.Router();

router.get('/', async (req, res) => {
  const [rows] = await db.query('SELECT d.*, dep.name as department FROM doctors d LEFT JOIN departments dep ON d.department_id=dep.id');
  res.json(rows);
});

router.post('/', async (req, res) => {
  const { full_name, specialization, phone, email, department_id } = req.body;
  try {
    const [r] = await db.query(
      'INSERT INTO doctors (full_name,specialization,phone,email,department_id) VALUES (?,?,?,?,?)',
      [full_name, specialization, phone, email, department_id]
    );
    res.json({ id: r.insertId, message: 'Doctor added' });
  } catch (e) {
    res.status(400).json({ error: e.message });
  }
});

router.put('/:id', async (req, res) => {
  const { full_name, specialization, phone, email, department_id } = req.body;
  await db.query(
    'UPDATE doctors SET full_name=?,specialization=?,phone=?,email=?,department_id=? WHERE id=?',
    [full_name, specialization, phone, email, department_id, req.params.id]
  );
  res.json({ message: 'Doctor updated' });
});

router.delete('/:id', async (req, res) => {
  await db.query('DELETE FROM doctors WHERE id=?', [req.params.id]);
  res.json({ message: 'Doctor deleted' });
});

module.exports = router;
