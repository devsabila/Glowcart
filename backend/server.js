const express = require('express');
const cors = require('cors');
require('dotenv').config();

const authRoutes      = require('./routes/auth');
const productRoutes   = require('./routes/products');
const cartRoutes      = require('./routes/cart');
const paymentRoutes   = require('./routes/payments');
const categoryRoutes  = require('./routes/categories');
const wishlistRoutes  = require('./routes/wishlist');

const app = express();

// ── Middleware ──────────────────────────
app.use(cors());
app.use(express.json());

// ── Routes ─────────────────────────────
app.use('/api/auth',       authRoutes);
app.use('/api/products',   productRoutes);
app.use('/api/cart',       cartRoutes);
app.use('/api/payments',   paymentRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/wishlist',   wishlistRoutes);

// ── Health check ────────────────────────
app.get('/', (req, res) => {
  res.json({ status: 'GlowCart API is running 🌸', version: '1.0.0' });
});

// ── 404 handler ─────────────────────────
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Route not found.' });
});

// ── Start Server ────────────────────────
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`🌸 GlowCart server running on port ${PORT}`);
});
