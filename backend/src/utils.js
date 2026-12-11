const MONTHS_ES = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

export function asyncHandler(handler) {
  return (req, res, next) => Promise.resolve(handler(req, res, next)).catch(next);
}

export function num(value, fallback = 0) {
  const parsed = Number(value);
  return Number.isFinite(parsed) ? parsed : fallback;
}

export function round(value, digits = 2) {
  const factor = 10 ** digits;
  return Math.round(num(value) * factor) / factor;
}

export function sum(rows, key) {
  return rows.reduce((total, row) => total + num(row[key]), 0);
}

function parseDate(value) {
  if (!value) return null;
  if (value instanceof Date) return value;
  const text = String(value);
  if (/^\d{4}-\d{2}-\d{2}$/.test(text)) {
    return new Date(`${text}T12:00:00`);
  }
  return new Date(text.replace(' ', 'T'));
}

export function formatShortDate(value) {
  const date = parseDate(value);
  if (!date || Number.isNaN(date.getTime())) return String(value || '');
  return `${String(date.getDate()).padStart(2, '0')} ${MONTHS_ES[date.getMonth()]}`;
}

export function formatDate(value) {
  const date = parseDate(value);
  if (!date || Number.isNaN(date.getTime())) return String(value || '');
  return `${String(date.getDate()).padStart(2, '0')} ${MONTHS_ES[date.getMonth()]} ${date.getFullYear()}`;
}

export function formatDateTime(value) {
  const date = parseDate(value);
  if (!date || Number.isNaN(date.getTime())) return String(value || '');
  const hours = String(date.getHours()).padStart(2, '0');
  const minutes = String(date.getMinutes()).padStart(2, '0');
  return `${formatDate(value)} · ${hours}:${minutes}`;
}

export function formatPeriod(fromValue, toValue) {
  if (!fromValue && !toValue) return 'Sin periodo';
  if (!fromValue) return `Hasta ${formatDate(toValue)}`;
  if (!toValue) return `Desde ${formatDate(fromValue)}`;
  return `${formatShortDate(fromValue)} – ${formatDate(toValue)}`;
}

export function timeAgo(value, reference) {
  const target = parseDate(value);
  const base = parseDate(reference) || new Date();
  if (!target || Number.isNaN(target.getTime())) return '';

  const minutes = Math.max(0, Math.round((base.getTime() - target.getTime()) / 60000));

  if (minutes < 1) return 'Ahora';
  if (minutes < 60) return `Hace ${minutes} min`;
  if (minutes < 1440) return `Hace ${Math.round(minutes / 60)} h`;
  return `Hace ${Math.round(minutes / 1440)} d`;
}

export function initials(name) {
  const words = String(name || '').trim().split(/\s+/).filter(Boolean);
  if (!words.length) return 'BW';
  if (words.length === 1) return words[0].slice(0, 2).toUpperCase();
  return `${words[0][0]}${words[words.length - 1][0]}`.toUpperCase();
}

export function efficiencyLabel(score) {
  if (score >= 85) return 'Muy eficiente';
  if (score >= 70) return 'Eficiente';
  if (score >= 50) return 'Mejorable';
  return 'Necesita atención';
}

export function mapAlert(row, reference) {
  const measuredKw = round(row.valor_medido_kw, 4);
  const thresholdKw = row.umbral_kw_max == null ? null : round(row.umbral_kw_max, 2);
  const resolved = row.estado_alerta === 'resuelta';
  const level = resolved ? 'info' : thresholdKw != null && measuredKw >= thresholdKw ? 'critical' : 'warning';
  const statusLabels = {
    nueva: 'Nueva',
    en_revision: 'En revisión',
    resuelta: 'Resuelta',
  };
  const statusLabel = statusLabels[row.estado_alerta] || row.estado_alerta;
  const place = [row.nombre_edificio, row.nombre_piso, row.nombre_zona, row.codigo_circuito]
    .filter(Boolean)
    .join(' · ');

  return {
    id: Number(row.id_alerta),
    level,
    title: row.nombre_regla || 'Alerta de consumo',
    place: place || 'Sin ubicación registrada',
    time: timeAgo(row.timestamp_alerta, reference),
    description: `${row.nombre_regla || 'Alerta de consumo'} · Medición ${measuredKw.toFixed(4)} kW${
      thresholdKw != null ? ` · umbral ${thresholdKw.toFixed(2)} kW` : ''
    } · Estado: ${statusLabel}.`,
    status: row.estado_alerta,
    statusLabel,
    resolved,
    measuredKw,
    thresholdKw,
    timestamp: row.timestamp_alerta,
    ruleId: row.id_regla,
    sensorId: row.id_sensor,
    circuit: row.codigo_circuito || null,
    zone: row.nombre_zona || null,
    floor: row.nombre_piso || null,
    building: row.nombre_edificio || null,
  };
}

export function toIsoDate(date) {
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
}

export function shiftDate(dateString, days) {
  const date = new Date(`${String(dateString).slice(0, 10)}T12:00:00`);
  date.setDate(date.getDate() + days);
  return toIsoDate(date);
}
