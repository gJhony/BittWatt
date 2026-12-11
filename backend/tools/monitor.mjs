import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const backendDir = path.resolve(here, '..');
const logFile = path.join(backendDir, 'logs', 'auditoria.log');
const reportsDir = path.join(backendDir, 'reportes');
const apiUrl = (process.env.API_URL || 'http://127.0.0.1:4000/api').replace(/\/$/, '');

function option(name) {
  const withValue = process.argv.find((arg) => arg.startsWith(`--${name}=`));
  if (withValue) return withValue.slice(name.length + 3);

  const index = process.argv.indexOf(`--${name}`);
  if (index === -1) return null;

  const next = process.argv[index + 1];
  return next && !next.startsWith('--') ? next : true;
}

const watchOption = option('vigilar');
const watch = watchOption !== null;
const watchSeconds = watch
  ? Math.max(5, Number(watchOption === true ? 30 : watchOption) || 30)
  : 0;
const wantReport = process.argv.includes('--reporte');

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function formatUptime(seconds) {
  const total = Math.max(0, Math.round(Number(seconds) || 0));
  const hours = Math.floor(total / 3600);
  const minutes = Math.floor((total % 3600) / 60);
  const secs = total % 60;

  if (hours) return `${hours} h ${minutes} min`;
  if (minutes) return `${minutes} min ${secs} s`;
  return `${secs} s`;
}

async function checkHealth() {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 5000);

  try {
    const response = await fetch(`${apiUrl}/salud`, { signal: controller.signal });
    const body = await response.json().catch(() => null);

    if (!response.ok) {
      return { online: false, status: response.status, error: body?.error || `HTTP ${response.status}` };
    }

    return { online: true, status: response.status, body };
  } catch (error) {
    return { online: false, error: error.name === 'AbortError' ? 'tiempo de espera agotado' : error.message };
  } finally {
    clearTimeout(timer);
  }
}

function parseLine(line) {
  const parts = line.split(' | ');
  if (parts.length < 4) return null;

  const [timestamp, action, emailPart, ipPart, ...rest] = parts;

  return {
    timestamp,
    action,
    email: emailPart.replace(/^email=/, ''),
    ip: ipPart.replace(/^ip=/, ''),
    detail: rest.join(' | '),
    raw: line,
  };
}

async function readEvents() {
  try {
    const text = await fs.readFile(logFile, 'utf8');
    return text
      .split(/\r?\n/)
      .filter((line) => line.trim())
      .map(parseLine)
      .filter(Boolean);
  } catch (error) {
    if (error.code === 'ENOENT') return [];
    throw error;
  }
}

function analyze(events) {
  const counts = {};
  const failedByIp = new Map();
  const failedByEmail = new Map();
  const blocks = [];

  for (const event of events) {
    counts[event.action] = (counts[event.action] || 0) + 1;

    if (event.action === 'LOGIN_FALLIDO') {
      failedByIp.set(event.ip, (failedByIp.get(event.ip) || 0) + 1);
      failedByEmail.set(event.email, (failedByEmail.get(event.email) || 0) + 1);
    }

    if (event.action === 'BLOQUEO_FUERZA_BRUTA') {
      blocks.push(event);
      // El 5.º intento queda registrado como bloqueo, no como LOGIN_FALLIDO.
      failedByIp.set(event.ip, (failedByIp.get(event.ip) || 0) + 1);
      failedByEmail.set(event.email, (failedByEmail.get(event.email) || 0) + 1);
    }
  }

  const alerts = [];

  for (const [ip, attempts] of failedByIp.entries()) {
    if (attempts >= 5) {
      alerts.push(`Fuerza bruta desde ${ip}: ${attempts} intentos fallidos acumulados.`);
    }
  }

  for (const block of blocks) {
    alerts.push(`Cuenta bloqueada automáticamente: ${block.email} desde ${block.ip} (${block.timestamp}).`);
  }

  return { counts, failedByIp, failedByEmail, blocks, alerts };
}

function printCheck(health, analysis) {
  console.log('');
  console.log('BitWatt · monitor de seguridad');
  console.log(`API: ${apiUrl}/salud`);

  if (health.online) {
    const body = health.body || {};
    console.log(`Servidor: EN LÍNEA · uptime ${formatUptime(body.uptimeSegundos)} · cuentas bloqueadas: ${body.cuentasBloqueadas ?? 0}`);
  } else {
    console.log(`Servidor: CAÍDO · ${health.error || `HTTP ${health.status}`}`);
  }

  const labels = {
    LOGIN_OK: 'inicios de sesión correctos',
    LOGIN_FALLIDO: 'intentos fallidos',
    LOGIN_BLOQUEADO: 'intentos rechazados por bloqueo',
    BLOQUEO_FUERZA_BRUTA: 'bloqueos por fuerza bruta',
    REGISTRO: 'registros',
    LOGOUT: 'cierres de sesión',
    CAMBIO_CONFIGURACION: 'cambios de configuración',
  };

  const entries = Object.entries(analysis.counts).sort((a, b) => b[1] - a[1]);

  if (!entries.length) {
    console.log('Bitácora: sin eventos registrados todavía.');
  } else {
    console.log('Bitácora:');
    for (const [action, total] of entries) {
      console.log(`  - ${labels[action] || action}: ${total}`);
    }
  }

  if (analysis.alerts.length) {
    console.log('');
    for (const alert of analysis.alerts) {
      console.log(`[ALERTA] ${alert}`);
    }
  } else {
    console.log('Sin actividad sospechosa.');
  }
}

