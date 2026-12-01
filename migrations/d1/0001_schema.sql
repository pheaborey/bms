CREATE TABLE IF NOT EXISTS stores (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL COLLATE NOCASE UNIQUE,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  username TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  full_name TEXT NOT NULL,
  email TEXT,
  role TEXT NOT NULL CHECK (role IN ('admin','manager','cashier','staff')),
  active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  UNIQUE (store_id, username),
  UNIQUE (store_id, id)
);
CREATE TABLE IF NOT EXISTS role_permissions (
  store_id TEXT NOT NULL REFERENCES stores(id),
  role TEXT NOT NULL CHECK (role IN ('manager','cashier','staff')),
  perm TEXT NOT NULL,
  can_view INTEGER NOT NULL DEFAULT 0 CHECK (can_view IN (0,1)),
  can_write INTEGER NOT NULL DEFAULT 0 CHECK (can_write IN (0,1)),
  PRIMARY KEY (store_id, role, perm)
);
CREATE TABLE IF NOT EXISTS employees (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  code TEXT NOT NULL,
  full_name TEXT NOT NULL,
  phone TEXT,
  email TEXT,
  department TEXT,
  position TEXT,
  salary REAL NOT NULL DEFAULT 0,
  hire_date TEXT,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','on_leave','inactive')),
  created_at TEXT NOT NULL,
  UNIQUE (store_id, code),
  UNIQUE (store_id, id)
);
CREATE TABLE IF NOT EXISTS customers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  code TEXT NOT NULL,
  name TEXT NOT NULL,
  phone TEXT,
  email TEXT,
  address TEXT,
  company TEXT,
  notes TEXT,
  created_at TEXT NOT NULL,
  UNIQUE (store_id, code),
  UNIQUE (store_id, id)
);
CREATE TABLE IF NOT EXISTS suppliers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  code TEXT NOT NULL,
  name TEXT NOT NULL,
  phone TEXT,
  email TEXT,
  address TEXT,
  company TEXT,
  notes TEXT,
  created_at TEXT NOT NULL,
  UNIQUE (store_id, code),
  UNIQUE (store_id, id)
);
CREATE TABLE IF NOT EXISTS categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  name TEXT NOT NULL,
  description TEXT,
  UNIQUE (store_id, name),
  UNIQUE (store_id, id)
);
CREATE TABLE IF NOT EXISTS products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  sku TEXT NOT NULL,
  name TEXT NOT NULL,
  category_id INTEGER,
  cost REAL NOT NULL DEFAULT 0,
  price REAL NOT NULL DEFAULT 0,
  stock REAL NOT NULL DEFAULT 0,
  unit TEXT NOT NULL DEFAULT 'pcs',
  reorder_level REAL NOT NULL DEFAULT 5,
  description TEXT,
  image_data BLOB,
  image_mime TEXT,
  active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  UNIQUE (store_id, sku),
  UNIQUE (store_id, id),
  FOREIGN KEY (store_id, category_id) REFERENCES categories(store_id, id)
);
CREATE TABLE IF NOT EXISTS stock_moves (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  product_id INTEGER NOT NULL,
  kind TEXT NOT NULL,
  qty REAL NOT NULL,
  balance_after REAL NOT NULL,
  ref TEXT,
  note TEXT,
  user_id INTEGER,
  created_at TEXT NOT NULL,
  FOREIGN KEY (store_id, product_id) REFERENCES products(store_id, id),
  FOREIGN KEY (store_id, user_id) REFERENCES users(store_id, id)
);
CREATE TABLE IF NOT EXISTS purchase_orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  number TEXT NOT NULL,
  supplier_id INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('ordered','received','cancelled')),
  order_date TEXT NOT NULL,
  notes TEXT,
  total REAL NOT NULL DEFAULT 0,
  user_id INTEGER,
  created_at TEXT NOT NULL,
  UNIQUE (store_id, number),
  UNIQUE (store_id, id),
  FOREIGN KEY (store_id, supplier_id) REFERENCES suppliers(store_id, id),
  FOREIGN KEY (store_id, user_id) REFERENCES users(store_id, id)
);
CREATE TABLE IF NOT EXISTS purchase_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  po_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  qty REAL NOT NULL,
  cost REAL NOT NULL,
  line_total REAL NOT NULL,
  FOREIGN KEY (store_id, po_id) REFERENCES purchase_orders(store_id, id) ON DELETE CASCADE,
  FOREIGN KEY (store_id, product_id) REFERENCES products(store_id, id)
);
CREATE TABLE IF NOT EXISTS sales (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  number TEXT NOT NULL,
  customer_id INTEGER,
  status TEXT NOT NULL CHECK (status IN ('paid','void')),
  sale_date TEXT NOT NULL,
  subtotal REAL NOT NULL,
  discount REAL NOT NULL DEFAULT 0,
  tax_rate REAL NOT NULL DEFAULT 0,
  tax REAL NOT NULL DEFAULT 0,
  total REAL NOT NULL,
  paid REAL NOT NULL DEFAULT 0,
  change_due REAL NOT NULL DEFAULT 0,
  payment_method TEXT NOT NULL,
  notes TEXT,
  user_id INTEGER,
  created_at TEXT NOT NULL,
  UNIQUE (store_id, number),
  UNIQUE (store_id, id),
  FOREIGN KEY (store_id, customer_id) REFERENCES customers(store_id, id),
  FOREIGN KEY (store_id, user_id) REFERENCES users(store_id, id)
);
CREATE TABLE IF NOT EXISTS sale_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  sale_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  name TEXT NOT NULL,
  qty REAL NOT NULL,
  price REAL NOT NULL,
  cost REAL NOT NULL,
  line_total REAL NOT NULL,
  FOREIGN KEY (store_id, sale_id) REFERENCES sales(store_id, id) ON DELETE CASCADE,
  FOREIGN KEY (store_id, product_id) REFERENCES products(store_id, id)
);
CREATE TABLE IF NOT EXISTS expenses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  category TEXT NOT NULL,
  amount REAL NOT NULL,
  expense_date TEXT NOT NULL,
  note TEXT,
  user_id INTEGER,
  created_at TEXT NOT NULL,
  FOREIGN KEY (store_id, user_id) REFERENCES users(store_id, id)
);
CREATE TABLE IF NOT EXISTS attendance (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  store_id TEXT NOT NULL REFERENCES stores(id),
  employee_id INTEGER NOT NULL,
  work_date TEXT NOT NULL,
  check_in TEXT,
  check_out TEXT,
  status TEXT NOT NULL CHECK (status IN ('present','late','absent','leave')),
  note TEXT,
  UNIQUE (store_id, employee_id, work_date),
  FOREIGN KEY (store_id, employee_id) REFERENCES employees(store_id, id)
);
CREATE TABLE IF NOT EXISTS settings (
  store_id TEXT NOT NULL REFERENCES stores(id),
  key TEXT NOT NULL,
  value TEXT NOT NULL,
  PRIMARY KEY (store_id, key)
);

CREATE INDEX IF NOT EXISTS idx_sales_store_date ON sales(store_id, sale_date);
CREATE INDEX IF NOT EXISTS idx_moves_store_product ON stock_moves(store_id, product_id);
CREATE INDEX IF NOT EXISTS idx_att_store_date ON attendance(store_id, work_date);
