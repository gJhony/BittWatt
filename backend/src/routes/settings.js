import { Router } from 'express';
import { query, withTransaction } from '../db.js';
import { getClientIp, requireRole, writeAudit } from '../security.js';
import { asyncHandler, num, round } from '../utils.js';

const router = Router();

async function loadSettings() {
  const [buildings, tariffs, factors, rules, circuits, users] = await Promise.all([
    query(`
      SELECT id_edificio AS id, nombre_edificio AS name, direccion AS address,
             superficie_m2 AS areaM2, tipo_inmueble AS type
      FROM edificios
      ORDER BY id_edificio
      LIMIT 1
    `),
    query(`
      SELECT id_tarifa AS id, nombre_tarifa AS name, costo_kwh_base AS base,
             costo_kwh_intermedio AS intermediate, costo_kwh_punta AS peak,
             vigencia_inicio AS validFrom
      FROM tarifas_electricas
      ORDER BY vigencia_inicio DESC, id_tarifa DESC
      LIMIT 1
    `),
    query(`
      SELECT id_factor_co2 AS id, anio AS year, factor_kg_co2_kwh AS factor,
             fuente_oficial AS source
      FROM factores_emision_co2
      ORDER BY anio DESC
      LIMIT 1
    `),
    query(`
      SELECT r.id_regla AS id, r.id_circuito AS circuitId, r.nombre_regla AS name,
             r.umbral_kw_max AS thresholdKw,
             r.hora_inicio_permitida AS startTime, r.hora_fin_permitida AS endTime,
             c.codigo_circuito AS circuit
      FROM reglas_anomalias r
      LEFT JOIN circuitos_electricos c ON c.id_circuito = r.id_circuito
      ORDER BY r.id_regla
    `),
    query(`
      SELECT c.id_circuito AS id, c.codigo_circuito AS code,
             c.voltaje_nominal AS voltage, c.amperaje_maximo AS amperage,
             z.id_zona AS zoneId, z.nombre_zona AS zone,
             p.nombre_piso AS floor, e.id_edificio AS buildingId, e.nombre_edificio AS building,
             MAX(s.id_sensor) AS sensorId, MAX(s.modelo_sensor) AS sensorModel,
             MAX(n.id_nodo) AS nodeId, MAX(n.estado_nodo) AS nodeStatus,
             MAX(n.ultima_conexion) AS lastConnection
      FROM circuitos_electricos c
      LEFT JOIN zonas z ON z.id_zona = c.id_zona
      LEFT JOIN pisos p ON p.id_piso = z.id_piso
      LEFT JOIN edificios e ON e.id_edificio = p.id_edificio
      LEFT JOIN sensores_corriente s ON s.id_circuito = c.id_circuito
      LEFT JOIN nodos_esp32 n ON n.id_nodo = s.id_nodo
      GROUP BY c.id_circuito, c.codigo_circuito, c.voltaje_nominal, c.amperaje_maximo,
               z.id_zona, z.nombre_zona, p.nombre_piso, e.id_edificio, e.nombre_edificio
      ORDER BY c.id_circuito
    `),
    query(`
      SELECT u.id_usuario AS id, u.nombre_completo AS name, u.email,
             GROUP_CONCAT(r.nombre_rol ORDER BY r.id_rol SEPARATOR ', ') AS roles
      FROM usuarios u
      LEFT JOIN usuario_roles ur ON ur.id_usuario = u.id_usuario
      LEFT JOIN roles r ON r.id_rol = ur.id_rol
      GROUP BY u.id_usuario, u.nombre_completo, u.email
      ORDER BY u.id_usuario
    `),
  ]);

  const building = buildings[0] || null;
  const tariff = tariffs[0] || null;
  const factor = factors[0] || null;
  const globalRule = rules.find((rule) => rule.circuitId == null) || null;
  const standbyRule = rules.find((rule) => rule.circuitId != null) || null;

  const rate = tariff
    ? round((num(tariff.base) + num(tariff.intermediate) + num(tariff.peak)) / 3, 4)
    : 0;
  const maxDemand = round(circuits.reduce(
    (total, circuit) => total + (num(circuit.voltage) * num(circuit.amperage)) / 1000,
    0,
  ), 2);

  return {
    values: {
      rate,
      emissionFactor: factor ? num(factor.factor) : 0,
      openingHour: globalRule ? String(globalRule.startTime).slice(0, 2) : '7',
      closingHour: globalRule ? String(globalRule.endTime).slice(0, 2) : '19',
      maxDemand,
      afterHoursPeak: globalRule ? round(num(globalRule.thresholdKw) * 1000, 0) : 1200,
      standbyLimit: standbyRule ? round(num(standbyRule.thresholdKw) * 1000, 0) : 600,
    },
    tariff,
    factor,
    rules,
    circuits: circuits.map((circuit) => ({
      ...circuit,
      rule: rules.find((rule) => rule.circuitId === circuit.id) || null,
      enabled: true,
    })),
    building,
    users: users.map((user) => ({
      ...user,
      roles: user.roles ? user.roles.split(', ') : [],
    })),
  };
}

