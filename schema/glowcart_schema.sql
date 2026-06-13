-- ============================================================
-- GlowCart Beauty Shopping App - MySQL Schema
-- Run this inside your 'glowcart' database
-- ============================================================

USE glowcart;

-- ============================================================
-- USERS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS Users (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(100)  NOT NULL,
    email      VARCHAR(150)  NOT NULL UNIQUE,
    password   VARCHAR(255)  NOT NULL,
    avatar_url VARCHAR(500)  NULL,
    created_at DATETIME      DEFAULT NOW(),
    updated_at DATETIME      DEFAULT NOW() ON UPDATE NOW()
);

-- ============================================================
-- CATEGORIES TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS Categories (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(100)  NOT NULL UNIQUE,
    icon_url   VARCHAR(500)  NULL,
    created_at DATETIME      DEFAULT NOW()
);

-- ============================================================
-- PRODUCTS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS Products (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(200)  NOT NULL,
    price       DECIMAL(10,2) NOT NULL,
    category_id INT           NOT NULL,
    description TEXT          NULL,
    image_url   VARCHAR(500)  NULL,
    stock       INT           DEFAULT 0,
    rating      DECIMAL(3,2)  DEFAULT 0.0,
    brand       VARCHAR(100)  NULL,
    created_at  DATETIME      DEFAULT NOW(),
    updated_at  DATETIME      DEFAULT NOW() ON UPDATE NOW(),
    FOREIGN KEY (category_id) REFERENCES Categories(id)
);

-- ============================================================
-- CART TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS Cart (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT  NOT NULL,
    product_id INT  NOT NULL,
    quantity   INT  NOT NULL DEFAULT 1,
    added_at   DATETIME DEFAULT NOW(),
    UNIQUE KEY uq_cart_user_product (user_id, product_id),
    FOREIGN KEY (user_id)    REFERENCES Users(id)    ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(id) ON DELETE CASCADE
);

-- ============================================================
-- PAYMENTS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS Payments (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT           NOT NULL,
    amount          DECIMAL(10,2) NOT NULL,
    payment_method  VARCHAR(50)   NOT NULL,
    payment_status  VARCHAR(20)   NOT NULL DEFAULT 'PENDING',
    transaction_ref VARCHAR(200)  NULL,
    created_at      DATETIME      DEFAULT NOW(),
    FOREIGN KEY (user_id) REFERENCES Users(id)
);

-- ============================================================
-- ORDER_ITEMS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS OrderItems (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    payment_id INT           NOT NULL,
    product_id INT           NOT NULL,
    quantity   INT           NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (payment_id) REFERENCES Payments(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(id)
);

-- ============================================================
-- WISHLIST TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS Wishlist (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT  NOT NULL,
    product_id INT  NOT NULL,
    added_at   DATETIME DEFAULT NOW(),
    UNIQUE KEY uq_wishlist_user_product (user_id, product_id),
    FOREIGN KEY (user_id)    REFERENCES Users(id)    ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(id) ON DELETE CASCADE
);

-- ============================================================
-- INDEXES
-- ============================================================
CREATE INDEX IX_Products_Category ON Products(category_id);
CREATE INDEX IX_Cart_UserId       ON Cart(user_id);
CREATE INDEX IX_Payments_UserId   ON Payments(user_id);
CREATE INDEX IX_Wishlist_UserId   ON Wishlist(user_id);

-- ============================================================
-- SEED: Categories
-- ============================================================
INSERT IGNORE INTO Categories (name, icon_url) VALUES
('Skincare',  'https://img.icons8.com/fluency/48/face-cream.png'),
('Makeup',    'https://img.icons8.com/fluency/48/lipstick.png'),
('Haircare',  'https://img.icons8.com/fluency/48/hair-dryer.png'),
('Fragrance', 'https://img.icons8.com/fluency/48/perfume.png'),
('Nails',     'https://img.icons8.com/fluency/48/nail-polish.png');

-- ============================================================
-- SEED: Products
-- ============================================================
INSERT IGNORE INTO Products (name, price, category_id, description, image_url, stock, rating, brand) VALUES
('Hydrating Rose Face Serum',     1200.00, 1, 'Deep hydrating serum with rose extract for glowing skin.',  'https://via.placeholder.com/300x300?text=Rose+Serum',  50, 4.7, 'GlowLab'),
('Vitamin C Brightening Cream',    950.00, 1, 'Brightens dark spots and evens skin tone with Vitamin C.', 'https://via.placeholder.com/300x300?text=Vit+C+Cream', 30, 4.5, 'LuminaBeauty'),
('SPF 50 Sunscreen Lotion',        750.00, 1, 'Lightweight daily sunscreen with SPF 50 broad spectrum.',  'https://via.placeholder.com/300x300?text=Sunscreen',   80, 4.8, 'SunShield'),
('Matte Velvet Lipstick - Rose',   599.00, 2, 'Long-lasting matte lipstick with velvet finish.',          'https://via.placeholder.com/300x300?text=Lipstick',    100, 4.6, 'ColorPop'),
('HD Foundation - Shade 03',       899.00, 2, 'Full coverage HD foundation for flawless finish.',         'https://via.placeholder.com/300x300?text=Foundation',  60, 4.4, 'Fenty'),
('Smoky Eye Palette',             1100.00, 2, '12 blendable shades for day and night eye looks.',         'https://via.placeholder.com/300x300?text=Eye+Palette', 40, 4.9, 'NYX'),
('Argan Oil Hair Mask',            850.00, 3, 'Deeply nourishing hair mask with argan oil.',              'https://via.placeholder.com/300x300?text=Hair+Mask',   35, 4.5, 'MoroccanOil'),
('Keratin Repair Shampoo',         650.00, 3, 'Repairs damaged hair with keratin protein complex.',       'https://via.placeholder.com/300x300?text=Shampoo',     70, 4.3, 'TRESemme'),
('Pink Bloom Eau de Parfum',      2200.00, 4, 'Floral and musky fragrance with long-lasting bloom.',     'https://via.placeholder.com/300x300?text=Perfume',     25, 4.8, 'Lancome'),
('Nude Gel Nail Polish Set',       499.00, 5, 'Set of 6 nude gel nail polishes with glossy finish.',     'https://via.placeholder.com/300x300?text=Nail+Polish', 90, 4.2, 'OPI');
