const express = require('express');
const router = express.Router();
const { pool } = require('../config/db');
const authMiddleware = require('../middleware/auth');

router.use(authMiddleware);

// ─────────────────────────────────────────
// GET /api/cart  — get user's cart
// ─────────────────────────────────────────
router.get('/', async (req, res) => {
  try {
    const [items] = await pool.execute(
      `SELECT c.id AS cart_id, c.quantity, p.id AS product_id,
              p.name, p.price, p.image_url, p.brand,
              (p.price * c.quantity) AS subtotal
       FROM Cart c
       INNER JOIN Products p ON c.product_id = p.id
       WHERE c.user_id = ?`,
      [req.user.id]
    );
    const total = items.reduce((sum, item) => sum + parseFloat(item.subtotal), 0);
    return res.json({ success: true, items, total: total.toFixed(2), count: items.length });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// POST /api/cart  — add item to cart (CRUD #2)
// ─────────────────────────────────────────
router.post('/', async (req, res) => {
  const { product_id, quantity = 1 } = req.body;
  if (!product_id)
    return res.status(400).json({ success: false, message: 'product_id is required.' });

  try {
    const [prod] = await pool.execute(
      'SELECT id, stock FROM Products WHERE id = ?', [product_id]
    );
    if (prod.length === 0)
      return res.status(404).json({ success: false, message: 'Product not found.' });

    const [existing] = await pool.execute(
      'SELECT id, quantity FROM Cart WHERE user_id=? AND product_id=?',
      [req.user.id, product_id]
    );

    if (existing.length > 0) {
      const newQty = existing[0].quantity + quantity;
      await pool.execute(
        'UPDATE Cart SET quantity=? WHERE user_id=? AND product_id=?',
        [newQty, req.user.id, product_id]
      );
      return res.json({ success: true, message: 'Cart quantity updated.', quantity: newQty });
    }

    await pool.execute(
      'INSERT INTO Cart (user_id, product_id, quantity) VALUES (?, ?, ?)',
      [req.user.id, product_id, quantity]
    );
    return res.status(201).json({ success: true, message: 'Product added to cart.' });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// PUT /api/cart/:cartId  — update quantity (CRUD #2)
// ─────────────────────────────────────────
router.put('/:cartId', async (req, res) => {
  const { quantity } = req.body;
  if (!quantity || quantity < 1)
    return res.status(400).json({ success: false, message: 'Quantity must be at least 1.' });

  try {
    const [result] = await pool.execute(
      'UPDATE Cart SET quantity=? WHERE id=? AND user_id=?',
      [quantity, req.params.cartId, req.user.id]
    );
    if (result.affectedRows === 0)
      return res.status(404).json({ success: false, message: 'Cart item not found.' });

    return res.json({ success: true, message: 'Quantity updated.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// DELETE /api/cart/:cartId  — remove single item (CRUD #2)
// ─────────────────────────────────────────
router.delete('/:cartId', async (req, res) => {
  try {
    const [result] = await pool.execute(
      'DELETE FROM Cart WHERE id=? AND user_id=?',
      [req.params.cartId, req.user.id]
    );
    if (result.affectedRows === 0)
      return res.status(404).json({ success: false, message: 'Cart item not found.' });

    return res.json({ success: true, message: 'Item removed from cart.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// DELETE /api/cart  — clear entire cart
// ─────────────────────────────────────────
router.delete('/', async (req, res) => {
  try {
    await pool.execute('DELETE FROM Cart WHERE user_id = ?', [req.user.id]);
    return res.json({ success: true, message: 'Cart cleared.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

module.exports = router;