router.get('/', asyncHandler(async (req, res) => {
  res.json(await loadSettings());
}));

function nonNegative(value) {
  const parsed = Number(value);
  return Number.isFinite(parsed) && parsed >= 0 ? parsed : null;
}

router.put('/', requireRole('Administrador'), asyncHandler(async (req, res) => {
  const body = req.body || {};
  const rate = nonNegative(body.rate);
  const emissionFactor = nonNegative(body.emissionFactor);
  const openingHour = nonNegative(body.openingHour);
  const closingHour = nonNegative(body.closingHour);
  const afterHoursPeak = nonNegative(body.afterHoursPeak);
  const standbyLimit = nonNegative(body.standbyLimit);

  if ([rate, emissionFactor, openingHour, closingHour, afterHoursPeak, standbyLimit].some((value) => value == null)) {
    return res.status(400).json({
      error: 'Todos los valores numéricos de configuración son obligatorios y deben ser mayores o iguales a cero.',
    });
  }

  if (openingHour > 23 || closingHour > 23) {
    return res.status(400).json({ error: 'Las horas deben estar entre 0 y 23.' });
  }

  const current = await loadSettings();
  const tariffId = current.tariff?.id;
  const factorId = current.factor?.id;
  const globalRule = current.rules.find((rule) => rule.circuitId == null) || null;
  const standbyRule = current.rules.find((rule) => rule.circuitId != null) || null;

  if (!tariffId || !factorId) {
    return res.status(409).json({ error: 'No hay tarifa o factor de emisión configurados en la base.' });
  }

  await withTransaction(async (connection) => {
    await connection.query(
      `UPDATE tarifas_electricas
       SET costo_kwh_base = ?, costo_kwh_intermedio = ?, costo_kwh_punta = ?
       WHERE id_tarifa = ?`,
      [rate, rate, rate, tariffId],
    );

    await connection.query(
      'UPDATE factores_emision_co2 SET factor_kg_co2_kwh = ? WHERE id_factor_co2 = ?',
      [emissionFactor, factorId],
    );

    if (globalRule) {
      await connection.query(
        `UPDATE reglas_anomalias
         SET hora_inicio_permitida = ?, hora_fin_permitida = ?, umbral_kw_max = ?
         WHERE id_regla = ?`,
        [`${String(Math.trunc(openingHour)).padStart(2, '0')}:00:00`, `${String(Math.trunc(closingHour)).padStart(2, '0')}:00:00`, afterHoursPeak / 1000, globalRule.id],
      );
    }

    if (standbyRule) {
      await connection.query(
        'UPDATE reglas_anomalias SET umbral_kw_max = ? WHERE id_regla = ?',
        [standbyLimit / 1000, standbyRule.id],
      );
    }
  });

  await writeAudit({
    userId: req.user.id,
    email: req.user.email,
    action: 'CAMBIO_CONFIGURACION',
    ip: getClientIp(req),
    detail: `tarifa=${rate}; factor=${emissionFactor}; horario=${openingHour}-${closingHour}; umbral=${afterHoursPeak}/${standbyLimit}`,
  });

  res.json({
    ...(await loadSettings()),
    message: 'Configuración guardada en MySQL.',
  });
}));

export default router;
