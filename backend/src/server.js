import 'dotenv/config';
import bcrypt from 'bcryptjs';
import cors from 'cors';
import express from 'express';
import { rateLimit } from 'express-rate-limit';
import helmet from 'helmet';
import jwt from 'jsonwebtoken';
import nodemailer from 'nodemailer';
import { randomInt, randomUUID } from 'node:crypto';
import { pool } from './database.js';

const app = express();
const port = Number(process.env.PORT || 3000);
const jwtSecret = process.env.JWT_SECRET;
if (!jwtSecret || jwtSecret.length < 32) {
  throw new Error('JWT_SECRET must be set to a random value of at least 32 characters.');
}

app.disable('x-powered-by');
app.use(helmet());
const origins = (process.env.CORS_ORIGINS || '')
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);
app.use(cors({
  origin(origin, callback) {
    if (!origin || process.env.NODE_ENV !== 'production' || origins.includes(origin)) {
      callback(null, true);
    } else {
      callback(new Error('Origin is not allowed by CORS.'));
    }
  },
}));
app.use(express.json({ limit: '32kb' }));
app.use('/api/auth', rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 30,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
}));

const resources = {
  users: {
    table: 'users',
    columns: [
      'id', 'name', 'email', 'phone', 'role', 'is_active', 'address',
      'reward_points', 'total_earnings', 'employee_id', 'business_email',
      'created_at',
    ],
    writable: ['name', 'email', 'phone', 'address', 'is_active'],
  },
  categories: {
    table: 'categories',
    columns: ['id', 'name', 'rate', 'unit', 'description', 'item_count', 'icon_name', 'created_at'],
    writable: ['id', 'name', 'rate', 'unit', 'description', 'item_count', 'icon_name'],
  },
  requests: {
    table: 'requests',
    columns: [
      'id', 'user_id', 'user', 'user_phone', 'category', 'item', 'address',
      'date_time', 'quantity_weight', 'note', 'status', 'total_price',
      'reward_points', 'created_at',
    ],
    writable: [
      'id', 'category', 'item', 'address', 'date_time', 'quantity_weight',
      'note', 'total_price', 'reward_points',
    ],
  },
  notifications: {
    table: 'notifications',
    columns: ['id', 'user_id', 'title', 'time', 'icon_name', 'is_read', 'created_at'],
    writable: ['id', 'title', 'time', 'icon_name', 'is_read'],
  },
  recycling_history: {
    table: 'recycling_history',
    columns: ['id', 'user_id', 'request_id', 'title', 'date', 'points', 'icon_name', 'created_at'],
    writable: ['id', 'request_id', 'title', 'date', 'points', 'icon_name'],
  },
  addresses: {
    table: 'addresses',
    columns: ['id', 'user_id', 'label', 'address_line', 'is_default', 'created_at'],
    writable: ['id', 'label', 'address_line', 'is_default'],
  },
};

function fail(res, status, message) {
  return res.status(status).json({ error: message });
}

function publicUser(user) {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    phone: user.phone,
    role: user.role,
    is_active: Boolean(user.is_active),
    address: user.address,
    reward_points: Number(user.reward_points),
    total_earnings: Number(user.total_earnings),
    employee_id: user.employee_id,
    business_email: user.business_email,
    created_at: user.created_at,
  };
}

function formatRows(resource, rows) {
  if (resource === 'users') return rows.map(publicUser);
  if (resource === 'categories') {
    return rows.map((row) => ({
      ...row,
      rate: Number(row.rate),
      item_count: Number(row.item_count),
    }));
  }
  if (resource === 'requests') {
    return rows.map((row) => ({
      ...row,
      total_price: Number(row.total_price),
      reward_points: Number(row.reward_points),
    }));
  }
  if (resource === 'notifications') {
    return rows.map((row) => ({ ...row, is_read: Boolean(row.is_read) }));
  }
  if (resource === 'addresses') {
    return rows.map((row) => ({ ...row, is_default: Boolean(row.is_default) }));
  }
  return rows;
}

function issueToken(user) {
  return jwt.sign({ sub: user.id }, jwtSecret, { expiresIn: '12h' });
}

function validPassword(password) {
  return typeof password === 'string' &&
    password.length >= 8 &&
    /\d/.test(password) &&
    /[^A-Za-z0-9]/.test(password);
}

function validEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

async function authenticate(req, res, next) {
  const header = req.get('authorization') || '';
  if (!header.startsWith('Bearer ')) return fail(res, 401, 'Please sign in.');
  let claims;
  try {
    claims = jwt.verify(header.slice(7), jwtSecret);
  } catch {
    return fail(res, 401, 'Your session has expired. Please sign in again.');
  }
  try {
    const [rows] = await pool.execute(
      'SELECT id, name, email, phone, role, is_active FROM users WHERE id = ? LIMIT 1',
      [claims.sub],
    );
    if (!rows.length || !rows[0].is_active) return fail(res, 401, 'Account is unavailable.');
    req.user = rows[0];
    next();
  } catch (error) {
    next(error);
  }
}

function requireAdmin(req, res) {
  return req.user.role === 'admin' ? true : (fail(res, 403, 'Administrator access is required.'), false);
}

function parseWhere(where, args, allowedColumns) {
  if (!where) return { sql: '', values: [] };
  if (!Array.isArray(args)) throw new Error('Invalid query filters.');
  const clauses = where.split(/\s+AND\s+/i);
  if (clauses.length !== args.length) throw new Error('Invalid query filters.');
  const parsed = clauses.map((clause) => {
    const match = /^([a-z_]+)\s*=\s*\?$/i.exec(clause.trim());
    if (!match || !allowedColumns.includes(match[1])) throw new Error('Unsupported query filter.');
    return `${match[1]} = ?`;
  });
  return { sql: parsed.join(' AND '), values: args };
}

function safeValues(resource, values, fields) {
  if (!values || typeof values !== 'object' || Array.isArray(values)) {
    throw new Error('A values object is required.');
  }
  const keys = Object.keys(values);
  if (keys.some((key) => !fields.includes(key))) throw new Error('Unsupported data field.');
  if (!keys.length) throw new Error('At least one data field is required.');
  return Object.fromEntries(keys.map((key) => [key, values[key]]));
}

function scopedFilter(resource, req) {
  if (req.user.role === 'admin') return { sql: '', values: [] };
  if (resource === 'users') return { sql: 'id = ?', values: [req.user.id] };
  if (['requests', 'notifications', 'recycling_history', 'addresses'].includes(resource)) {
    return { sql: 'user_id = ?', values: [req.user.id] };
  }
  return { sql: '', values: [] };
}

function combineFilters(filters) {
  const present = filters.filter((filter) => filter.sql);
  return {
    sql: present.map((filter) => `(${filter.sql})`).join(' AND '),
    values: present.flatMap((filter) => filter.values),
  };
}

app.get('/health', (_req, res) => res.json({ status: 'ok' }));

app.post('/api/auth/register', async (req, res, next) => {
  try {
    const { name, email, phone, password } = req.body || {};
    if (![name, email, phone, password].every((value) => typeof value === 'string' && value.trim())) {
      return fail(res, 400, 'Name, email, phone, and password are required.');
    }
    if (!validPassword(password)) {
      return fail(res, 400, 'Password must have at least 8 characters, one number, and one special character.');
    }
    if (!validEmail(email.trim())) return fail(res, 400, 'Enter a valid email address.');
    if (!/^\+?[0-9][0-9\s()-]{6,30}$/.test(phone.trim())) {
      return fail(res, 400, 'Enter a valid phone number.');
    }
    const user = {
      id: randomUUID(),
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      passwordHash: await bcrypt.hash(password, 12),
    };
    await pool.execute(
      `INSERT INTO users (id, name, email, phone, password_hash)
       VALUES (?, ?, ?, ?, ?)`,
      [user.id, user.name, user.email, user.phone, user.passwordHash],
    );
    const [rows] = await pool.execute('SELECT * FROM users WHERE id = ?', [user.id]);
    return res.status(201).json({ token: issueToken(rows[0]), user: publicUser(rows[0]) });
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') return fail(res, 409, 'Account with this email or phone already exists.');
    return next(error);
  }
});

