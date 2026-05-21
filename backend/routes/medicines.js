const express = require('express');
const db = require('../db');
const router = express.Router();

router.get('/', async (req, res) => {
  const [rows] = await db.query('SELECT * FROM medicines ORDER BY name');
  res.json(rows);
});

router.post('/', async (req, res) => {
  const { name, category, quantity, unit_price, expiry_date } = req.body;
  const [r] = await db.query(
    'INSERT INTO medicines (name,category,quantity,unit_price,expiry_date) VALUES (?,?,?,?,?)',
    [name, category, quantity, unit_price, expiry_date]
  );
  res.json({ id: r.insertId, message: 'Medicine added' });
});

router.put('/:id', async (req, res) => {
  const { name, category, quantity, unit_price, expiry_date } = req.body;
  await db.query(
    'UPDATE medicines SET name=?,category=?,quantity=?,unit_price=?,expiry_date=? WHERE id=?',
    [name, category, quantity, unit_price, expiry_date, req.params.id]
  );
  res.json({ message: 'Medicine updated' });
});

router.delete('/:id', async (req, res) => {
  await db.query('DELETE FROM medicines WHERE id=?', [req.params.id]);
  res.json({ message: 'Medicine deleted' });
});

module.exports = router;
