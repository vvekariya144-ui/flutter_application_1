import 'dotenv/config';
import { readFileSync } from 'node:fs';
import mysql from 'mysql2/promise';
import { databasePath, sqlite } from './database.js';

const tables = [
  'users',
  'categories',
  'requests',
  'notifications',
  'recycling_history',
  'addresses',
  'password_resets',
];

const required = ['DB_HOST', 'DB_NAME', 'DB_USER', 'DB_PASSWORD'];
for (const name of required) {
  if (!process.env[name]) throw new Error(`Missing MySQL source setting: ${name}`);
}

const source = await mysql.createConnection({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT || 3306),
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  ...(process.env.DB_SERVER_PUBLIC_KEY
    ? { serverPublicKey: readFileSync(process.env.DB_SERVER_PUBLIC_KEY) }
    : {}),
});

try {
  sqlite.exec('BEGIN IMMEDIATE');
  const counts = {};
  for (const table of tables) {
    const [rows] = await source.query(`SELECT * FROM \`${table}\``);
    if (!rows.length) {
      counts[table] = 0;
      continue;
    }

    const columns = Object.keys(rows[0]);
    const quotedColumns = columns.map((column) => `\`${column}\``);
    const updates = quotedColumns
      .map((column) => `${column} = excluded.${column}`)
      .join(', ');
    const statement = sqlite.prepare(
      `INSERT INTO \`${table}\` (${quotedColumns.join(', ')}) ` +
      `VALUES (${columns.map(() => '?').join(', ')}) ` +
      `ON CONFLICT DO UPDATE SET ${updates}`,
    );

    for (const row of rows) {
      const values = columns.map((column) => {
        const value = row[column];
        if (typeof value === 'boolean') return Number(value);
        if (value instanceof Date) return value.toISOString();
        return value;
      });
      statement.run(...values);
    }
    counts[table] = rows.length;
  }
  sqlite.exec('COMMIT');
  console.log(`Imported MySQL rows into ${databasePath}:`);
  for (const table of tables) console.log(`  ${table}: ${counts[table]}`);
} catch (error) {
  if (sqlite.isTransaction) sqlite.exec('ROLLBACK');
  throw error;
} finally {
  await source.end();
}