app.post('/api/auth/login', async (req, res, next) => {
  try {
    const { identifier, password } = req.body || {};
    if (typeof identifier !== 'string' || typeof password !== 'string' || !identifier.trim() || !password) {
      return fail(res, 400, 'Email or phone and password are required.');
    }
    const value = identifier.trim().toLowerCase();
    const phoneDigits = identifier.replace(/\D/g, '');
    const phoneVariants = new Set([phoneDigits]);
    if (phoneDigits.length === 10) phoneVariants.add(`91${phoneDigits}`);
    if (phoneDigits.length === 12 && phoneDigits.startsWith('91')) {
      phoneVariants.add(phoneDigits.slice(2));
    }
    const phoneArgs = [...phoneVariants];
    const placeholders = phoneArgs.map(() => '?').join(', ');
    const [rows] = await pool.execute(
      `SELECT * FROM users
       WHERE LOWER(email) = ? OR REGEXP_REPLACE(phone, '[^0-9]', '') IN (${placeholders})
       LIMIT 1`,
      [value, ...phoneArgs],
    );
    const user = rows[0];
    if (!user || !(await bcrypt.compare(password, user.password_hash))) {
      return fail(res, 401, 'Invalid email/phone or password.');
    }
    if (!user.is_active) return fail(res, 403, 'Your account is deactivated by Admin.');
    return res.json({ token: issueToken(user), user: publicUser(user) });
  } catch (error) {
    return next(error);
  }
});

app.post('/api/auth/change-password', authenticate, async (req, res, next) => {
  try {
    const { currentPassword, newPassword } = req.body || {};
    if (typeof currentPassword !== 'string' || !validPassword(newPassword)) {
      return fail(res, 400, 'New password must have at least 8 characters, one number, and one special character.');
    }
    const [rows] = await pool.execute('SELECT password_hash FROM users WHERE id = ?', [req.user.id]);
    if (!(await bcrypt.compare(currentPassword, rows[0].password_hash))) {
      return fail(res, 401, 'Current password is incorrect.');
    }
    await pool.execute('UPDATE users SET password_hash = ? WHERE id = ?', [
      await bcrypt.hash(newPassword, 12),
      req.user.id,
    ]);
    return res.json({ message: 'Password updated.' });
  } catch (error) {
    return next(error);
  }
});

app.post('/api/auth/forgot-password', async (req, res, next) => {
  try {
    const email = String(req.body?.email || '').trim().toLowerCase();
    if (!email) return fail(res, 400, 'Email is required.');
    if (!validEmail(email)) return fail(res, 400, 'Enter a valid email address.');
    const smtpReady = ['SMTP_HOST', 'SMTP_USER', 'SMTP_PASSWORD', 'SMTP_FROM']
      .every((name) => Boolean(process.env[name]));
    if (!smtpReady) return fail(res, 503, 'Password reset email is not configured on the server.');
    const [users] = await pool.execute('SELECT id FROM users WHERE email = ? LIMIT 1', [email]);
    if (users.length) {
      const code = String(randomInt(100000, 1000000));
      await pool.execute(
        `INSERT INTO password_resets (email, code_hash, expires_at, attempts)
         VALUES (?, ?, datetime('now', '+10 minutes'), 0)
         ON CONFLICT(email) DO UPDATE SET code_hash = excluded.code_hash,
           expires_at = excluded.expires_at, attempts = 0`,
        [email, await bcrypt.hash(code, 10)],
      );
      const transporter = nodemailer.createTransport({
        host: process.env.SMTP_HOST,
        port: Number(process.env.SMTP_PORT || 587),
        secure: Number(process.env.SMTP_PORT || 587) === 465,
        auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASSWORD },
      });
      await transporter.sendMail({
        from: process.env.SMTP_FROM,
        to: email,
        subject: 'E-Waste Collection password reset code',
        text: `Your password reset code is ${code}. It expires in 10 minutes.`,
      });
    }
    return res.json({ message: 'If that account exists, a reset code has been sent.' });
  } catch (error) {
    return next(error);
  }
});

