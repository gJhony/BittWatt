import { Router } from 'express';
import { query, withTransaction } from '../db.js';
import { asyncHandler, initials } from '../utils.js';
import {
  clearFailures,
  createSession,
  destroySession,
  getBlock,
  getClientIp,
  getSession,
  hashPassword,
  registerFailure,
  requireAuth,
  verifyPassword,
  writeAudit,
} from '../security.js';

const router = Router();
const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const MAX_PASSWORD_LENGTH = 128;

const USER_SELECT = `
  SELECT u.id_usuario, u.nombre_completo, u.email, u.password_hash, u.estado,
         GROUP_CONCAT(r.nombre_rol ORDER BY r.id_rol SEPARATOR ', ') AS roles
  FROM usuarios u
  LEFT JOIN usuario_roles ur ON ur.id_usuario = u.id_usuario
  LEFT JOIN roles r ON r.id_rol = ur.id_rol
  WHERE u.email = ?
  GROUP BY u.id_usuario, u.nombre_completo, u.email, u.password_hash, u.estado
`;

function publicUser(user, roles) {
  return {
    id: Number(user.id_usuario ?? user.id),
    name: user.nombre_completo ?? user.name,
    email: user.email,
    status: user.estado ?? user.status ?? 'activo',
    roles,
    initials: initials(user.nombre_completo ?? user.name),
  };
}

function invalidCredentials(res, remainingAttempts) {
  return res.status(401).json({
    error: 'Correo o contraseña incorrectos.',
    message: `Correo o contraseña incorrectos. Te quedan ${remainingAttempts} intento(s).`,
    remainingAttempts,
  });
}

router.post('/login', asyncHandler(async (req, res) => {
  const body = req.body || {};

  if (typeof body.email !== 'string' || typeof body.password !== 'string') {
    return res.status(400).json({
      error: 'El correo y la contraseña son obligatorios y deben enviarse como texto.',
    });
  }

  const email = body.email.trim().toLowerCase();
  const password = body.password;
  const ip = getClientIp(req);

  if (!email || !password) {
    return res.status(400).json({
      error: 'El correo y la contraseña son obligatorios.',
    });
  }

  if (email.length > 150 || password.length > MAX_PASSWORD_LENGTH) {
    return res.status(400).json({ error: 'Los datos enviados no son válidos.' });
  }

  // El bloqueo se revisa antes de validar la contraseña, por lo que ni siquiera
  // la contraseña correcta permite entrar durante los 15 minutos de bloqueo.
  const block = getBlock(email, ip);

  if (block) {
    await writeAudit({
      email,
      action: 'LOGIN_BLOQUEADO',
      ip,
      detail: `acceso rechazado; bloqueo activo por ${block.retryAfterSeconds} s más`,
    });

    return res.status(429).json({
      error: 'Demasiados intentos fallidos. La cuenta está bloqueada temporalmente.',
      message: `Demasiados intentos fallidos. La cuenta quedó bloqueada durante 15 minutos. Intenta de nuevo en ${Math.ceil(block.retryAfterSeconds / 60)} minuto(s).`,
      blockedUntil: new Date(block.blockedUntil).toISOString(),
      retryAfterSeconds: block.retryAfterSeconds,
    });
  }

  const rows = await query(USER_SELECT, [email]);
  const user = rows[0] || null;
  const validPassword = user ? verifyPassword(password, user.password_hash) : false;

  if (!user || !validPassword || user.estado !== 'activo') {
    const failure = registerFailure(email, ip);
    const detail = !user
      ? `intento ${failure.failures}/5; correo no registrado`
      : !validPassword
        ? `intento ${failure.failures}/5; contraseña incorrecta`
        : `intento ${failure.failures}/5; cuenta ${user.estado}`;

    if (failure.blocked) {
      await writeAudit({
        userId: user ? Number(user.id_usuario) : null,
        email,
        action: 'BLOQUEO_FUERZA_BRUTA',
        ip,
        detail: `5 intentos fallidos en menos de 10 min; bloqueo de 15 min (${detail})`,
      });

      return res.status(429).json({
        error: 'Demasiados intentos fallidos. La cuenta está bloqueada temporalmente.',
        message: 'Demasiados intentos fallidos. La cuenta quedó bloqueada durante 15 minutos, aunque escribas la contraseña correcta.',
        blockedUntil: new Date(failure.blockedUntil).toISOString(),
        retryAfterSeconds: failure.retryAfterSeconds,
      });
    }

    await writeAudit({
      userId: user ? Number(user.id_usuario) : null,
      email,
      action: 'LOGIN_FALLIDO',
      ip,
      detail,
    });

    return invalidCredentials(res, failure.remainingAttempts);
  }

  clearFailures(email, ip);

  const roles = user.roles ? user.roles.split(', ') : [];
  const sessionUser = publicUser(user, roles);
  const { token, expiresAt } = createSession(sessionUser);

  await writeAudit({
    userId: sessionUser.id,
    email: sessionUser.email,
    action: 'LOGIN_OK',
    ip,
    detail: 'inicio de sesión correcto',
  });

  return res.json({
    token,
    expiresAt,
    user: sessionUser,
    message: 'Inicio de sesión correcto.',
  });
}));

