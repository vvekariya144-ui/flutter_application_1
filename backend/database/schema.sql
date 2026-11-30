PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY NOT NULL,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  phone TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin')),
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
  address TEXT NOT NULL DEFAULT '',
  reward_points INTEGER NOT NULL DEFAULT 100 CHECK (reward_points >= 0),
  total_earnings REAL NOT NULL DEFAULT 0,
  employee_id TEXT,
  business_email TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS users_role_active_idx ON users (role, is_active);

CREATE TABLE IF NOT EXISTS categories (
  id TEXT PRIMARY KEY NOT NULL,
  name TEXT NOT NULL UNIQUE,
  rate REAL NOT NULL DEFAULT 0,
  unit TEXT NOT NULL DEFAULT 'per piece',
  description TEXT NOT NULL,
  item_count INTEGER NOT NULL DEFAULT 0 CHECK (item_count >= 0),
  icon_name TEXT NOT NULL DEFAULT 'devices_other',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS requests (
  id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES users(id),
  user TEXT NOT NULL,
  user_phone TEXT NOT NULL,
  category TEXT NOT NULL,
  item TEXT NOT NULL,
  address TEXT NOT NULL,
  date_time TEXT NOT NULL,
  quantity_weight TEXT NOT NULL,
  note TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending', 'Accepted', 'Completed', 'Rejected')),
  total_price REAL NOT NULL DEFAULT 0,
  reward_points INTEGER NOT NULL DEFAULT 0 CHECK (reward_points >= 0),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS requests_user_created_idx ON requests (user_id, created_at);
CREATE INDEX IF NOT EXISTS requests_status_idx ON requests (status);

CREATE TABLE IF NOT EXISTS notifications (
  id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES users(id),
  title TEXT NOT NULL,
  time TEXT NOT NULL,
  icon_name TEXT NOT NULL DEFAULT 'check_circle',
  is_read INTEGER NOT NULL DEFAULT 0 CHECK (is_read IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS notifications_user_created_idx ON notifications (user_id, created_at);

CREATE TABLE IF NOT EXISTS recycling_history (
  id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES users(id),
  request_id TEXT NOT NULL,
  title TEXT NOT NULL,
  date TEXT NOT NULL,
  points TEXT NOT NULL,
  icon_name TEXT NOT NULL DEFAULT 'devices_other',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS history_user_created_idx ON recycling_history (user_id, created_at);

CREATE TABLE IF NOT EXISTS addresses (
  id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES users(id),
  label TEXT NOT NULL,
  address_line TEXT NOT NULL,
  is_default INTEGER NOT NULL DEFAULT 0 CHECK (is_default IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS addresses_user_idx ON addresses (user_id);

CREATE TABLE IF NOT EXISTS password_resets (
  email TEXT PRIMARY KEY NOT NULL,
  code_hash TEXT NOT NULL,
  expires_at TEXT NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0)
);

INSERT OR IGNORE INTO categories (id, name, rate, unit, description, item_count, icon_name) VALUES
  ('cat_001', 'Mobile Phones', 50, 'per piece', 'Applicable for smartphones, keypad phones, and handheld mobile devices.', 120, 'phone_android'),
  ('cat_002', 'Laptops', 390, 'per piece', 'Working and non-working laptops.', 95, 'laptop'),
  ('cat_003', 'Desktop', 152, 'per piece', 'Desktop towers and components.', 80, 'desktop_windows'),
  ('cat_004', 'Battery', 80, 'per kg', 'Rechargeable electronic batteries.', 60, 'battery_charging_full'),
  ('cat_005', 'Printer', 150, 'per piece', 'Home and office printers.', 40, 'print'),
  ('cat_006', 'Others', 50, 'per kg', 'Other electronic waste.', 45, 'more_horiz'),
  ('cat_007', 'Fully Automatic Washing Machine', 502, 'per piece', 'Automatic washing machine units.', 30, 'local_laundry_service'),
  ('cat_008', 'AC ( Window / Split )', 3000, 'per piece', 'Air conditioner units (split/window).', 25, 'ac_unit');