app.post('/api/auth/reset-password', async (req, res, next) => {
  let connection;
  try {
    connection = await pool.getConnection();
    const email = String(req.body?.email || '').trim().toLowerCase();
    const code = String(req.body?.code || '').trim();
    const password = req.body?.password;
    if (!email || !/^\d{6}$/.test(code) || !validPassword(password)) {
      return fail(res, 400, 'Enter the six-digit code and a password with at least 8 characters, one number, and one special character.');
    }
    await connection.beginTransaction();
    const [resets] = await connection.execute(
      'SELECT code_hash, expires_at, attempts FROM password_resets WHERE email = ?',
      [email],
    );
    const reset = resets[0];
    if (!reset || reset.attempts >= 5 || new Date(reset.expires_at) <= new Date()) {
      await connection.rollback();
      return fail(res, 400, 'Reset code is invalid or expired.');
    }
    if (!(await bcrypt.compare(code, reset.code_hash))) {
      await connection.execute('UPDATE password_resets SET attempts = attempts + 1 WHERE email = ?', [email]);
      await connection.commit();
      return fail(res, 400, 'Reset code is invalid or expired.');
    }
    const [users] = await connection.execute('SELECT id FROM users WHERE email = ?', [email]);
    if (!users.length) {
      await connection.rollback();
      return fail(res, 400, 'Reset code is invalid or expired.');
    }
    await connection.execute('UPDATE users SET password_hash = ? WHERE id = ?', [
      await bcrypt.hash(password, 12),
      users[0].id,
    ]);
    await connection.execute('DELETE FROM password_resets WHERE email = ?', [email]);
    await connection.commit();
    return res.json({ message: 'Password reset.' });
  } catch (error) {
    if (connection) await connection.rollback();
    return next(error);
  } finally {
    connection?.release();
  }
});

app.get('/api/bootstrap', authenticate, async (req, res, next) => {
  try {
    const [categories] = await pool.execute('SELECT * FROM categories ORDER BY name');
    const scope = req.user.role === 'admin' ? '' : ' WHERE user_id = ?';
    const args = req.user.role === 'admin' ? [] : [req.user.id];
    const [requests] = await pool.execute(`SELECT * FROM requests${scope} ORDER BY created_at DESC`, args);
    const [notifications] = await pool.execute(`SELECT * FROM notifications${scope} ORDER BY created_at DESC`, args);
    const [history] = await pool.execute(`SELECT * FROM recycling_history${scope} ORDER BY created_at DESC`, args);
    const [addresses] = await pool.execute(`SELECT * FROM addresses${scope} ORDER BY created_at DESC`, args);
    const [users] = req.user.role === 'admin'
      ? await pool.execute('SELECT * FROM users ORDER BY created_at DESC')
      : await pool.execute('SELECT * FROM users WHERE id = ?', [req.user.id]);
    const adminProfile = req.user.role === 'admin'
      ? publicUser((await pool.execute('SELECT * FROM users WHERE id = ?', [req.user.id]))[0][0])
      : null;
    return res.json({
      users: formatRows('users', users),
      categories: formatRows('categories', categories),
      requests: formatRows('requests', requests),
      notifications: formatRows('notifications', notifications),
      recycling_history: history,
      addresses: formatRows('addresses', addresses),
      admin_profile: adminProfile ? [{
        id: 'admin_meta',
        name: adminProfile.name,
        email: adminProfile.email,
        phone: adminProfile.phone,
        employee_id: adminProfile.employee_id || '',
        business_email: adminProfile.business_email || '',
      }] : [],
    });
  } catch (error) {
    return next(error);
  }
});

