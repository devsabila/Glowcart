-- =============================================================
-- GlowCart Database Schema + Seed Data
-- =============================================================
-- HOW TO IMPORT:
--
--   Option A — phpMyAdmin (XAMPP):
--     1. Open http://localhost/phpmyadmin
--     2. Click "Import" tab → choose this file → Go
--
--   Option B — MySQL CLI:
--     mysql -u root -proot < database.sql
--
-- Run this ONCE. Re-running is safe (uses IF NOT EXISTS / IGNORE).
-- =============================================================

CREATE DATABASE IF NOT EXISTS glowcart
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE glowcart;

-- ─────────────────────────────────────────
-- 1. Users
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Users (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(255)  NOT NULL,
  email      VARCHAR(255)  NOT NULL UNIQUE,
  password   VARCHAR(255)  NOT NULL,
  avatar_url VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────
-- 2. Categories
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Categories (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(255) NOT NULL UNIQUE,
  icon_url   VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────
-- 3. Products  (JOINs Categories for c.name AS category)
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Products (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(255)   NOT NULL,
  price       DECIMAL(10,2)  NOT NULL,
  category_id INT            NOT NULL,
  description LONGTEXT,
  image_url   VARCHAR(500),
  stock       INT DEFAULT 0,
  brand       VARCHAR(255),
  rating      DECIMAL(3,2)   DEFAULT 0.00,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES Categories(id),
  INDEX idx_category_id (category_id),
  INDEX idx_rating (rating)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────
-- 4. Cart
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Cart (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT NOT NULL,
  product_id INT NOT NULL,
  quantity   INT DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_product (user_id, product_id),
  FOREIGN KEY (user_id)    REFERENCES Users(id)    ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES Products(id) ON DELETE CASCADE,
  INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────
-- 5. Wishlist
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Wishlist (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT NOT NULL,
  product_id INT NOT NULL,
  added_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_product (user_id, product_id),
  FOREIGN KEY (user_id)    REFERENCES Users(id)    ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES Products(id) ON DELETE CASCADE,
  INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────
-- 6. Payments
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS Payments (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  user_id         INT           NOT NULL,
  amount          DECIMAL(10,2) NOT NULL,
  payment_method  VARCHAR(50)   NOT NULL,
  payment_status  VARCHAR(50)   NOT NULL DEFAULT 'PENDING',
  transaction_ref VARCHAR(255)  NOT NULL UNIQUE,
  created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE,
  INDEX idx_user_id (user_id),
  INDEX idx_status  (payment_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────
-- 7. OrderItems
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS OrderItems (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  payment_id INT           NOT NULL,
  product_id INT           NOT NULL,
  quantity   INT           NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (payment_id) REFERENCES Payments(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES Products(id),
  INDEX idx_payment_id (payment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =============================================================
-- SEED DATA
-- =============================================================

-- ─────────────────────────────────────────
-- Categories (6)
-- ─────────────────────────────────────────
INSERT IGNORE INTO Categories (id, name, icon_url) VALUES
  (1, 'Skincare',           'https://images.unsplash.com/photo-1573461160327-b450ce3d8e7f?auto=format&fit=crop&w=80&h=80'),
  (2, 'Makeup',             'https://images.unsplash.com/photo-1625093742435-6fa192b6fb10?auto=format&fit=crop&w=80&h=80'),
  (3, 'Haircare',           'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=80&h=80'),
  (4, 'Fragrance',          'https://images.unsplash.com/photo-1594125311687-3b1b3eafa9f4?auto=format&fit=crop&w=80&h=80'),
  (5, 'Nail Care',          'https://images.unsplash.com/photo-1620804464794-d0410e95fbe5?auto=format&fit=crop&w=80&h=80'),
  (6, 'Tools & Accessories','https://images.unsplash.com/photo-1522338242992-e1a54906a8da?auto=format&fit=crop&w=80&h=80');

-- ─────────────────────────────────────────
-- Products (24 — 4 per category)
-- ─────────────────────────────────────────
INSERT IGNORE INTO Products (id, name, price, category_id, description, image_url, stock, brand, rating) VALUES

-- Skincare
(1,  'Vitamin C Brightening Serum',
     2500.00, 1,
     'Brightens dull skin, fades dark spots, and evens skin tone with 20% pure Vitamin C complex. Dermatologist tested.',
     'https://images.unsplash.com/photo-1573461160327-b450ce3d8e7f?auto=format&fit=crop&w=400&h=400', 50, 'Olay', 4.8),

(2,  'Hyaluronic Acid Moisturizer',
     1800.00, 1,
     'Deep hydration formula with 3 types of hyaluronic acid. Plumps fine lines and locks moisture for 72 hours.',
     'https://images.unsplash.com/photo-1620916297397-a4a5402a3c6c?auto=format&fit=crop&w=400&h=400', 75, 'Neutrogena', 4.6),

(3,  'SPF 50 Sunscreen Gel',
     1200.00, 1,
     'Lightweight, non-greasy broad-spectrum SPF 50+ protection. Water resistant for 80 minutes. Suitable for all skin types.',
     'https://images.unsplash.com/photo-1600428877878-1a0fd85beda8?auto=format&fit=crop&w=400&h=400', 100, 'Lotus Herbals', 4.5),

(4,  'Retinol Night Renewal Cream',
     3200.00, 1,
     '0.3% pure retinol formula that visibly reduces wrinkles and firms skin overnight. Pairs with niacinamide for reduced irritation.',
     'https://images.unsplash.com/photo-1613803745799-ba6c10aace85?auto=format&fit=crop&w=400&h=400', 30, 'The Ordinary', 4.7),

-- Makeup
(5,  'Velvet Matte Lipstick',
     800.00, 2,
     'Long-wearing matte formula in 24 bold shades. Enriched with vitamin E for comfortable all-day wear without feathering.',
     'https://images.unsplash.com/photo-1625093742435-6fa192b6fb10?auto=format&fit=crop&w=400&h=400', 80, "L'Oréal Paris", 4.5),

(6,  'HD Foundation SPF 15',
     2200.00, 2,
     'Buildable medium-to-full coverage foundation. Breathable formula with SPF 15 protection. Available in 40 shades.',
     'https://images.unsplash.com/photo-1631214499500-2e34edcaccfe?auto=format&fit=crop&w=400&h=400', 45, 'MAC Cosmetics', 4.7),

(7,  'Waterproof Volume Mascara',
     950.00, 2,
     'Builds dramatic volume and length without clumping. Waterproof formula lasts all day. Ophthalmologist tested.',
     'https://images.unsplash.com/photo-1613255348289-1407e4f2f980?auto=format&fit=crop&w=400&h=400', 90, 'Maybelline', 4.6),

(8,  'Glow Highlighter Palette',
     1500.00, 2,
     'Four champagne-to-rose-gold shades for blinding highlight. Finely milled pigments for a smooth, buildable glow.',
     'https://images.unsplash.com/photo-1596462502278-27bfdc403348?auto=format&fit=crop&w=400&h=400', 35, 'Charlotte Tilbury', 4.8),

-- Haircare
(9,  'Argan Oil Repair Shampoo',
     1100.00, 3,
     'Moroccan argan oil-infused shampoo that repairs damage and adds brilliant shine. Sulfate-free. Safe for color-treated hair.',
     'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=400&h=400', 60, 'Pantene', 4.4),

(10, 'Deep Repair Hair Mask',
     1400.00, 3,
     '5-minute intensive treatment with keratin and coconut oil. Restores elasticity and eliminates frizz for 72 hours.',
     'https://images.unsplash.com/photo-1655892817271-c66841c2506e?auto=format&fit=crop&w=400&h=400', 55, 'TRESemmé', 4.5),

(11, 'Silk Smooth Conditioner',
     1300.00, 3,
     'Lightweight conditioner with silk proteins and vitamin B5. Detangles, softens, and reduces breakage on fine hair.',
     'https://images.unsplash.com/photo-1574670700790-fa314ab37787?auto=format&fit=crop&w=400&h=400', 70, 'Dove', 4.3),

(12, 'Hair Growth Activating Serum',
     2800.00, 3,
     'Clinically proven biotin and caffeine serum that increases hair density by 47% in 8 weeks. Apply to scalp daily.',
     'https://images.unsplash.com/photo-1585232350744-974fc9804d65?auto=format&fit=crop&w=400&h=400', 25, 'Biotique', 4.6),

-- Fragrance
(13, 'Rose Oud Eau de Parfum',
     4500.00, 4,
     'Luxurious oriental floral. Top notes of Bulgarian rose, heart of oud wood, base of warm amber and white musk. 50ml.',
     'https://images.unsplash.com/photo-1594125311687-3b1b3eafa9f4?auto=format&fit=crop&w=400&h=400', 20, 'Janan', 4.9),

(14, 'Citrus Bloom EDT',
     2800.00, 4,
     'Fresh and vibrant. Top notes of bergamot and lemon zest, heart of jasmine and peony, dry-down of sandalwood. 100ml.',
     'https://images.unsplash.com/photo-1608721279136-cd41b752fa41?auto=format&fit=crop&w=400&h=400', 30, 'Sapphire', 4.7),

(15, 'Musk & Amber Parfum',
     3500.00, 4,
     'Sensual unisex fragrance with velvety musk, warm amber, and a touch of vanilla. Long-lasting 12+ hour sillage. 50ml.',
     'https://images.unsplash.com/photo-1458538977777-0549b2370168?auto=format&fit=crop&w=400&h=400', 25, 'J.', 4.8),

(16, 'Floral Dreams Body Mist',
     900.00, 4,
     'Light, refreshing body mist with hints of peony, pink sugar, and freesia. Perfect for everyday layering. 250ml.',
     'https://images.unsplash.com/photo-1553699357-fdefb876c402?auto=format&fit=crop&w=400&h=400', 65, "Victoria's Secret", 4.4),

-- Nail Care
(17, 'Gel Glitter Nail Polish',
     650.00, 5,
     'Chip-resistant gel-effect formula with built-in top coat. No UV lamp needed. Lasts up to 10 days. 30+ shades.',
     'https://images.unsplash.com/photo-1604654894610-df63bc536371?auto=format&fit=crop&w=400&h=400', 80, 'OPI', 4.5),

(18, 'Cuticle Repair Oil',
     550.00, 5,
     'Nourishing blend of jojoba, almond, and vitamin E oil. Heals dry, cracked cuticles and strengthens nail beds in 7 days.',
     'https://images.unsplash.com/photo-1659517175423-9e94aa553374?auto=format&fit=crop&w=400&h=400', 90, 'Sally Hansen', 4.3),

(19, 'Base & Top Coat Duo',
     750.00, 5,
     'Double-duty nail system. Strengthening base prevents staining; glossy top coat seals colour and prevents chipping for 2 weeks.',
     'https://images.unsplash.com/photo-1556262965-917187357da4?auto=format&fit=crop&w=400&h=400', 70, 'Essie', 4.4),

(20, 'French Tip Nail Kit',
     1200.00, 5,
     'Everything for a salon-perfect French manicure. Includes sheer pink base, white tip polish, guiding stickers, and buffer block.',
     'https://images.unsplash.com/photo-1620804464794-d0410e95fbe5?auto=format&fit=crop&w=400&h=400', 40, 'Revlon', 4.6),

-- Tools & Accessories
(21, '12-Piece Makeup Brush Set',
     1800.00, 6,
     'Professional vegan bristle brushes for face and eyes. Includes foundation, contour, blending, and fan brushes. Comes with roll pouch.',
     'https://images.unsplash.com/photo-1522338242992-e1a54906a8da?auto=format&fit=crop&w=400&h=400', 45, 'Real Techniques', 4.7),

(22, 'Rose Quartz Facial Roller',
     1200.00, 6,
     'Dual-ended rose quartz roller reduces puffiness, boosts circulation, and helps product absorption. Comes with gua sha stone.',
     'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?auto=format&fit=crop&w=400&h=400', 35, 'BeautyPro', 4.5),

(23, 'LED Hollywood Vanity Mirror',
     3500.00, 6,
     '10x magnification on one side, full view on other. 3 lighting modes (daylight, warm, cool). 360° rotation, USB-C powered.',
     'https://images.unsplash.com/photo-1704621354138-e124277356f2?auto=format&fit=crop&w=400&h=400', 20, 'Impressions', 4.8),

(24, 'Professional Eyelash Curler',
     550.00, 6,
     'Ergonomic stainless steel frame with soft silicone pad for painless curling. Creates a natural lift that lasts all day.',
     'https://images.unsplash.com/photo-1661481733394-0d1774c912a7?auto=format&fit=crop&w=400&h=400', 60, 'Shiseido', 4.6);
