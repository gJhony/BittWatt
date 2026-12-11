import express from 'express';
import cors from 'cors';
import { checkConnection, dbConfig } from './db.js';
import { blockedAccountCount, requireAuth } from './security.js';
import authRouter from './routes/auth.js';
import meRouter from './routes/me.js';
import overviewRouter from './routes/overview.js';
import alertsRouter from './routes/alerts.js';
import historyRouter from './routes/history.js';
import settingsRouter from './routes/settings.js';

const app = express();
const port = Number(process.env.PORT) || 4000;
const allowedOrigins = (process.env.CORS_ORIGIN || 'http://localhost:5173')
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);
const localOriginPattern = /^https?:\/\/(localhost|127\.0\.0\.1|\[::1\])(:\d+)?$/;

app.disable('x-powered-by');

app.use(cors({
  origin(origin, callback) {
    if (!origin || allowedOrigins.includes(origin) || localOriginPattern.test(origin)) {
      callback(null, true);
      return;
    }
    callback(new Error(`Origen no permitido por CORS: ${origin}`));
  },
}));

// Defensa en capas: ninguna petición JSON puede superar 10 KB.
app.use(express.json({ limit: '10kb', strict: true }));

// Endpoint público de salud para el monitor: tiempo encendido y cuentas bloqueadas.
app.get('/api/salud', (req, res) => {
  res.json({
    estado: 'ok',
    servicio: 'bitwatt-backend',
    uptimeSegundos: Math.round(process.uptime()),
    cuentasBloqueadas: blockedAccountCount(),
    timestamp: new Date().toISOString(),
  });
});

app.get('/api/health', async (req, res, next) => {
  try {
    const database = await checkConnection();
    res.json({
      ok: true,
      service: 'bitwatt-backend',
      database: database.databaseName,
      serverTime: database.serverTime,
      blockedAccounts: blockedAccountCount(),
      config: {
        host: dbConfig.host,
        port: dbConfig.port,
        user: dbConfig.user,
        database: dbConfig.database,
      },
    });
  } catch (error) {
    next(error);
  }
});

// Rutas públicas de autenticación: /api/login, /api/register, /api/logout, /api/sesion.
app.use('/api', authRouter);

// A01: todas las rutas internas exigen el token entregado por el servidor al iniciar sesión.
app.use('/api/me', requireAuth, meRouter);
app.use('/api/overview', requireAuth, overviewRouter);
app.use('/api/alerts', requireAuth, alertsRouter);
app.use('/api/history', requireAuth, historyRouter);
app.use('/api/settings', requireAuth, settingsRouter);

app.use((req, res) => {
  res.status(404).json({ error: `Ruta no encontrada: ${req.method} ${req.originalUrl}` });
});

app.use((error, req, res, next) => {
  console.error('[bitwatt-backend]', error);

  if (res.headersSent) {
    next(error);
    return;
  }

  if (error.type === 'entity.too.large') {
    res.status(413).json({
      error: 'La petición supera el límite de 10 KB permitido por el servidor.',
    });
    return;
  }

  if (error.type === 'entity.parse.failed' || (error instanceof SyntaxError && error.status === 400)) {
    res.status(400).json({ error: 'El cuerpo de la petición no es un JSON válido.' });
    return;
  }

  if (String(error.message || '').startsWith('Origen no permitido por CORS')) {
    res.status(403).json({ error: 'Origen no permitido por CORS.' });
    return;
  }

  const status = error.code === 'ER_ACCESS_DENIED_ERROR'
    ? 503
    : error.code === 'ECONNREFUSED'
      ? 503
      : 500;

  res.status(status).json({
    error: status === 503
      ? 'No se pudo conectar con MySQL. Revisa backend/.env y que el servicio esté encendido.'
      : 'Error interno del servidor.',
    detail: process.env.NODE_ENV === 'production' ? undefined : error.message,
  });
});

app.listen(port, () => {
  console.log(`BitWatt API escuchando en http://localhost:${port}/api`);
  console.log(`MySQL: ${dbConfig.user}@${dbConfig.host}:${dbConfig.port}/${dbConfig.database}`);
  console.log('Seguridad activa: hash SHA-256 + sal, bloqueo por fuerza bruta, bitácora y límite de 10 KB.');
});