app.get('/api/data/:resource', authenticate, async (req, res, next) => {
  try {
    const { resource } = req.params;
    if (resource === 'admin_profile') {
      if (!requireAdmin(req, res)) return;
      const [rows] = await pool.execute(
        `SELECT 'admin_meta' AS id, name, email, phone,
          COALESCE(employee_id, '') AS employee_id,
          COALESCE(business_email, '') AS business_email
         FROM users WHERE id = ? AND role = 'admin'`,
        [req.user.id],
      );
      return res.json(rows);
    }
    const config = resources[resource];
    if (!config) return fail(res, 404, 'Unknown data collection.');
    if (resource === 'categories' && req.query.write === 'true') {
      if (!requireAdmin(req, res)) return;
    }
    if (resource === 'users' && req.user.role !== 'admin') {
      const requestedId = req.query.where === 'id = ?'
        ? JSON.parse(String(req.query.args || '[]'))[0]
        : req.user.id;
      if (requestedId !== req.user.id) return fail(res, 403, 'You cannot access another account.');
    }
    const requested = parseWhere(
      req.query.where ? String(req.query.where) : '',
      req.query.args ? JSON.parse(String(req.query.args)) : [],
      config.columns,
    );
    const scoped = scopedFilter(resource, req);
    const combined = combineFilters([requested, scoped]);
    const orderBy = req.query.orderBy ? String(req.query.orderBy) : '';
    let orderClause = '';
    if (orderBy) {
      const match = /^([a-z_]+)(?:\s+(ASC|DESC))?$/i.exec(orderBy);
      if (!match || !config.columns.includes(match[1])) return fail(res, 400, 'Invalid sort order.');
      orderClause = ` ORDER BY ${match[1]} ${match[2] || 'ASC'}`;
    }
    const limit = req.query.limit ? Number(req.query.limit) : 0;
    if (limit && (!Number.isInteger(limit) || limit < 1 || limit > 500)) {
      return fail(res, 400, 'Invalid result limit.');
    }
    const [rows] = await pool.execute(
      `SELECT ${config.columns.join(', ')} FROM ${config.table}` +
        (combined.sql ? ` WHERE ${combined.sql}` : '') +
        orderClause + (limit ? ' LIMIT ?' : ''),
      limit ? [...combined.values, limit] : combined.values,
    );
    return res.json(formatRows(resource, rows));
  } catch (error) {
    if (error instanceof SyntaxError) return fail(res, 400, 'Invalid query parameters.');
    if (error.message.startsWith('Unsupported') || error.message.startsWith('Invalid')) {
      return fail(res, 400, error.message);
    }
    return next(error);
  }
});

app.post('/api/data/:resource', authenticate, async (req, res, next) => {
  try {
    const { resource } = req.params;
    if (resource === 'users' || resource === 'admin_profile') {
      return fail(res, 403, 'Use the account management endpoint.');
    }
    const config = resources[resource];
    if (!config) return fail(res, 404, 'Unknown data collection.');
    if (resource === 'categories' && !requireAdmin(req, res)) return;
    if (['requests', 'addresses', 'notifications'].includes(resource) && req.user.role !== 'admin') {
      const inputFields = resource === 'requests'
        ? [...config.writable, 'user_id', 'user', 'user_phone', 'status', 'created_at']
        : [...config.writable, 'user_id', 'created_at'];
      const values = safeValues(resource, req.body, inputFields);
      const id = values.id || randomUUID();
      delete values.id;
      const owner = req.user.id;
      if (resource === 'requests') {
        const [users] = await pool.execute('SELECT name, phone FROM users WHERE id = ?', [owner]);
        const [categories] = await pool.execute(
          'SELECT rate FROM categories WHERE LOWER(name) = LOWER(?) LIMIT 1',
          [values.category],
        );
        if (!categories.length) return fail(res, 400, 'Choose a valid waste category.');
        values.id = id;
        values.user_id = owner;
        values.user = users[0].name;
        values.user_phone = users[0].phone;
        values.status = 'Pending';
        values.total_price = Number(categories[0].rate);
        values.reward_points = 50;
      } else {
        values.id = id;
        values.user_id = owner;
      }
      const allowedColumns = [...config.writable, ...(resource === 'requests' ? ['user_id', 'user', 'user_phone', 'status'] : ['user_id'])];
      const accepted = Object.fromEntries(Object.entries(values).filter(([key]) => allowedColumns.includes(key)));
      const columns = Object.keys(accepted);
      await pool.execute(
        `INSERT INTO ${config.table} (${columns.join(', ')}) VALUES (${columns.map(() => '?').join(', ')})`,
        columns.map((column) => accepted[column]),
      );
      return res.status(201).json({ id });
    }
    if (resource === 'recycling_history' && !requireAdmin(req, res)) return;
    const values = safeValues(resource, req.body, config.writable);
    const columns = Object.keys(values);
    await pool.execute(
      `INSERT INTO ${config.table} (${columns.join(', ')}) VALUES (${columns.map(() => '?').join(', ')})`,
      columns.map((column) => values[column]),
    );
    return res.status(201).json({ id: values.id || null });
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') return fail(res, 409, 'That record already exists.');
    if (error.code === 'ER_NO_REFERENCED_ROW_2') return fail(res, 400, 'The related account does not exist.');
    if (error.message.startsWith('Unsupported') || error.message.startsWith('Invalid')) {
      return fail(res, 400, error.message);
    }
    return next(error);
  }
});

