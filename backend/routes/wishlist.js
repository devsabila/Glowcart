const express = require('express');
const router = express.Router();
const { pool } = require('../config/db');
const authMiddleware = require('../middleware/auth');

router.use(authMiddleware);

// ─────────────────────────────────────────
// GET /api/wishlist  — get user's wishlist (CRUD #4)
// ─────────────────────────────────────────
router.get('/', async (req, res) => {
  try {
    const [rows] = await pool.execute(
      `SELECT w.id AS wishlist_id, w.added_at,
              p.id AS product_id, p.name, p.price, p.image_url,
              p.brand, p.rating, p.stock, c.name AS category
       FROM Wishlist w
       INNER JOIN Products p ON w.product_id = p.id
       INNER JOIN Categories c ON p.category_id = c.id
       WHERE w.user_id = ?
       ORDER BY w.added_at DESC`,
      [req.user.id]
    );
    return res.json({ success: true, items: rows, count: rows.length });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// POST /api/wishlist  — add to wishlist (CRUD #4)
// ─────────────────────────────────────────
router.post('/', async (req, res) => {
  const { product_id } = req.body;
  if (!product_id)
    return res.status(400).json({ success: false, message: 'product_id is required.' });

  try {
    const [prod] = await pool.execute(
      'SELECT id FROM Products WHERE id = ?', [product_id]
    );
    if (prod.length === 0)
      return res.status(404).json({ success: false, message: 'Product not found.' });

    const [dup] = await pool.execute(
      'SELECT id FROM Wishlist WHERE user_id=? AND product_id=?',
      [req.user.id, product_id]
    );
    if (dup.length > 0)
      return res.status(409).json({ success: false, message: 'Already in wishlist.' });

    const [result] = await pool.execute(
      'INSERT INTO Wishlist (user_id, product_id) VALUES (?, ?)',
      [req.user.id, product_id]
    );
    return res.status(201).json({
      success: true,
      message: 'Added to wishlist.',
      item: { id: result.insertId },
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// DELETE /api/wishlist/:id  — remove single item (CRUD #4)
// ─────────────────────────────────────────
router.delete('/:id', async (req, res) => {
  try {
    const [result] = await pool.execute(
      'DELETE FROM Wishlist WHERE id=? AND user_id=?',
      [req.params.id, req.user.id]
    );
    if (result.affectedRows === 0)
      return res.status(404).json({ success: false, message: 'Wishlist item not found.' });

    return res.json({ success: true, message: 'Removed from wishlist.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// DELETE /api/wishlist  — clear entire wishlist (CRUD #4)
// ─────────────────────────────────────────
router.delete('/', async (req, res) => {
  try {
    await pool.execute('DELETE FROM Wishlist WHERE user_id = ?', [req.user.id]);
    return res.json({ success: true, message: 'Wishlist cleared.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

module.exports = router;
