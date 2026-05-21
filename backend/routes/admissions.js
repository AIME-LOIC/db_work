const express = require('express');
const db = require('../db');
const router = express.Router();

router.get('/', async (req, res) => {
  const [rows] = await db.query(
    `SELECT a.*, p.full_name as patient, d.full_name as doctor
     FROM admissions a
     JOIN patients p ON a.patient_id=p.id
     JOIN doctors d ON a.doctor_id=d.id
     ORDER BY a.admission_date DESC`
  );
  res.json(rows);
});

router.post('/', async (req, res) => {
  const { patient_id, doctor_id, room_number, admission_date, diagnosis } = req.body;
  const [r] = await db.query(
    'INSERT INTO admissions (patient_id,doctor_id,room_number,admission_date,diagnosis) VALUES (?,?,?,?,?)',
    [patient_id, doctor_id, room_number, admission_date, diagnosis]
  );
  res.json({ id: r.insertId, message: 'Patient admitted' });
});

router.put('/:id', async (req, res) => {
  const { discharge_date, status } = req.body;
  await db.query('UPDATE admissions SET discharge_date=?,status=? WHERE id=?', [discharge_date, status, req.params.id]);
  res.json({ message: 'Admission updated' });
});

module.exports = router;