app.put('/api/data/:resource', authenticate, async (req, res, next) => {
  try {
    const { resource } = req.params;
    if (resource === 'admin_profile') {
      if (!requireAdmin(req, res)) return;
      const values = safeValues(resource, req.body?.values, ['name', 'employee_id']);
      const columns = Object.keys(values);
      const result = await pool.execute(
        `UPDATE users SET ${columns.map((column) => `${column} = ?`).join(', ')} WHERE id = ? AND role = 'admin'`,
        [...columns.map((column) => values[column]), req.user.id],
      );
      return res.json({ updated: result[0].affectedRows });
    }
    const config = resources[resource];
    if (!config) return fail(res, 404, 'Unknown data collection.');
    if (['categories', 'requests', 'recycling_history'].includes(resource) && !requireAdmin(req, res)) return;
    if (resource === 'users') {
      const requested = parseWhere(req.body?.where, req.body?.whereArgs, config.columns);
      if (!requested.sql) return fail(res, 400, 'A record filter is required.');
      if (req.user.role !== 'admin') {
        if (requested.sql !== 'id = ?' || requested.values[0] !== req.user.id) {
          return fail(res, 403, 'You cannot update another account.');
        }
      }
      const fields = req.user.role === 'admin'
        ? ['is_active']
        : ['name', 'email', 'phone', 'address'];
      const values = safeValues(resource, req.body?.values, fields);
      const columns = Object.keys(values);
      const result = await pool.execute(
        `UPDATE users SET ${columns.map((column) => `${column} = ?`).join(', ')} WHERE ${requested.sql}`,
        [...columns.map((column) => values[column]), ...requested.values],
      );
      return res.json({ updated: result[0].affectedRows });
    }
    if (resource === 'notifications' && req.user.role !== 'admin') {
      const values = safeValues(resource, req.body?.values, ['is_read']);
      const requested = parseWhere(req.body?.where, req.body?.whereArgs, config.columns);
      if (!requested.sql) return fail(res, 400, 'A record filter is required.');
      const combined = combineFilters([
        requested,
        { sql: 'user_id = ?', values: [req.user.id] },
      ]);
      const columns = Object.keys(values);
      const result = await pool.execute(
        `UPDATE ${config.table} SET ${columns.map((column) => `${column} = ?`).join(', ')} WHERE ${combined.sql}`,
        [...columns.map((column) => values[column]), ...combined.values],
      );
      return res.json({ updated: result[0].affectedRows });
    }
    if (resource === 'addresses' && req.user.role !== 'admin') {
      const values = safeValues(resource, req.body?.values, ['label', 'address_line', 'is_default']);
      const requested = parseWhere(req.body?.where, req.body?.whereArgs, config.columns);
      if (!requested.sql) return fail(res, 400, 'A record filter is required.');
      const combined = combineFilters([
        requested,
        { sql: 'user_id = ?', values: [req.user.id] },
      ]);
      const columns = Object.keys(values);
      const result = await pool.execute(
        `UPDATE addresses SET ${columns.map((column) => `${column} = ?`).join(', ')} WHERE ${combined.sql}`,
        [...columns.map((column) => values[column]), ...combined.values],
      );
      return res.json({ updated: result[0].affectedRows });
    }
    const values = safeValues(resource, req.body?.values, config.writable);
    const requested = parseWhere(req.body?.where, req.body?.whereArgs, config.columns);
    if (!requested.sql) return fail(res, 400, 'A record filter is required.');
    const columns = Object.keys(values);
    const result = await pool.execute(
      `UPDATE ${config.table} SET ${columns.map((column) => `${column} = ?`).join(', ')} WHERE ${requested.sql}`,
      [...columns.map((column) => values[column]), ...requested.values],
    );
    return res.json({ updated: result[0].affectedRows });
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') return fail(res, 409, 'That email or phone is already registered.');
    if (error.message.startsWith('Unsupported') || error.message.startsWith('Invalid')) {
      return fail(res, 400, error.message);
    }
    return next(error);
  }
});

