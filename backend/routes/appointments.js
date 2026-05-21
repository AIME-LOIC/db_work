const express = require('express');
const db = require('../db');
const router = express.Router();

router.get('/', async (req, res) => {
  const [rows] = await db.query(
    `SELECT a.*, p.full_name as patient, d.full_name as doctor
     FROM appointments a
     JOIN patients p ON a.patient_id=p.id
     JOIN doctors d ON a.doctor_id=d.id
     ORDER BY a.appointment_date DESC`
  );
  res.json(rows);
});

router.post('/', async (req, res) => {
  const { patient_id, doctor_id, appointment_date, notes } = req.body;
  try {
    const [r] = await db.query(
      'INSERT INTO appointments (patient_id,doctor_id,appointment_date,notes) VALUES (?,?,?,?)',
      [patient_id, doctor_id, appointment_date, notes]
    );
    res.json({ id: r.insertId, message: 'Appointment scheduled' });
  } catch (e) {
    res.status(400).json({ error: e.message });
  }
});

router.put('/:id', async (req, res) => {
  const { status } = req.body;
  await db.query('UPDATE appointments SET status=? WHERE id=?', [status, req.params.id]);
  res.json({ message: 'Appointment updated' });
});

router.delete('/:id', async (req, res) => {
  await db.query('DELETE FROM appointments WHERE id=?', [req.params.id]);
  res.json({ message: 'Appointment deleted' });
});

module.exports = router;
