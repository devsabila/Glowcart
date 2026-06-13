const express = require('express');
const router = express.Router();
const { pool } = require('../config/db');
const authMiddleware = require('../middleware/auth');

// ─────────────────────────────────────────
// GET /api/categories  — list all
// ─────────────────────────────────────────
router.get('/', async (req, res) => {
  try {
    const [rows] = await pool.execute('SELECT * FROM Categories ORDER BY name');
    return res.json({ success: true, categories: rows });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// GET /api/categories/:id  — single category
// ─────────────────────────────────────────
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await pool.execute(
      'SELECT * FROM Categories WHERE id = ?', [req.params.id]
    );
    if (rows.length === 0)
      return res.status(404).json({ success: false, message: 'Category not found.' });

    return res.json({ success: true, category: rows[0] });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// POST /api/categories  — create category (CRUD #3)
// ─────────────────────────────────────────
router.post('/', authMiddleware, async (req, res) => {
  const { name, icon_url } = req.body;
  if (!name || !name.trim())
    return res.status(400).json({ success: false, message: 'Category name is required.' });

  try {
    const [dup] = await pool.execute(
      'SELECT id FROM Categories WHERE name = ?', [name.trim()]
    );
    if (dup.length > 0)
      return res.status(409).json({ success: false, message: 'Category already exists.' });

    const [result] = await pool.execute(
      'INSERT INTO Categories (name, icon_url) VALUES (?, ?)',
      [name.trim(), icon_url || '']
    );
    const [rows] = await pool.execute(
      'SELECT * FROM Categories WHERE id = ?', [result.insertId]
    );
    return res.status(201).json({ success: true, category: rows[0] });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// PUT /api/categories/:id  — update (CRUD #3)
// ─────────────────────────────────────────
router.put('/:id', authMiddleware, async (req, res) => {
  const { name, icon_url } = req.body;
  if (!name || !name.trim())
    return res.status(400).json({ success: false, message: 'Category name is required.' });

  try {
    const [existing] = await pool.execute(
      'SELECT id FROM Categories WHERE id = ?', [req.params.id]
    );
    if (existing.length === 0)
      return res.status(404).json({ success: false, message: 'Category not found.' });

    await pool.execute(
      'UPDATE Categories SET name=?, icon_url=? WHERE id=?',
      [name.trim(), icon_url || '', req.params.id]
    );
    const [rows] = await pool.execute(
      'SELECT * FROM Categories WHERE id = ?', [req.params.id]
    );
    return res.json({ success: true, category: rows[0] });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// DELETE /api/categories/:id  — delete (CRUD #3)
// ─────────────────────────────────────────
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const [refCheck] = await pool.execute(
      'SELECT COUNT(*) AS cnt FROM Products WHERE category_id = ?', [req.params.id]
    );
    if (refCheck[0].cnt > 0)
      return res.status(400).json({
        success: false,
        message: 'Cannot delete category with existing products. Reassign or delete products first.',
      });

    const [result] = await pool.execute(
      'DELETE FROM Categories WHERE id = ?', [req.params.id]
    );
    if (result.affectedRows === 0)
      return res.status(404).json({ success: false, message: 'Category not found.' });

    return res.json({ success: true, message: 'Category deleted.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

module.exports = router;
