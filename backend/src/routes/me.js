import { Router } from 'express';
import { query } from '../db.js';
import { asyncHandler, initials, num } from '../utils.js';

const router = Router();

router.get('/', asyncHandler(async (req, res) => {
  const [users, buildings, statsRows] = await Promise.all([
    query(`
      SELECT u.id_usuario AS id, u.nombre_completo AS name, u.email,
             u.estado AS status,
             GROUP_CONCAT(r.nombre_rol ORDER BY r.id_rol SEPARATOR ', ') AS roles
      FROM usuarios u
      LEFT JOIN usuario_roles ur ON ur.id_usuario = u.id_usuario
      LEFT JOIN roles r ON r.id_rol = ur.id_rol
      WHERE u.id_usuario = ? AND u.estado = 'activo'
      GROUP BY u.id_usuario, u.nombre_completo, u.email, u.estado
      LIMIT 1
    `, [req.user.id]),
    query(`
      SELECT id_edificio AS id, nombre_edificio AS name, direccion AS address,
             superficie_m2 AS areaM2, tipo_inmueble AS type
      FROM edificios
      ORDER BY id_edificio
      LIMIT 1
    `),
    query(`
      SELECT
        (SELECT COUNT(*) FROM alertas_anomalias WHERE estado_alerta <> 'resuelta') AS pendingAlerts,
        (SELECT COUNT(*) FROM circuitos_electricos) AS circuits,
        (SELECT COUNT(*) FROM nodos_esp32 WHERE estado_nodo = 'online') AS onlineNodes,
        (SELECT COUNT(*) FROM edificios) AS buildings,
        (SELECT COUNT(*) FROM usuarios WHERE estado = 'activo') AS users
    `),
  ]);

  const user = users[0] || null;
  const stats = statsRows[0] || {};

  if (!user) {
    res.status(401).json({ error: 'La cuenta ya no está activa. Inicia sesión con otra cuenta.' });
    return;
  }

  res.json({
    user: user
      ? {
          id: num(user.id),
          name: user.name,
          email: user.email,
          status: user.status,
          roles: user.roles ? user.roles.split(', ') : [],
          initials: initials(user.name),
        }
      : null,
    building: buildings[0] || null,
    stats: {
      pendingAlerts: num(stats.pendingAlerts),
      circuits: num(stats.circuits),
      onlineNodes: num(stats.onlineNodes),
      buildings: num(stats.buildings),
      users: num(stats.users),
    },
  });
}));

export default router;
