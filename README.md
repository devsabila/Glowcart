# 🌸 GlowCart — Beauty Shopping App

A full-stack beauty shopping application with Flutter (frontend), Node.js (backend), and SQL Server (database).

---

## 📁 Project Structure

```
GlowCart/
├── frontend/          # Flutter App
├── backend/           # Node.js REST API
└── schema/            # SQL Server Schema
    └── glowcart_schema.sql
```

---

## 🗄️ Database Setup (SQL Server)

1. Open **SQL Server Management Studio (SSMS)**
2. Open `schema/glowcart_schema.sql`
3. Run the entire script — it will:
   - Create the `GlowCartDB` database
   - Create all tables: `Users`, `Categories`, `Products`, `Cart`, `Payments`, `OrderItems`
   - Insert seed data (5 categories, 10 products)
   - Create stored procedures and indexes

### Schema Overview

| Table       | Purpose                          |
|-------------|----------------------------------|
| Users       | Authentication & profiles        |
| Categories  | Product categories               |
| Products    | Beauty product catalog (CRUD #1) |
| Cart        | User cart items (CRUD #2)        |
| Payments    | Order/payment records            |
| OrderItems  | Products per order               |

---

## ⚙️ Backend Setup (Node.js)

### Prerequisites
- Node.js v18+
- SQL Server running locally

### Steps

```bash
cd backend
npm install

# Copy and configure environment
cp .env.example .env
# Edit .env with your SQL Server credentials

npm run dev     # development (with nodemon)
npm start       # production
```

### API Endpoints

#### Auth
| Method | Endpoint           | Auth | Description       |
|--------|--------------------|------|-------------------|
| POST   | /api/auth/signup   | ❌   | Register user     |
| POST   | /api/auth/login    | ❌   | Login user        |
| POST   | /api/auth/logout   | ✅   | Logout            |
| GET    | /api/auth/me       | ✅   | Get current user  |

#### Products (CRUD Module 1)
| Method | Endpoint                    | Auth | Description          |
|--------|-----------------------------|------|----------------------|
| GET    | /api/products               | ❌   | List all products    |
| GET    | /api/products/search?q=     | ❌   | Search products      |
| GET    | /api/products/:id           | ❌   | Get single product   |
| POST   | /api/products               | ✅   | Create product       |
| PUT    | /api/products/:id           | ✅   | Update product       |
| DELETE | /api/products/:id           | ✅   | Delete product       |
| GET    | /api/products/categories/all| ❌   | Get all categories   |

#### Cart (CRUD Module 2)
| Method | Endpoint         | Auth | Description        |
|--------|------------------|------|--------------------|
| GET    | /api/cart        | ✅   | Get user cart      |
| POST   | /api/cart        | ✅   | Add item to cart   |
| PUT    | /api/cart/:id    | ✅   | Update quantity    |
| DELETE | /api/cart/:id    | ✅   | Remove item        |
| DELETE | /api/cart        | ✅   | Clear entire cart  |

#### Payments
| Method | Endpoint                  | Auth | Description       |
|--------|---------------------------|------|-------------------|
| POST   | /api/payments/checkout    | ✅   | Place order       |
| GET    | /api/payments/history     | ✅   | Order history     |

---

## 📱 Frontend Setup (Flutter)

### Prerequisites
- Flutter SDK 3.x
- Android Studio / VS Code
- Android Emulator or physical device

### Steps

```bash
cd frontend
flutter pub get
flutter run
```

### Configure API URL

Edit `lib/utils/constants.dart`:

```dart
// Android Emulator:
static const String baseUrl = 'http://10.0.2.2:5000/api';

// iOS Simulator:
static const String baseUrl = 'http://localhost:5000/api';

// Physical Device (replace with your machine's IP):
static const String baseUrl = 'http://192.168.1.x:5000/api';
```

---

## 🗺️ App Navigation Flow

```
App Start
    └── SplashRouter (checks saved token)
            ├── Token valid  → MainShell (Bottom Nav)
            └── No token     → LoginScreen
                                └── SignupScreen

MainShell (Bottom Navigation)
    ├── Tab 1: HomeScreen      → ProductDetailScreen → (Add to Cart)
    ├── Tab 2: SearchScreen    → ProductDetailScreen
    ├── Tab 3: CartScreen      → PaymentScreen → Order Success
    └── Tab 4: ProfileScreen   → Logout → LoginScreen
```

---

## 🔒 Authentication Flow

- **JWT Token** stored in `SharedPreferences`
- Auto-login on app start via `tryAutoLogin()`
- Token sent in `Authorization: Bearer <token>` header
- Logout clears token from storage

---

## 🛒 CRUD Modules

### Module 1: Products
- **Create**: POST `/api/products` — Add new beauty product
- **Read**: GET `/api/products` / `/api/products/:id` — List and view products
- **Update**: PUT `/api/products/:id` — Edit product details
- **Delete**: DELETE `/api/products/:id` — Remove product

### Module 2: Cart
- **Create**: POST `/api/cart` — Add product to cart
- **Read**: GET `/api/cart` — View cart items with totals
- **Update**: PUT `/api/cart/:id` — Change item quantity
- **Delete**: DELETE `/api/cart/:id` — Remove item from cart

---

## 💳 Payment Methods
- **COD** — Cash on Delivery (instant `COMPLETED` status)
- **CARD** — Credit/Debit Card (status `PENDING`)
- **JAZZCASH** — JazzCash wallet (status `PENDING`)
- **EASYPAISA** — EasyPaisa wallet (status `PENDING`)

---

## 🛠️ Tech Stack

| Layer     | Technology              |
|-----------|-------------------------|
| Frontend  | Flutter + Provider      |
| Backend   | Node.js + Express       |
| Database  | SQL Server (mssql)      |
| Auth      | JWT + bcryptjs          |
| HTTP      | http (Flutter)          |
| Storage   | SharedPreferences       |