app.post('/api/admin/users', authenticate, async (req, res, next) => {
  try {
    if (!requireAdmin(req, res)) return;
    const { name, email, phone, password, is_active: isActive = true } = req.body || {};
    if (![name, email, phone, password].every((value) => typeof value === 'string' && value.trim())) {
      return fail(res, 400, 'Name, email, phone, and password are required.');
    }
    if (!validPassword(password)) {
      return fail(res, 400, 'Password must have at least 8 characters, one number, and one special character.');
    }
    if (!validEmail(email.trim())) return fail(res, 400, 'Enter a valid email address.');
    if (!/^\+?[0-9][0-9\s()-]{6,30}$/.test(phone.trim())) {
      return fail(res, 400, 'Enter a valid phone number.');
    }
    const id = randomUUID();
    await pool.execute(
      `INSERT INTO users (id, name, email, phone, password_hash, is_active)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [id, name.trim(), email.trim().toLowerCase(), phone.trim(), await bcrypt.hash(password, 12), Boolean(isActive)],
    );
    const [rows] = await pool.execute('SELECT * FROM users WHERE id = ?', [id]);
    return res.status(201).json(publicUser(rows[0]));
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') return fail(res, 409, 'Account with this email or phone already exists.');
    return next(error);
  }
});

app.post('/api/admin/requests/:id/status', authenticate, async (req, res, next) => {
  if (!requireAdmin(req, res)) return;
  const status = req.body?.status;
  if (!['Pending', 'Accepted', 'Completed', 'Rejected'].includes(status)) {
    return fail(res, 400, 'Invalid request status.');
  }
  let connection;
  try {
    connection = await pool.getConnection();
    await connection.beginTransaction();
    const [requests] = await connection.execute('SELECT * FROM requests WHERE id = ?', [req.params.id]);
    const request = requests[0];
    if (!request) {
      await connection.rollback();
      return fail(res, 404, 'Pickup request was not found.');
    }
    if (request.status === status) {
      await connection.commit();
      return res.json({ message: 'Request already has this status.' });
    }
    if (request.status === 'Completed') {
      await connection.rollback();
      return fail(res, 409, 'A completed request cannot be changed.');
    }
    await connection.execute('UPDATE requests SET status = ? WHERE id = ?', [status, req.params.id]);
    const now = new Date();
    const time = now.toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' });
    let title;
    let iconName = 'check_circle';
    if (status === 'Accepted') title = `Your request ${request.id} has been accepted.`;
    else if (status === 'Completed') {
      await connection.execute(
        `UPDATE users SET reward_points = reward_points + ?, total_earnings = total_earnings + ?
         WHERE id = ?`,
        [request.reward_points, request.total_price, request.user_id],
      );
      await connection.execute(
        `INSERT INTO recycling_history (id, user_id, request_id, title, date, points, icon_name)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [
          randomUUID(), request.user_id, request.id, request.item,
          `${request.date_time.split(',')[0]}, Completed`,
          `+${request.reward_points} Points`,
          request.category.toLowerCase().includes('phone') || request.category.toLowerCase().includes('mobile')
            ? 'phone_android'
            : request.category.toLowerCase().includes('laptop') ? 'laptop' : 'print',
        ],
      );
      title = `Pickup completed for request ${request.id}. You earned ${request.reward_points} points.`;
      iconName = 'stars';
    } else if (status === 'Rejected') {
      title = `Your request ${request.id} could not be accepted.`;
      iconName = 'cancel';
    } else {
      title = `Your request ${request.id} is now pending.`;
    }
    await connection.execute(
      `INSERT INTO notifications (id, user_id, title, time, icon_name)
       VALUES (?, ?, ?, ?, ?)`,
      [randomUUID(), request.user_id, title, 'Just now', iconName],
    );
    await connection.commit();
    return res.json({ message: 'Request updated.' });
  } catch (error) {
    if (connection) await connection.rollback();
    return next(error);
  } finally {
    connection?.release();
  }
});

app.use((error, _req, res, _next) => {
  console.error(error);
  if (res.headersSent) return;
  if (error.code === 'ER_DUP_ENTRY') return fail(res, 409, 'That value is already in use.');
  return fail(res, 500, 'The server could not complete the request.');
});

app.listen(port, '0.0.0.0', () => {
  console.log(`E-Waste API listening on port ${port}`);
});
