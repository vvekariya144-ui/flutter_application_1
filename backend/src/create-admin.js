import 'dotenv/config';
import bcrypt from 'bcryptjs';
import { randomUUID } from 'node:crypto';
import { pool } from './database.js';

const { ADMIN_NAME: name, ADMIN_EMAIL: email, ADMIN_PHONE: phone, ADMIN_PASSWORD: password } = process.env;
if (!name || !email || !phone || !password) {
  console.error('Set ADMIN_NAME, ADMIN_EMAIL, ADMIN_PHONE, and ADMIN_PASSWORD in backend/.env first.');
  process.exitCode = 1;
} else if (password.length < 8 || !/\d/.test(password) || !/[^A-Za-z0-9]/.test(password)) {
  console.error('The admin password must have 8 characters, one number, and one special character.');
  process.exitCode = 1;
} else {
  try {
    await pool.execute(
      `INSERT INTO users (id, name, email, phone, password_hash, role, is_active)
       VALUES (?, ?, ?, ?, ?, 'admin', TRUE)`,
      [
        randomUUID(),
        name.trim(),
        email.trim().toLowerCase(),
        phone.trim(),
        await bcrypt.hash(password, 12),
      ],
    );
    console.log(`Created admin account for ${email.trim().toLowerCase()}.`);
  } catch (error) {
    console.error(`Could not create admin: ${error.message}`);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
}