function tableRows(entries) {
  if (!entries.length) return '| — | 0 |';
  return entries.map(([key, value]) => `| ${key} | ${value} |`).join('\n');
}

async function generateReport(health, analysis, events) {
  await fs.mkdir(reportsDir, { recursive: true });

  const now = new Date();
  const stamp = now.toISOString().replace(/[:.]/g, '-').slice(0, 19);
  const file = path.join(reportsDir, `reporte-${stamp}.md`);
  const generated = now.toLocaleString('es-MX', { hour12: false });
  const eventRows = Object.entries(analysis.counts).sort((a, b) => b[1] - a[1]);
  const ipRows = [...analysis.failedByIp.entries()].sort((a, b) => b[1] - a[1]);
  const emailRows = [...analysis.failedByEmail.entries()].sort((a, b) => b[1] - a[1]);
  const blockRows = analysis.blocks.map((block) => `| ${block.timestamp} | ${block.email} | ${block.ip} |`);

  const content = `# Reporte de incidente — BitWatt GridSense

Generado: ${generated}
Fuente: \`logs/auditoria.log\`
Endpoint de salud: \`${apiUrl}/salud\`

## 1. Estado del servidor al generar el reporte

${health.online
    ? `- Estado: EN LÍNEA
- Tiempo encendido: ${formatUptime(health.body?.uptimeSegundos)}
- Cuentas bloqueadas en este momento: ${health.body?.cuentasBloqueadas ?? 0}`
    : `- Estado: CAÍDO
- Detalle: ${health.error || `HTTP ${health.status}`}`}

## 2. Eventos registrados

| Tipo de evento | Cantidad |
| --- | ---: |
${tableRows(eventRows)}

## 3. Intentos fallidos por IP

| IP de origen | Intentos |
| --- | ---: |
${tableRows(ipRows)}

## 4. Cuentas atacadas

| Cuenta | Intentos |
| --- | ---: |
${tableRows(emailRows)}

## 5. Bloqueos automáticos

${blockRows.length
    ? `| Fecha y hora | Cuenta | IP |
| --- | --- | --- |
${blockRows.join('\n')}`
    : 'No se registraron bloqueos automáticos.'}

## 6. Cómo respondió el sistema

- El servidor cuenta los intentos fallidos por cuenta e IP.
- Tras 5 intentos fallidos en menos de 10 minutos, bloquea el acceso durante 15 minutos.
- El bloqueo se aplica antes de validar la contraseña, por lo que no se entra ni con la contraseña correcta.
- Cada intento queda en la bitácora con correo, acción, IP y fecha/hora.
- El monitor marca una alerta cuando una IP acumula 5 o más intentos fallidos o cuando hay una cuenta bloqueada.

## 7. Recomendaciones

1. Revisar las direcciones IP con más intentos fallidos y confirmar si son conocidas.
2. Si una IP no es conocida, bloquearla en el firewall o en el proveedor del servidor.
3. Pedir a los usuarios afectados que cambien su contraseña.
4. Mantener la bitácora y los respaldos 3-2-1 al día.
5. Si hubo acceso no autorizado, restaurar el último respaldo confiable y documentar las lecciones aprendidas.

## 8. Detalle de eventos (últimos 50)

\`\`\`text
${events.slice(-50).map((event) => event.raw).join('\n') || 'Sin eventos registrados.'}
\`\`\`
`;

  await fs.writeFile(file, content, 'utf8');
  return file;
}

async function runOnce() {
  const [health, events] = await Promise.all([checkHealth(), readEvents()]);
  const analysis = analyze(events);
  printCheck(health, analysis);

  return { health, events, analysis };
}

if (watch) {
  console.log(`Vigilancia continua cada ${watchSeconds} segundos. Usa Ctrl+C para detener.`);
  let reportGenerated = false;

  while (true) {
    const result = await runOnce();

    if (wantReport && !reportGenerated) {
      const file = await generateReport(result.health, result.analysis, result.events);
      console.log(`Reporte generado: ${file}`);
      reportGenerated = true;
    }

    await sleep(watchSeconds * 1000);
  }
} else {
  const result = await runOnce();

  if (wantReport) {
    const file = await generateReport(result.health, result.analysis, result.events);
    console.log(`Reporte generado: ${file}`);
  }

  process.exitCode = result.health.online && !result.analysis.alerts.length ? 0 : 1;
}