router.post('/register', asyncHandler(async (req, res) => {
  const body = req.body || {};
  const name = typeof body.name === 'string' ? body.name.trim() : '';
  const email = typeof body.email === 'string' ? body.email.trim().toLowerCase() : '';
  const password = typeof body.password === 'string' ? body.password : '';
  const ip = getClientIp(req);

  if (!name || name.length < 2 || name.length > 150) {
    return res.status(400).json({
      error: 'El nombre completo es obligatorio y debe tener entre 2 y 150 caracteres.',
    });
  }

  if (!EMAIL_PATTERN.test(email) || email.length > 150) {
    return res.status(400).json({ error: 'El correo electrónico no es válido.' });
  }

  if (password.length < 8) {
    return res.status(400).json({
      error: 'La contraseña debe tener al menos 8 caracteres.',
    });
  }

  if (password.length > MAX_PASSWORD_LENGTH) {
    return res.status(400).json({
      error: `La contraseña no puede superar ${MAX_PASSWORD_LENGTH} caracteres.`,
    });
  }

  const existing = await query('SELECT id_usuario FROM usuarios WHERE email = ? LIMIT 1', [email]);

  if (existing.length) {
    return res.status(409).json({ error: 'Ya existe una cuenta con ese correo electrónico.' });
  }

  const passwordHash = hashPassword(password);
  let created;

  try {
    created = await withTransaction(async (connection) => {
      const [insert] = await connection.query(
        `INSERT INTO usuarios (nombre_completo, email, password_hash, estado)
         VALUES (?, ?, ?, 'activo')`,
        [name, email, passwordHash],
      );

      const id = Number(insert.insertId);
      const [roleRows] = await connection.query(
        'SELECT id_rol FROM roles WHERE nombre_rol = ? LIMIT 1',
        ['Directivo'],
      );

      const roleId = roleRows[0]?.id_rol ?? null;

      if (roleId) {
        await connection.query(
          'INSERT INTO usuario_roles (id_usuario, id_rol) VALUES (?, ?)',
          [id, roleId],
        );
      }

      return {
        id_usuario: id,
        nombre_completo: name,
        email,
        estado: 'activo',
      };
    });
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ error: 'Ya existe una cuenta con ese correo electrónico.' });
    }
    throw error;
  }

  await writeAudit({
    userId: created.id_usuario,
    email,
    action: 'REGISTRO',
    ip,
    detail: 'cuenta creada con contraseña mínima de 8 caracteres',
  });

  const roles = ['Directivo'];
  const sessionUser = publicUser(created, roles);
  const { token, expiresAt } = createSession(sessionUser);

  return res.status(201).json({
    token,
    expiresAt,
    user: sessionUser,
    message: 'Cuenta creada correctamente.',
  });
}));

router.post('/logout', asyncHandler(async (req, res) => {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ')
    ? header.slice(7).trim()
    : String(req.headers['x-session-token'] || '').trim();
  const session = getSession(token);

  if (session) {
    await writeAudit({
      userId: session.id,
      email: session.email,
      action: 'LOGOUT',
      ip: getClientIp(req),
      detail: 'cierre de sesión',
    });
  }

  destroySession(token);

  return res.json({ message: 'Sesión cerrada correctamente.' });
}));

router.get('/sesion', requireAuth, (req, res) => {
  res.json({
    user: {
      id: req.user.id,
      name: req.user.name,
      email: req.user.email,
      status: req.user.status,
      roles: req.user.roles,
      initials: initials(req.user.name),
    },
    expiresAt: new Date(req.user.expiresAt).toISOString(),
  });
});

export default router;
