const express = require('express');
const db = require('../db');
const router = express.Router();

router.get('/', async (req, res) => {
  const [rows] = await db.query('SELECT * FROM patients ORDER BY created_at DESC');
  res.json(rows);
});

router.post('/', async (req, res) => {
  const { full_name, dob, gender, phone, email, address, blood_type } = req.body;
  try {
    const [r] = await db.query(
      'INSERT INTO patients (full_name,dob,gender,phone,email,address,blood_type) VALUES (?,?,?,?,?,?,?)',
      [full_name, dob, gender, phone, email, address, blood_type]
    );
    res.json({ id: r.insertId, message: 'Patient added' });
  } catch (e) {
    res.status(400).json({ error: e.message });
  }
});

router.get('/:id', async (req, res) => {
  const [rows] = await db.query('SELECT * FROM patients WHERE id=?', [req.params.id]);
  res.json(rows[0] || {});
});

router.put('/:id', async (req, res) => {
  const { full_name, dob, gender, phone, email, address, blood_type } = req.body;
  await db.query(
    'UPDATE patients SET full_name=?,dob=?,gender=?,phone=?,email=?,address=?,blood_type=? WHERE id=?',
    [full_name, dob, gender, phone, email, address, blood_type, req.params.id]
  );
  res.json({ message: 'Patient updated' });
});

router.delete('/:id', async (req, res) => {
  await db.query('DELETE FROM patients WHERE id=?', [req.params.id]);
  res.json({ message: 'Patient deleted' });
});

module.exports = router;
