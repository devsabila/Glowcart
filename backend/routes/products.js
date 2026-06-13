const express = require('express');
const router = express.Router();
const { pool } = require('../config/db');
const authMiddleware = require('../middleware/auth');

// ─────────────────────────────────────────
// GET /api/products  — list all (with optional filter/sort)
// ─────────────────────────────────────────
router.get('/', async (req, res) => {
  const { category, sort } = req.query;
  try {
    let query = `
      SELECT p.id, p.name, p.price, p.description, p.image_url,
             p.stock, p.rating, p.brand, c.name AS category, p.created_at
      FROM Products p
      INNER JOIN Categories c ON p.category_id = c.id
    `;
    const params = [];

    if (category) {
      query += ' WHERE c.name = ?';
      params.push(category);
    }

    query += sort === 'price_asc'  ? ' ORDER BY p.price ASC'
           : sort === 'price_desc' ? ' ORDER BY p.price DESC'
           : sort === 'rating'     ? ' ORDER BY p.rating DESC'
           :                         ' ORDER BY p.created_at DESC';

    const [rows] = await pool.execute(query, params);
    return res.json({ success: true, products: rows });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// GET /api/products/search?q=keyword
// ─────────────────────────────────────────
router.get('/search', async (req, res) => {
  const { q } = req.query;
  if (!q) return res.status(400).json({ success: false, message: 'Search keyword required.' });

  try {
    const kw = `%${q}%`;
    const [rows] = await pool.execute(
      `SELECT p.id, p.name, p.price, p.description, p.image_url,
              p.stock, p.rating, p.brand, c.name AS category
       FROM Products p
       INNER JOIN Categories c ON p.category_id = c.id
       WHERE p.name LIKE ? OR p.description LIKE ? OR p.brand LIKE ? OR c.name LIKE ?
       ORDER BY p.rating DESC`,
      [kw, kw, kw, kw]
    );
    return res.json({ success: true, products: rows });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// GET /api/products/categories/all
// ─────────────────────────────────────────
router.get('/categories/all', async (req, res) => {
  try {
    const [rows] = await pool.execute('SELECT * FROM Categories ORDER BY name');
    return res.json({ success: true, categories: rows });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// GET /api/products/:id  — single product
// ─────────────────────────────────────────
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await pool.execute(
      `SELECT p.id, p.name, p.price, p.description, p.image_url,
              p.stock, p.rating, p.brand, c.name AS category
       FROM Products p
       INNER JOIN Categories c ON p.category_id = c.id
       WHERE p.id = ?`,
      [req.params.id]
    );
    if (rows.length === 0)
      return res.status(404).json({ success: false, message: 'Product not found.' });

    return res.json({ success: true, product: rows[0] });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// POST /api/products  — create product (CRUD #1)
// ─────────────────────────────────────────
router.post('/', authMiddleware, async (req, res) => {
  const { name, price, category_id, description, image_url, stock, brand } = req.body;
  if (!name || !price || !category_id)
    return res.status(400).json({ success: false, message: 'name, price, category_id are required.' });

  try {
    const [result] = await pool.execute(
      'INSERT INTO Products (name, price, category_id, description, image_url, stock, brand) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [name, price, category_id, description || '', image_url || '', stock || 0, brand || '']
    );
    const [rows] = await pool.execute(
      `SELECT p.*, c.name AS category FROM Products p
       INNER JOIN Categories c ON p.category_id = c.id
       WHERE p.id = ?`,
      [result.insertId]
    );
    return res.status(201).json({ success: true, product: rows[0] });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// PUT /api/products/:id  — update product (CRUD #1)
// ─────────────────────────────────────────
router.put('/:id', authMiddleware, async (req, res) => {
  const { name, price, category_id, description, image_url, stock, brand } = req.body;
  try {
    const [existing] = await pool.execute(
      'SELECT id FROM Products WHERE id = ?', [req.params.id]
    );
    if (existing.length === 0)
      return res.status(404).json({ success: false, message: 'Product not found.' });

    await pool.execute(
      `UPDATE Products
       SET name=?, price=?, category_id=?, description=?, image_url=?, stock=?, brand=?, updated_at=NOW()
       WHERE id=?`,
      [name, price, category_id, description, image_url, stock, brand, req.params.id]
    );
    return res.json({ success: true, message: 'Product updated.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// ─────────────────────────────────────────
// DELETE /api/products/:id  — delete product (CRUD #1)
// ─────────────────────────────────────────
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const [result] = await pool.execute(
      'DELETE FROM Products WHERE id = ?', [req.params.id]
    );
    if (result.affectedRows === 0)
      return res.status(404).json({ success: false, message: 'Product not found.' });

    return res.json({ success: true, message: 'Product deleted.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

module.exports = router;
