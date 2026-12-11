import crypto from 'node:crypto';
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { query } from './db.js';

const here = path.dirname(fileURLToPath(import.meta.url));
const logDir = path.resolve(here, '../logs');
const logFile = path.join(logDir, 'auditoria.log');

// Reglas del documento: 5 fallos en menos de 10 minutos => 15 minutos de bloqueo.
const WINDOW_MS = 10 * 60 * 1000;
const MAX_FAILURES = 5;
const BLOCK_MS = 15 * 60 * 1000;
const SESSION_TTL_MS = (Number(process.env.SESSION_TTL_MINUTES) || 480) * 60 * 1000;

const attempts = new Map();
const sessions = new Map();

let logQueue = Promise.resolve();

function normalizeEmail(email) {
  return String(email || '').trim().toLowerCase();
}

function attemptKey(email, ip) {
  return `${normalizeEmail(email)}|${ip || 'desconocida'}`;
}

function pruneAttempt(state, now) {
  state.failures = (state.failures || []).filter((time) => now - time < WINDOW_MS);

  if (state.blockedUntil && state.blockedUntil <= now) {
    state.blockedUntil = 0;
    state.failures = [];
  }

  return state;
}

/**
 * Calcula SHA-256 con una sal aleatoria distinta por usuario.
 * Formato guardado en password_hash: sha256$<sal>$<hash>
 */
export function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const digest = crypto
    .createHash('sha256')
    .update(`${salt}:${String(password)}`, 'utf8')
    .digest('hex');

  return `sha256$${salt}$${digest}`;
}

export function verifyPassword(password, storedHash) {
  if (typeof storedHash !== 'string') return false;

  const parts = storedHash.split('$');
  if (parts.length !== 3 || parts[0] !== 'sha256') return false;

  const [, salt, expected] = parts;
  const actual = crypto
    .createHash('sha256')
    .update(`${salt}:${String(password)}`, 'utf8')
    .digest('hex');

  const actualBuffer = Buffer.from(actual, 'hex');
  const expectedBuffer = Buffer.from(expected, 'hex');

  return actualBuffer.length === expectedBuffer.length
    && crypto.timingSafeEqual(actualBuffer, expectedBuffer);
}

export function getBlock(email, ip) {
  const key = attemptKey(email, ip);
  const state = attempts.get(key);
  if (!state) return null;

  const now = Date.now();
  pruneAttempt(state, now);

  if (state.blockedUntil > now) {
    return {
      blockedUntil: state.blockedUntil,
      retryAfterSeconds: Math.ceil((state.blockedUntil - now) / 1000),
    };
  }

  if (!state.failures.length && !state.blockedUntil) {
    attempts.delete(key);
  }

  return null;
}

export function registerFailure(email, ip) {
  const key = attemptKey(email, ip);
  const now = Date.now();
  const state = pruneAttempt(attempts.get(key) || { failures: [], blockedUntil: 0 }, now);

  state.failures.push(now);

  if (state.failures.length >= MAX_FAILURES && !state.blockedUntil) {
    state.blockedUntil = now + BLOCK_MS;
  }

  attempts.set(key, state);

  return {
    failures: state.failures.length,
    remainingAttempts: Math.max(0, MAX_FAILURES - state.failures.length),
    blocked: Boolean(state.blockedUntil),
    blockedUntil: state.blockedUntil || null,
    retryAfterSeconds: state.blockedUntil ? Math.ceil((state.blockedUntil - now) / 1000) : 0,
  };
}

export function clearFailures(email, ip) {
  attempts.delete(attemptKey(email, ip));
}

export function blockedAccountCount() {
  const now = Date.now();
  let total = 0;

  for (const [key, state] of attempts.entries()) {
    pruneAttempt(state, now);
    if (state.blockedUntil > now) {
      total += 1;
    } else if (!state.failures.length && !state.blockedUntil) {
      attempts.delete(key);
    }
  }

  return total;
}

export function createSession(user) {
  const token = crypto.randomBytes(32).toString('hex');
  const now = Date.now();
  const expiresAt = now + SESSION_TTL_MS;

  sessions.set(token, { ...user, createdAt: now, expiresAt });

  return { token, expiresAt: new Date(expiresAt).toISOString() };
}

