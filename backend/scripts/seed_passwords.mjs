import { pool, query } from '../src/db.js';
import { hashPassword } from '../src/security.js';

const force = process.argv.includes('--force');
const password = process.env.DEMO_PASSWORD;

if (!password || password.length < 8) {
  console.error('Define DEMO_PASSWORD (mínimo 8 caracteres) en backend/.env antes de ejecutar este script.');
  process.exit(1);
}

const users = await query(`
  SELECT id_usuario, email, password_hash
  FROM usuarios
  ORDER BY id_usuario
`);

let updated = 0;

for (const user of users) {
  const alreadySeeded = String(user.password_hash || '').startsWith('sha256$');

  if (alreadySeeded && !force) {
    console.log(`Sin cambios: ${user.email} ya usa SHA-256 + sal.`);
    continue;
  }

  await query(
    'UPDATE usuarios SET password_hash = ? WHERE id_usuario = ?',
    [hashPassword(password), user.id_usuario],
  );

  updated += 1;
  console.log(`Contraseña actualizada: ${user.email}`);
}

console.log('');
console.log(`${updated} contraseña(s) actualizadas con SHA-256 + sal.`);
console.log(`Correo de prueba: ${process.env.DEMO_EMAIL || '(define DEMO_EMAIL)'}`);
console.log('La contraseña se tomó de DEMO_PASSWORD en backend/.env; no está escrita en el código.');

await pool.end();
