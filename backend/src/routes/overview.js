import { Router } from 'express';
import { query } from '../db.js';
import { asyncHandler, efficiencyLabel, formatDateTime, formatPeriod, initials, mapAlert, num, round, sum } from '../utils.js';

const router = Router();

router.get('/', asyncHandler(async (req, res) => {
  const buildings = await query(`
    SELECT id_edificio AS id, nombre_edificio AS name, direccion AS address,
           superficie_m2 AS areaM2, tipo_inmueble AS type
    FROM edificios
    ORDER BY id_edificio
    LIMIT 1
  `);

  const building = buildings[0] || null;
  const buildingId = building?.id ?? null;

  const [costRows, indexRows, tariffRows, factorRows, co2Rows, latestRows] = await Promise.all([
    query(`
      SELECT MIN(periodo_inicio) AS fromDate, MAX(periodo_fin) AS toDate,
             COALESCE(SUM(kwh_consumidos), 0) AS kwh,
             COALESCE(SUM(monto_mxn), 0) AS cost
      FROM calculos_costos
    `),
    query(`
      SELECT periodo_mes_anio AS period, puntaje_iee AS score, kwh_por_m2 AS intensity
      FROM indices_eficiencia
      WHERE (? IS NULL OR id_edificio = ?)
      ORDER BY periodo_mes_anio DESC
      LIMIT 2
    `, [buildingId, buildingId]),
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
      SELECT COALESCE(SUM(kg_co2_equivalente), 0) AS kg,
             COALESCE(SUM(total_kwh), 0) AS kwh
      FROM registro_emisiones_co2
      WHERE (? IS NULL OR id_edificio = ?)
    `, [buildingId, buildingId]),
    query(`
      SELECT
        (SELECT MAX(timestamp_lectura) FROM telemetria_lecturas) AS lastReading,
        (SELECT MAX(fecha_hora) FROM telemetria_agregada_horaria) AS lastHourly,
        (SELECT MAX(fecha) FROM telemetria_agregada_diaria) AS lastDaily,
        (SELECT MAX(periodo_fin) FROM calculos_costos) AS lastCost
    `),
  ]);

  const cost = costRows[0] || {};
  const tariff = tariffRows[0] || null;
  const factor = factorRows[0] || null;
  const co2 = co2Rows[0] || { kg: 0, kwh: 0 };
  const latest = latestRows[0] || {};
  const dates = [latest.lastReading, latest.lastHourly, latest.lastDaily].filter(Boolean).sort();
  const latestData = dates[dates.length - 1] || null;
  const updatedAt = [latestData, latest.lastCost].filter(Boolean).sort().pop() || null;

  const rate = tariff
    ? round((num(tariff.base) + num(tariff.intermediate) + num(tariff.peak)) / 3, 4)
    : 0;
  const emissionFactor = factor ? num(factor.factor) : 0;

  const periodTo = String(cost.toDate || latestData || '').slice(0, 10) || null;
  const periodFrom = String(cost.fromDate || '').slice(0, 10) || null;
  const anchorDate = String(latestData || periodTo || new Date().toISOString()).slice(0, 10);
  const fromDate = new Date(`${anchorDate}T12:00:00`);
  fromDate.setDate(fromDate.getDate() - 29);
  const chartFrom = periodFrom && periodFrom < anchorDate ? periodFrom : fromDate.toISOString().slice(0, 10);

  const dailyTotalRows = await query(`
    SELECT COALESCE(SUM(kwh_total_dia), 0) AS kwh
    FROM telemetria_agregada_diaria
    WHERE fecha BETWEEN ? AND ?
  `, [chartFrom, anchorDate]);

  const dailyTotal = num(dailyTotalRows[0]?.kwh);
  const consumptionKwh = round(num(cost.kwh) > 0 ? cost.kwh : dailyTotal, 4);
  const costMxn = round(num(cost.cost) > 0 ? cost.cost : consumptionKwh * rate, 2);
  const co2Kg = round(num(co2.kg) > 0 ? co2.kg : consumptionKwh * emissionFactor, 4);

  const currentIndex = indexRows[0] || null;
  const previousIndex = indexRows[1] || null;
  const efficiency = currentIndex ? round(currentIndex.score, 1) : null;
  const efficiencyDelta = currentIndex && previousIndex
    ? round(num(currentIndex.score) - num(previousIndex.score), 1)
    : null;
  const efficiencyDeltaPct = currentIndex && previousIndex && num(previousIndex.score) > 0
    ? round(((num(currentIndex.score) - num(previousIndex.score)) / num(previousIndex.score)) * 100, 1)
    : null;

  let chartRows = await query(`
    SELECT DATE_FORMAT(fecha_hora, '%d/%m %H:%i') AS label,
           SUM(kwh_total) AS value
    FROM telemetria_agregada_horaria
    WHERE fecha_hora BETWEEN ? AND ?
    GROUP BY fecha_hora
    ORDER BY fecha_hora
  `, [`${chartFrom} 00:00:00`, `${anchorDate} 23:59:59`]);

  let chartUnit = 'kWh';

  if (!chartRows.length) {
    chartRows = await query(`
      SELECT DATE_FORMAT(fecha, '%d/%m') AS label,
             SUM(kwh_total_dia) AS value
      FROM telemetria_agregada_diaria
      WHERE fecha BETWEEN ? AND ?
      GROUP BY fecha
      ORDER BY fecha
    `, [chartFrom, anchorDate]);
  }

  if (!chartRows.length) {
    chartUnit = 'kW';
    chartRows = await query(`
      SELECT DATE_FORMAT(timestamp_lectura, '%d/%m %H:%i') AS label,
             SUM(potencia_activa_kw) AS value
      FROM telemetria_lecturas
      WHERE DATE(timestamp_lectura) BETWEEN ? AND ?
      GROUP BY timestamp_lectura
      ORDER BY timestamp_lectura
    `, [chartFrom, anchorDate]);
  }

  const dailyRows = await query(`
    SELECT DATE_FORMAT(d.fecha, '%Y-%m-%d') AS date,
           DATE_FORMAT(d.fecha, '%d %b') AS day,
           c.codigo_circuito AS code,
           z.nombre_zona AS zone,
           SUM(d.kwh_horario_operativo) AS operational,
           SUM(d.kwh_horario_no_operativo) AS nonOperational,
           SUM(d.kwh_total_dia) AS total
    FROM telemetria_agregada_diaria d
    JOIN sensores_corriente s ON s.id_sensor = d.id_sensor
    JOIN circuitos_electricos c ON c.id_circuito = s.id_circuito
    JOIN zonas z ON z.id_zona = c.id_zona
    WHERE d.fecha BETWEEN ? AND ?
    GROUP BY d.fecha, c.id_circuito, c.codigo_circuito, z.nombre_zona
    ORDER BY d.fecha DESC, total DESC
    LIMIT 8
  `, [chartFrom, anchorDate]);

  const alertRows = await query(`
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
    ORDER BY a.timestamp_alerta DESC
    LIMIT 5
  `);

  res.json({
    building,
    period: {
      from: periodFrom,
      to: periodTo,
      label: formatPeriod(periodFrom, periodTo),
      dataThrough: latestData,
    },
    metrics: {
      consumptionKwh,
      costMxn,
      co2Kg,
      efficiency,
      efficiencyPeriod: currentIndex?.period || null,
      efficiencyDelta,
      efficiencyDeltaPct,
      previousEfficiency: previousIndex ? round(previousIndex.score, 1) : null,
      previousEfficiencyPeriod: previousIndex?.period || null,
      efficiencyLabel: efficiency == null ? null : efficiencyLabel(efficiency),
      co2Factor: emissionFactor,
      rate,
      tariffName: tariff?.name || null,
      circuits: dailyRows.length,
      dailyTotal: round(dailyTotal, 4),
    },
    chart: {
      labels: chartRows.map((row) => row.label),
      values: chartRows.map((row) => round(row.value, 4)),
      unit: chartUnit,
      total: round(sum(chartRows, 'value'), 4),
    },
    daily: dailyRows.map((row) => ({
      date: row.date,
      label: row.code,
      zone: row.zone,
      operational: round(row.operational, 4),
      nonOperational: round(row.nonOperational, 4),
      total: round(row.total, 4),
    })),
    alerts: alertRows.map((row) => mapAlert(row, latestData)),
    updatedAt,
    updatedAtLabel: updatedAt ? formatDateTime(updatedAt) : 'Sin datos',
  });
}));

export default router;
