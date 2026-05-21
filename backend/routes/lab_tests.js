const express = require('express');
const db = require('../db');
const router = express.Router();

router.get('/', async (req, res) => {
  const [rows] = await db.query(
    `SELECT l.*, p.full_name as patient, d.full_name as doctor
     FROM lab_tests l
     JOIN patients p ON l.patient_id=p.id
     JOIN doctors d ON l.doctor_id=d.id
     ORDER BY l.test_date DESC`
  );
  res.json(rows);
});

router.post('/', async (req, res) => {
  const { patient_id, doctor_id, test_name, test_date } = req.body;
  const [r] = await db.query(
    'INSERT INTO lab_tests (patient_id,doctor_id,test_name,test_date) VALUES (?,?,?,?)',
    [patient_id, doctor_id, test_name, test_date]
  );
  res.json({ id: r.insertId, message: 'Lab test added' });
});

router.put('/:id', async (req, res) => {
  const { result, status } = req.body;
  await db.query('UPDATE lab_tests SET result=?,status=? WHERE id=?', [result, status, req.params.id]);
  res.json({ message: 'Lab test updated' });
});

module.exports = router;
