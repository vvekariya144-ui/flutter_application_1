import { mkdirSync, readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { DatabaseSync } from 'node:sqlite';

const backendDirectory = dirname(dirname(fileURLToPath(import.meta.url)));
export const databasePath = resolve(
  process.env.SQLITE_PATH || resolve(backendDirectory, 'data', 'ewaste.sqlite'),
);

mkdirSync(dirname(databasePath), { recursive: true });

function openDatabase(path) {
  const connection = new DatabaseSync(path);
  connection.exec('PRAGMA foreign_keys = ON; PRAGMA busy_timeout = 5000;');
  connection.function('REGEXP_REPLACE', (value, pattern, replacement) => (
    value === null ? null : String(value).replace(new RegExp(pattern, 'g'), replacement)
  ));
  return connection;
}

const db = openDatabase(databasePath);
const schemaPath = resolve(backendDirectory, 'database', 'schema.sql');
db.exec(readFileSync(schemaPath, 'utf8'));

function sqliteValues(values) {
  return values.map((value) => {
    if (typeof value === 'boolean') return Number(value);
    if (value instanceof Date) return value.toISOString();
    return value;
  });
}

function execute(connection, sql, values = []) {
  try {
    const statement = connection.prepare(sql);
    const params = sqliteValues(values);
    if (/^\s*(SELECT|WITH|PRAGMA)\b/i.test(sql)) {
      return [statement.all(...params), undefined];
    }

    const result = statement.run(...params);
    return [{
      affectedRows: Number(result.changes),
      insertId: Number(result.lastInsertRowid),
    }, undefined];
  } catch (error) {
    if (error.errcode === 1555 || error.errcode === 2067) {
      error.code = 'ER_DUP_ENTRY';
    } else if (error.errcode === 787) {
      error.code = 'ER_NO_REFERENCED_ROW_2';
    }
    throw error;
  }
}

export const sqlite = db;

export const pool = {
  execute(sql, values) {
    return Promise.resolve(execute(db, sql, values));
  },
  async getConnection() {
    const connection = openDatabase(databasePath);
    return {
      execute(sql, values) {
        return Promise.resolve(execute(connection, sql, values));
      },
      async beginTransaction() {
        connection.exec('BEGIN IMMEDIATE');
      },
      async commit() {
        connection.exec('COMMIT');
      },
      async rollback() {
        if (connection.isTransaction) connection.exec('ROLLBACK');
      },
      release() {
        connection.close();
      },
    };
  },
  async end() {
    db.close();
  },
};
