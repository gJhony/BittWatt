import { Router } from 'express';
import { query } from '../db.js';
import { asyncHandler, mapAlert, num } from '../utils.js';

const router = Router();

const ALERT_SELECT = `
  SELECT a.id_alerta, a.id_regla, a.id_sensor, a.timestamp_alerta,
         a.valor_medido_kw, a.estado_alerta,
         r.nombre_regla, r.umbral_kw_max,
         c.codigo_circuito, z.nombre_zona, p.nombre_piso, e.nombre_edificio
  FROM alertas_anomalias a
  LEFT JOIN reglas_anomalias r ON r.id_regla = a.id_regla
  LEFT JOIN sensores_corriente s ON s.id_sensor = a.id_sensor
  LEFT JOIN circuitos_electricos c ON c.id_circuito = s.id_circuito
  LEFT JOIN zonas z ON z.id_zona = c.id_zona
  LEFT JOIN pisos p ON p.id_piso = z.id_piso
  LEFT JOIN edificios e ON e.id_edificio = p.id_edificio
`;

async function getReference() {
  const rows = await query(`
    SELECT
      (SELECT MAX(timestamp_lectura) FROM telemetria_lecturas) AS lastReading,
      (SELECT MAX(fecha_hora) FROM telemetria_agregada_horaria) AS lastHourly,
      (SELECT MAX(fecha) FROM telemetria_agregada_diaria) AS lastDaily
  `);
  const row = rows[0] || {};
  return [row.lastReading, row.lastHourly, row.lastDaily].filter(Boolean).sort().pop() || null;
}

function buildStats(alerts) {
  return {
    critical: alerts.filter((alert) => alert.level === 'critical' && !alert.resolved).length,
    warning: alerts.filter((alert) => alert.level === 'warning' && !alert.resolved).length,
    info: alerts.filter((alert) => alert.level === 'info' && !alert.resolved).length,
    pending: alerts.filter((alert) => !alert.resolved).length,
    resolved: alerts.filter((alert) => alert.resolved).length,
    total: alerts.length,
  };
}

router.get('/', asyncHandler(async (req, res) => {
  const reference = await getReference();
  const rows = await query(`${ALERT_SELECT} ORDER BY a.timestamp_alerta DESC`);
  const allAlerts = rows.map((row) => mapAlert(row, reference));

  const status = String(req.query.status || 'todas').toLowerCase();
  const level = String(req.query.level || 'todas').toLowerCase();
  const search = String(req.query.q || '').trim().toLowerCase();

  const alerts = allAlerts.filter((alert) => {
    if (status === 'pendientes' && alert.resolved) return false;
    if (status === 'resueltas' && !alert.resolved) return false;
    if (level !== 'todas' && alert.level !== level) return false;
    if (search && !`${alert.title} ${alert.place} ${alert.description}`.toLowerCase().includes(search)) {
      return false;
    }
    return true;
  });

  res.json({
    alerts,
    stats: buildStats(allAlerts),
    reference,
  });
}));

router.post('/resolve-all', asyncHandler(async (req, res) => {
  const result = await query(`
    UPDATE alertas_anomalias
    SET estado_alerta = 'resuelta'
    WHERE estado_alerta <> 'resuelta'
  `);

  res.json({
    updated: num(result.affectedRows),
    message: result.affectedRows === 0
      ? 'No había alertas pendientes.'
      : `${result.affectedRows} alerta(s) marcada(s) como resueltas.`,
  });
}));

router.patch('/:id', asyncHandler(async (req, res) => {
  const id = Number(req.params.id);
  const status = String(req.body?.status || '').toLowerCase();
  const allowed = new Set(['nueva', 'en_revision', 'resuelta']);

  if (!Number.isInteger(id) || id <= 0) {
    return res.status(400).json({ error: 'El id de la alerta no es válido.' });
  }

  if (!allowed.has(status)) {
    return res.status(400).json({
      error: 'Estado no válido. Usa nueva, en_revision o resuelta.',
    });
  }

  const result = await query(
    'UPDATE alertas_anomalias SET estado_alerta = ? WHERE id_alerta = ?',
    [status, id],
  );

  if (!result.affectedRows) {
    return res.status(404).json({ error: 'No se encontró la alerta.' });
  }

  const reference = await getReference();
  const rows = await query(`${ALERT_SELECT} WHERE a.id_alerta = ?`, [id]);

  res.json({
    alert: rows[0] ? mapAlert(rows[0], reference) : null,
    message: 'Alerta actualizada correctamente.',
  });
}));

export default router;
