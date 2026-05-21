const express = require('express');
const db = require('../db');
const router = express.Router();

router.get('/', async (req, res) => {
  const [rows] = await db.query(
    `SELECT b.*, p.full_name as patient FROM bills b JOIN patients p ON b.patient_id=p.id ORDER BY b.created_at DESC`
  );
  res.json(rows);
});

router.post('/', async (req, res) => {
  const { patient_id, admission_id, total_amount } = req.body;
  const [r] = await db.query(
    'INSERT INTO bills (patient_id,admission_id,total_amount) VALUES (?,?,?)',
    [patient_id, admission_id || null, total_amount]
  );
  res.json({ id: r.insertId, message: 'Bill created' });
});

router.post('/:id/pay', async (req, res) => {
  const { amount, method } = req.body;
  const billId = req.params.id;
  await db.query('INSERT INTO payments (bill_id,amount,method) VALUES (?,?,?)', [billId, amount, method]);
  await db.query('UPDATE bills SET paid_amount=paid_amount+? WHERE id=?', [amount, billId]);
  await db.query(
    `UPDATE bills SET status=CASE
      WHEN paid_amount>=total_amount THEN 'Paid'
      WHEN paid_amount>0 THEN 'Partial'
      ELSE 'Unpaid' END WHERE id=?`,
    [billId]
  );
  res.json({ message: 'Payment recorded' });
});

module.exports = router;
