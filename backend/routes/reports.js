const express = require('express');
const db = require('../db');
const router = express.Router();

router.get('/monthly', async (req, res) => {
  const { month, year } = req.query;
  const [patients] = await db.query(
    'SELECT COUNT(*) as total FROM patients WHERE MONTH(created_at)=? AND YEAR(created_at)=?',
    [month, year]
  );
  const [appointments] = await db.query(
    'SELECT COUNT(*) as total FROM appointments WHERE MONTH(appointment_date)=? AND YEAR(appointment_date)=?',
    [month, year]
  );
  const [revenue] = await db.query(
    'SELECT SUM(amount) as total FROM payments WHERE MONTH(payment_date)=? AND YEAR(payment_date)=?',
    [month, year]
  );
  const [admissions] = await db.query(
    'SELECT COUNT(*) as total FROM admissions WHERE MONTH(admission_date)=? AND YEAR(admission_date)=?',
    [month, year]
  );
  res.json({
    new_patients: patients[0].total,
    appointments: appointments[0].total,
    revenue: revenue[0].total || 0,
    admissions: admissions[0].total
  });
});

module.exports = router;
