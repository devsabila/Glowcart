const express = require('express');
const router = express.Router();
const { pool } = require('../config/db');
const authMiddleware = require('../middleware/auth');

router.use(authMiddleware);

// ─────────────────────────────────────────
// POST /api/payments/checkout
// ─────────────────────────────────────────
router.post('/checkout', async (req, res) => {
  const { payment_method } = req.body;
  const validMethods = ['COD', 'CARD', 'JAZZCASH', 'EASYPAISA'];

  if (!payment_method || !validMethods.includes(payment_method))
    return res.status(400).json({ success: false, message: 'Valid payment_method required.' });

  try {
    // Get cart items
    const [items] = await pool.execute(
      `SELECT c.id AS cart_id, c.quantity, p.id AS product_id,
              p.name, p.price, p.image_url, p.brand,
              (p.price * c.quantity) AS subtotal
       FROM Cart c
       INNER JOIN Products p ON c.product_id = p.id
       WHERE c.user_id = ?`,
      [req.user.id]
    );

    if (items.length === 0)
      return res.status(400).json({ success: false, message: 'Cart is empty.' });

    const total = items.reduce((sum, i) => sum + parseFloat(i.subtotal), 0);
    const transactionRef = `TXN-${Date.now()}-${req.user.id}`;
    const status = payment_method === 'COD' ? 'COMPLETED' : 'PENDING';

    // Insert payment record
    const [paymentResult] = await pool.execute(
      'INSERT INTO Payments (user_id, amount, payment_method, payment_status, transaction_ref) VALUES (?, ?, ?, ?, ?)',
      [req.user.id, total, payment_method, status, transactionRef]
    );
    const paymentId = paymentResult.insertId;

    // Insert order items
    for (const item of items) {
      await pool.execute(
        'INSERT INTO OrderItems (payment_id, product_id, quantity, unit_price) VALUES (?, ?, ?, ?)',
        [paymentId, item.product_id, item.quantity, item.price]
      );
    }

    // Clear cart
    await pool.execute('DELETE FROM Cart WHERE user_id = ?', [req.user.id]);

    return res.status(201).json({
      success: true,
      message: 'Order placed successfully.',
      order: {
        payment_id: paymentId,
        transaction_ref: transactionRef,
        total: total.toFixed(2),
        payment_method,
        status,
        items_count: items.length,
      },
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// GET /api/payments/history
// ─────────────────────────────────────────
router.get('/history', async (req, res) => {
  try {
    const [rows] = await pool.execute(
      `SELECT p.id, p.amount, p.payment_method, p.payment_status,
              p.transaction_ref, p.created_at,
              COUNT(oi.id) AS items_count
       FROM Payments p
       LEFT JOIN OrderItems oi ON oi.payment_id = p.id
       WHERE p.user_id = ?
       GROUP BY p.id, p.amount, p.payment_method, p.payment_status,
                p.transaction_ref, p.created_at
       ORDER BY p.created_at DESC`,
      [req.user.id]
    );
    return res.json({ success: true, orders: rows });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

module.exports = router;
