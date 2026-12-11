import dotenv from 'dotenv';
import mysql from 'mysql2/promise';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));

dotenv.config({ path: path.resolve(here, '../.env') });

const required = ['DB_HOST', 'DB_PORT', 'DB_USER', 'DB_NAME'];

for (const key of required) {
  if (!process.env[key]) {
    throw new Error(`Falta la variable ${key} en backend/.env`);
  }
}

export const dbConfig = {
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  charset: 'utf8mb4_unicode_ci',
  // Las fechas llegan como texto para no moverlas de zona horaria.
  dateStrings: true,
  // DECIMAL llega como número, no como string.
  decimalNumbers: true,
};

export const pool = mysql.createPool(dbConfig);

export async function query(sql, params = []) {
  const [rows] = await pool.query(sql, params);
  return rows;
}

export async function withTransaction(work) {
  const connection = await pool.getConnection();

  try {
    await connection.beginTransaction();
    const result = await work(connection);
    await connection.commit();
    return result;
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}

export async function checkConnection() {
  const rows = await query('SELECT DATABASE() AS databaseName, NOW() AS serverTime');
  return rows[0];
}
