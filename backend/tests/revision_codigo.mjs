import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const backendDir = path.resolve(here, '..');
const roots = [
  path.join(backendDir, 'src'),
  path.resolve(backendDir, '../frontend/src'),
];
const extensions = new Set(['.js', '.jsx', '.mjs', '.ts', '.tsx']);
const ignoredDirs = new Set(['node_modules', 'dist', 'build', '.git', 'coverage']);

const lineRules = [
  {
    name: 'HTML sin escapar',
    test: (line) => /dangerouslySetInnerHTML|\.innerHTML\s*=|document\.write\s*\(/.test(line),
  },
  {
    name: 'Ejecución de código dinámico',
    test: (line) => /\beval\s*\(|\bnew\s+Function\s*\(/.test(line),
  },
  {
    name: 'Contraseña escrita en el código',
    test: (line) => /(password|passwd|contrasena|contraseña|clave)\s*[:=]\s*['"][^'"]{4,}['"]/i.test(line),
  },
];

const contentRules = [
  {
    name: 'Consulta SQL concatenada con variables',
    // Se permite interpolar constantes en MAYÚSCULAS (fragmentos SQL fijos),
    // pero no datos de la petición como ${req.query.x}, ${body.email} o ${id}.
    test: (text) => /(query|execute)\s*\(\s*`[^`]*\$\{(?!\s*[A-Z][A-Z0-9_]*\s*\})/s.test(text)
      || /(query|execute)\s*\(\s*`[^`]*`\s*\+/s.test(text)
      || /(query|execute)\s*\(\s*['"][^'"]*['"]\s*\+/.test(text),
  },
];

async function walk(directory) {
  let entries;

  try {
    entries = await fs.readdir(directory, { withFileTypes: true });
  } catch (error) {
    if (error.code === 'ENOENT') return [];
    throw error;
  }

  const files = [];

  for (const entry of entries) {
    if (ignoredDirs.has(entry.name)) continue;

    const full = path.join(directory, entry.name);

    if (entry.isDirectory()) {
      files.push(...await walk(full));
    } else if (extensions.has(path.extname(entry.name))) {
      files.push(full);
    }
  }

  return files;
}

function lineNumberAt(text, index) {
  return text.slice(0, index).split(/\r?\n/).length;
}

console.log('');
console.log('BitWatt · revisión de código (caja blanca)');
console.log('Reglas: HTML sin escapar, ejecución dinámica, SQL concatenado y contraseñas en el código.');
console.log('');

const findings = [];
const files = (await Promise.all(roots.map(walk))).flat();

for (const file of files) {
  const text = await fs.readFile(file, 'utf8');
  const relative = path.relative(path.resolve(backendDir, '..'), file).replace(/\\/g, '/');
  const lines = text.split(/\r?\n/);

  for (let index = 0; index < lines.length; index += 1) {
    const line = lines[index];
    const trimmed = line.trim();

    if (!trimmed || trimmed.startsWith('//') || trimmed.startsWith('*') || trimmed.startsWith('/*')) {
      continue;
    }

    for (const rule of lineRules) {
      if (rule.test(line)) {
        findings.push({ file: relative, line: index + 1, rule: rule.name, snippet: trimmed });
      }
    }
  }

  for (const rule of contentRules) {
    if (rule.test(text)) {
      const match = text.match(rule.test);
      const index = match?.index ?? 0;
      findings.push({
        file: relative,
        line: lineNumberAt(text, index),
        rule: rule.name,
        snippet: text.slice(index, index + 100).replace(/\s+/g, ' ').trim(),
      });
    }
  }
}

if (!findings.length) {
  console.log(`Archivos revisados: ${files.length}`);
  console.log('0 hallazgos. No se encontraron patrones inseguros en el código fuente.');
  process.exitCode = 0;
} else {
  for (const finding of findings) {
    console.log(`[hallazgo] ${finding.file}:${finding.line} · ${finding.rule}`);
    console.log(`  ${finding.snippet}`);
  }

  console.log('');
  console.log(`Total: ${findings.length} hallazgo(s).`);
  process.exitCode = 1;
}