export function getSession(token) {
  if (!token) return null;

  const session = sessions.get(token);
  if (!session) return null;

  if (session.expiresAt <= Date.now()) {
    sessions.delete(token);
    return null;
  }

  return session;
}

export function destroySession(token) {
  if (token) sessions.delete(token);
}

setInterval(() => {
  const now = Date.now();

  for (const [token, session] of sessions.entries()) {
    if (session.expiresAt <= now) sessions.delete(token);
  }

  for (const [key, state] of attempts.entries()) {
    pruneAttempt(state, now);
    if (!state.failures.length && !state.blockedUntil) attempts.delete(key);
  }
}, 5 * 60 * 1000).unref();

export function getClientIp(req) {
  const raw = req.ip || req.socket?.remoteAddress || '';
  return String(raw).replace(/^::ffff:/, '').trim() || 'desconocida';
}

function appendLog(line) {
  logQueue = logQueue
    .then(async () => {
      await fs.mkdir(logDir, { recursive: true });
      await fs.appendFile(logFile, `${line}\n`, 'utf8');
    })
    .catch((error) => {
      console.error('[bitwatt-auditoria] No se pudo escribir logs/auditoria.log:', error.message);
    });

  return logQueue;
}

/**
 * Registra el evento en dos lugares, como pide el documento:
 * - tabla MySQL auditoria_logs (usuario, acción, IP, fecha/hora)
 * - archivo logs/auditoria.log para el monitor
 */
export async function writeAudit({
  userId = null,
  email = null,
  action,
  ip = null,
  detail = '',
}) {
  const timestamp = new Date().toISOString();
  const cleanAction = String(action || 'EVENTO').trim().toUpperCase();
  const cleanEmail = email ? normalizeEmail(email) : '';
  const cleanIp = ip || 'desconocida';
  const cleanDetail = String(detail || '').replace(/\r?\n/g, ' ').trim();
  const line = `${timestamp} | ${cleanAction} | email=${cleanEmail || '-'} | ip=${cleanIp} | ${cleanDetail}`;

  await appendLog(line);

  const dbAction = `${cleanAction}${cleanEmail ? ` | ${cleanEmail}` : ''}${cleanDetail ? ` | ${cleanDetail}` : ''}`
    .slice(0, 100);

  try {
    await query(
      'INSERT INTO auditoria_logs (id_usuario, accion, ip_origen) VALUES (?, ?, ?)',
      [userId || null, dbAction, cleanIp],
    );
  } catch (error) {
    console.error('[bitwatt-auditoria] No se pudo guardar en auditoria_logs:', error.message);
  }
}

export function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ')
    ? header.slice(7).trim()
    : String(req.headers['x-session-token'] || '').trim();
  const session = getSession(token);

  if (!session) {
    res.status(401).json({
      error: 'Sesión no válida o expirada. Inicia sesión de nuevo.',
    });
    return;
  }

  // Además del token, se confirma en MySQL que la cuenta sigue existiendo y
  // activa. Desactivar o borrar un usuario invalida sus sesiones abiertas.
  query('SELECT estado FROM usuarios WHERE id_usuario = ? LIMIT 1', [session.id])
    .then((rows) => {
      const account = rows[0];

      if (!account || account.estado !== 'activo') {
        destroySession(token);
        res.status(401).json({
          error: 'La cuenta ya no está activa. Inicia sesión con otra cuenta.',
        });
        return;
      }

      req.token = token;
      req.user = session;
      next();
    })
    .catch(next);
}

export function requireRole(...roles) {
  return (req, res, next) => {
    if (!req.user) {
      res.status(401).json({ error: 'Sesión no válida o expirada. Inicia sesión de nuevo.' });
      return;
    }

    const allowed = roles.some((role) => (req.user.roles || []).includes(role));

    if (!allowed) {
      res.status(403).json({
        error: `No tienes permisos para esta acción. Se requiere el rol: ${roles.join(' o ')}.`,
      });
      return;
    }

    next();
  };
}
