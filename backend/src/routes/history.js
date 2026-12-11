import { Router } from 'express';
import { query } from '../db.js';
import {
  asyncHandler,
  formatPeriod,
  formatShortDate,
  num,
  round,
  shiftDate,
  sum,
} from '../utils.js';

const router = Router();

const RANGE_DAYS = {
  7: 7,
  30: 30,
  90: 90,
  365: 365,
};

function isValidDate(value) {
  return typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value);
}

router.get('/', asyncHandler(async (req, res) => {
  const requestedRange = Number(req.query.range);
  const days = RANGE_DAYS[requestedRange] || 30;

  const [latestRows, tariffRows, factorRows] = await Promise.all([
    query(`
      SELECT
        (SELECT MAX(timestamp_lectura) FROM telemetria_lecturas) AS lastReading,
        (SELECT MAX(fecha_hora) FROM telemetria_agregada_horaria) AS lastHourly,
        (SELECT MAX(fecha) FROM telemetria_agregada_diaria) AS lastDaily,
        (SELECT MIN(fecha) FROM telemetria_agregada_diaria) AS firstDaily
    `),
    query(`
      SELECT nombre_tarifa AS name, costo_kwh_base AS base,
             costo_kwh_intermedio AS intermediate, costo_kwh_punta AS peak
      FROM tarifas_electricas
      ORDER BY vigencia_inicio DESC, id_tarifa DESC
      LIMIT 1
    `),
    query(`
      SELECT anio AS year, factor_kg_co2_kwh AS factor
      FROM factores_emision_co2
      ORDER BY anio DESC
      LIMIT 1
    `),
  ]);

  const latest = latestRows[0] || {};
  const dates = [latest.lastReading, latest.lastHourly, latest.lastDaily].filter(Boolean).sort();
  const anchor = String(dates[dates.length - 1] || new Date().toISOString()).slice(0, 10);
  const firstAvailable = String(latest.firstDaily || anchor).slice(0, 10);

  const requestedFrom = isValidDate(req.query.from) ? req.query.from : null;
  const requestedTo = isValidDate(req.query.to) ? req.query.to : null;

  const to = requestedTo || anchor;
  const from = requestedFrom || shiftDate(anchor, -(days - 1));

  const tariff = tariffRows[0] || null;
  const factor = factorRows[0] || null;
  const rate = tariff
    ? round((num(tariff.base) + num(tariff.intermediate) + num(tariff.peak)) / 3, 4)
    : 0;
  const emissionFactor = factor ? num(factor.factor) : 0;

  const rawRows = await query(`
    SELECT DATE_FORMAT(d.fecha, '%Y-%m-%d') AS date,
           c.codigo_circuito AS code,
           z.nombre_zona AS zone,
           d.kwh_total_dia AS kwh,
           d.kwh_horario_operativo AS operational,
           d.kwh_horario_no_operativo AS nonOperational
    FROM telemetria_agregada_diaria d
    JOIN sensores_corriente s ON s.id_sensor = d.id_sensor
    JOIN circuitos_electricos c ON c.id_circuito = s.id_circuito
    JOIN zonas z ON z.id_zona = c.id_zona
    WHERE d.fecha BETWEEN ? AND ?
    ORDER BY d.fecha DESC, d.kwh_total_dia DESC
  `, [from, to]);

  const totalKwh = round(sum(rawRows, 'kwh'), 4);
  const averageKwh = rawRows.length ? totalKwh / rawRows.length : 0;

  const rows = rawRows.map((row) => {
    const kwh = round(row.kwh, 4);
    const vsAverage = averageKwh > 0 ? round(((kwh - averageKwh) / averageKwh) * 100, 1) : null;

    return {
      date: row.date,
      dateLabel: formatShortDate(row.date),
      code: row.code,
      zone: row.zone,
      kwh,
      operational: round(row.operational, 4),
      nonOperational: round(row.nonOperational, 4),
      costMxn: round(kwh * rate, 2),
      co2Kg: round(kwh * emissionFactor, 4),
      vsAveragePct: vsAverage,
    };
  });

  let seriesRows = await query(`
    SELECT DATE_FORMAT(fecha_hora, '%d/%m %H:%i') AS label,
           SUM(kwh_total) AS value
    FROM telemetria_agregada_horaria
    WHERE DATE(fecha_hora) BETWEEN ? AND ?
    GROUP BY fecha_hora
    ORDER BY fecha_hora
  `, [from, to]);

  let seriesUnit = 'kWh';

  if (!seriesRows.length) {
    seriesRows = await query(`
      SELECT DATE_FORMAT(fecha, '%d/%m') AS label,
             SUM(kwh_total_dia) AS value
      FROM telemetria_agregada_diaria
      WHERE fecha BETWEEN ? AND ?
      GROUP BY fecha
      ORDER BY fecha
    `, [from, to]);
  }

  if (!seriesRows.length) {
    seriesUnit = 'kW';
    seriesRows = await query(`
      SELECT DATE_FORMAT(timestamp_lectura, '%d/%m %H:%i') AS label,
             SUM(potencia_activa_kw) AS value
      FROM telemetria_lecturas
      WHERE DATE(timestamp_lectura) BETWEEN ? AND ?
      GROUP BY timestamp_lectura
      ORDER BY timestamp_lectura
    `, [from, to]);
  }

  const indexRows = await query(`
    SELECT periodo_mes_anio AS period, puntaje_iee AS score
    FROM indices_eficiencia
    ORDER BY periodo_mes_anio DESC
    LIMIT 2
  `);

  const currentIndex = indexRows[0] || null;
  const previousIndex = indexRows[1] || null;
  const changePct = currentIndex && previousIndex && num(previousIndex.score) > 0
    ? round(((num(currentIndex.score) - num(previousIndex.score)) / num(previousIndex.score)) * 100, 1)
    : null;

  res.json({
    period: {
      from,
      to,
      label: formatPeriod(from, to),
      dataThrough: dates[dates.length - 1] || null,
      firstAvailable,
    },
    series: {
      labels: seriesRows.map((row) => row.label),
      values: seriesRows.map((row) => round(row.value, 4)),
      unit: seriesUnit,
    },
    summary: {
      consumptionKwh: totalKwh,
      costMxn: round(totalKwh * rate, 2),
      co2Kg: round(totalKwh * emissionFactor, 4),
      changePct,
      circuits: new Set(rows.map((row) => row.code)).size,
      rate,
      emissionFactor,
      tariffName: tariff?.name || null,
    },
    rows,
    available: {
      from: firstAvailable,
      to: anchor,
      hasData: rows.length > 0,
    },
  });
}));

export default router;
