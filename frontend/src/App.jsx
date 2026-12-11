import React, { useEffect, useState } from 'react';
import { apiGet, apiPatch, apiPost, apiPut, clearToken, getToken, setToken } from './api';

const paths = {
  bolt: <><path d="m13 2-3 8h7l-6 12 1-9H5l8-11Z" /></>,
  grid: <><rect x="3" y="3" width="7" height="7" rx="1.5" /><rect x="14" y="3" width="7" height="7" rx="1.5" /><rect x="14" y="14" width="7" height="7" rx="1.5" /><rect x="3" y="14" width="7" height="7" rx="1.5" /></>,
  bell: <><path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9" /><path d="M10 21h4" /></>,
  chart: <><path d="M3 3v18h18" /><path d="m7 14 4-4 4 4 6-7" /></>,
  clock: <><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" /></>,
  sliders: <><path d="M4 21v-7m0-4V3m8 18v-9m0-4V3m8 18v-5m0-4V3M2 14h4m4-6h4m4 8h4" /></>,
  search: <><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></>,
  chevron: <path d="m9 18 6-6-6-6" />,
  down: <path d="m7 10 5 5 5-5" />,
  arrow: <><path d="M7 17 17 7M7 7h10v10" /></>,
  arrowDown: <><path d="m7 7 10 10M17 7v10H7" /></>,
  download: <><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" /><path d="m7 10 5 5 5-5M12 15V3" /></>,
  plus: <><path d="M12 5v14M5 12h14" /></>,
  check: <path d="m5 12 4 4L19 6" />,
  close: <><path d="m18 6-12 12M6 6l12 12" /></>,
  menu: <><path d="M4 6h16M4 12h16M4 18h16" /></>,
  sun: <><circle cx="12" cy="12" r="4" /><path d="M12 2v2m0 16v2M4.93 4.93l1.42 1.42m11.3 11.3 1.42 1.42M2 12h2m16 0h2M4.93 19.07l1.42-1.42m11.3-11.3 1.42-1.42" /></>,
  leaf: <><path d="M20 4c-9 0-15 4-15 11a5 5 0 0 0 5 5c7 0 11-6 10-16Z" /><path d="M4 21c3-5 7-8 12-11" /></>,
  building: <><rect x="4" y="3" width="16" height="18" rx="2" /><path d="M9 21v-4h6v4M8 7h.01M12 7h.01M16 7h.01M8 11h.01M12 11h.01M16 11h.01" /></>,
  help: <><circle cx="12" cy="12" r="9" /><path d="M9.6 9a2.5 2.5 0 1 1 4.6 1.4c-.9 1.1-2.2 1.2-2.2 3.1m0 3h.01" /></>,
  user: <><circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" /></>,
  lock: <><rect x="4" y="10" width="16" height="11" rx="2" /><path d="M8 10V7a4 4 0 1 1 8 0v3" /></>,
  eye: <><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7Z" /><circle cx="12" cy="12" r="3" /></>,
};

function Icon({ name, size = 18, className = '' }) {
  return (
    <svg className={className} width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      {paths[name] || paths.grid}
    </svg>
  );
}

const navItems = [
  { id: 'overview', label: 'Resumen', icon: 'grid' },
  { id: 'alerts', label: 'Alertas', icon: 'bell', count: '3' },
  { id: 'history', label: 'Histórico', icon: 'chart' },
  { id: 'settings', label: 'Configuración', icon: 'sliders' },
];

const pageTitles = {
  overview: ['Resumen', 'Una vista clara de tu consumo energético.'],
  alerts: ['Centro de alertas', 'Detecta oportunidades y actúa a tiempo.'],
  history: ['Histórico de consumo', 'Explora el comportamiento energético de tu edificio.'],
  settings: ['Configuración', 'Tarifa, umbrales y zonas monitoreadas.'],
  help: ['Centro de ayuda', 'Guías y respuestas para aprovechar BitWatt.'],
};
const routes = new Set(['overview', 'alerts', 'history', 'settings', 'help', 'login', 'register']);

function getRoute() {
  const route = window.location.hash.replace(/^#\/?/, '');
  return routes.has(route) ? route : 'overview';
}

function Logo({ small = false }) {
  return (
    <div className={`brand ${small ? 'brand-small' : ''}`}>
      <span className="brand-mark"><Icon name="bolt" size={small ? 17 : 20} /></span>
      <span className="brand-name">Bit<span>Watt</span></span>
    </div>
  );
}

function Button({ children, variant = 'secondary', className = '', ...props }) {
  return <button className={`button button-${variant} ${className}`} {...props}>{children}</button>;
}

function formatNumber(value, digits = 1) {
  const parsed = Number(value);
  if (!Number.isFinite(parsed)) return '—';
  return parsed.toLocaleString('es-MX', {
    minimumFractionDigits: digits,
    maximumFractionDigits: digits,
  });
}

function formatMoney(value) {
  return `$${formatNumber(value, 2)}`;
}

function LoadingState({ label = 'Cargando datos desde MySQL…' }) {
  return (
    <div className="page-content page-enter">
      <section className="panel empty-state">
        <span className="empty-icon"><Icon name="clock" size={22} /></span>
        <strong>{label}</strong>
        <p>Conectando con la API de BitWatt.</p>
      </section>
    </div>
  );
}

function ErrorState({ error, onRetry }) {
  return (
    <div className="page-content page-enter">
      <section className="panel empty-state">
        <span className="empty-icon"><Icon name="help" size={22} /></span>
        <strong>No se pudieron cargar los datos</strong>
        <p>{error}</p>
        {onRetry && <Button variant="primary" onClick={onRetry} style={{ marginTop: 14 }}><Icon name="arrow" size={15} /> Reintentar</Button>}
      </section>
    </div>
  );
}

function gaugeArc(score) {
  const clamped = Math.max(0, Math.min(100, Number(score) || 0));
  const angle = Math.PI - (Math.PI * clamped) / 100;
  const x = 100 + 80 * Math.cos(angle);
  const y = 100 - 80 * Math.sin(angle);
  return `M20 100 A80 80 0 0 1 ${x.toFixed(2)} ${y.toFixed(2)}`;
}

function Sidebar({ page, setPage, onLogout, open, onClose, session }) {
  const user = session?.user;
  const building = session?.building;
  const items = navItems.map((item) => (
    item.id === 'alerts' && session?.stats
      ? { ...item, count: String(session.stats.pendingAlerts) }
      : item
  ));

  return (
    <>
      {open && <button className="mobile-scrim" onClick={onClose} aria-label="Cerrar menú" />}
      <aside className={`sidebar ${open ? 'sidebar-open' : ''}`}>
        <div className="sidebar-top">
          <Logo />
          <button className="icon-button mobile-close" onClick={onClose} aria-label="Cerrar menú"><Icon name="close" /></button>
        </div>
        <button className="workspace-switcher" onClick={() => setPage('settings')} aria-label="Configurar este espacio de trabajo">
          <span className="workspace-icon"><Icon name="building" size={17} /></span>
          <span className="workspace-copy"><strong>{building?.name || 'Edificio Central'}</strong><small>{building?.address || 'Campus Norte'}</small></span>
          <Icon name="down" size={15} className="workspace-chevron" />
        </button>
        <div className="nav-section-label">ESPACIO DE TRABAJO</div>
        <nav className="sidebar-nav" aria-label="Navegación principal">
          {items.map((item) => (
            <button key={item.id} className={`nav-link ${page === item.id ? 'nav-active' : ''}`} onClick={() => { setPage(item.id); onClose(); }}>
              <Icon name={item.icon} size={18} />
              <span>{item.label}</span>
              {item.count && item.count !== '0' && <span className="nav-count">{item.count}</span>}
            </button>
          ))}
        </nav>
        <div className="sidebar-bottom">
          <div className="eco-card">
            <div className="eco-card-top"><span className="eco-icon"><Icon name="leaf" size={17} /></span><span className="live-dot" /> <small>IMPACTO DEL MES</small></div>
            <strong>−128 <span>kg CO₂</span></strong>
            <p>Un pequeño cambio, un gran impacto.</p>
            <div className="eco-progress"><i /></div>
            <small className="eco-target">64% de tu meta mensual</small>
          </div>
          <button className="sidebar-help" onClick={() => { setPage('help'); onClose(); }}><Icon name="help" size={17} /><span>Centro de ayuda</span><Icon name="chevron" size={15} /></button>
          <button className="profile-button" onClick={onLogout}>
            <span className="avatar">{user?.initials || 'GB'}</span>
            <span className="profile-copy"><strong>{user?.name || 'Gadiel Bobadilla'}</strong><small>{user?.roles?.[0] || 'Administrador'}</small></span>
            <Icon name="down" size={15} />
          </button>
        </div>
      </aside>
    </>
  );
}

function Topbar({ title, onMenu, onLogout, onNotifications, session }) {
  const [menuOpen, setMenuOpen] = useState(false);
  const user = session?.user;

  return (
    <header className="topbar">
      <button className="icon-button menu-button" onClick={onMenu} aria-label="Abrir menú"><Icon name="menu" /></button>
      <div className="breadcrumb"><span>BitWatt</span><Icon name="chevron" size={14} /><strong>{title}</strong></div>
      <div className="topbar-actions">
        <div className="system-status"><span className="live-dot" /> Sistema en línea</div>
        <button className="icon-button notification-button" onClick={onNotifications} aria-label="Ver notificaciones"><Icon name="bell" /><i /></button>
        <div className="profile-menu-wrap">
          <button className="top-avatar" onClick={() => setMenuOpen(!menuOpen)} aria-label="Menú de cuenta">{user?.initials || 'GB'}</button>
          {menuOpen && <div className="profile-menu"><strong>{user?.name || 'Gadiel Bobadilla'}</strong><span>{user?.roles?.[0] || 'Administrador'}</span><button onClick={onLogout}>Cerrar sesión</button></div>}
        </div>
      </div>
    </header>
  );
}

function PageHeading({ eyebrow, title, description, children }) {
  return (
    <div className="page-heading">
      <div><div className="eyebrow">{eyebrow}</div><h1>{title}</h1><p>{description}</p></div>
      {children && <div className="heading-actions">{children}</div>}
    </div>
  );
}

function MetricCard({ label, value, unit, change, tone = 'green', icon, detail }) {
  return (
    <article className="metric-card">
      <div className="metric-top"><span>{label}</span><span className={`metric-icon ${tone}`}><Icon name={icon} size={17} /></span></div>
      <div className="metric-value">{value}{unit && <small>{unit}</small>}</div>
      <div className="metric-footer">{change && <span className={`trend ${change.startsWith('+') ? 'trend-warn' : ''}`}><Icon name={change.startsWith('+') ? 'arrow' : 'arrowDown'} size={13} />{change}</span>}<span>{detail}</span></div>
    </article>
  );
}

const demoChartValues = [32, 29, 56, 61, 34, 71, 58, 28, 63, 67, 41, 75, 63, 33, 68, 71];
const demoChartLabels = ['21 oct', '25 oct', '29 oct', '02 nov', '06 nov', '10 nov', '14 nov', '18 nov'];

function chartPath(values, maxValue, width = 480, height = 160, top = 12, bottom = 12) {
  if (!values.length) return { line: '', area: '', last: null };
  const max = Math.max(Number(maxValue) || 0, ...values.map(Number), 1);
  const points = values.map((value, index) => {
    const x = values.length === 1 ? width / 2 : (index / (values.length - 1)) * width;
    const y = top + (1 - Number(value) / max) * (height - top - bottom);
    return [x, y];
  });

  if (points.length === 1) {
    points.unshift([0, points[0][1]]);
    points.push([width, points[0][1]]);
  }

  const line = points.map(([x, y], index) => `${index ? 'L' : 'M'}${x.toFixed(1)} ${y.toFixed(1)}`).join(' ');

  return {
    line,
    area: `${line} L${width} ${height} L0 ${height} Z`,
    last: points[points.length - 1],
  };
}

function visibleChartLabels(labels, max = 8) {
  if (!labels.length) return [];
  if (labels.length <= max) return labels;
  const step = (labels.length - 1) / (max - 1);
  return Array.from({ length: max }, (_, index) => labels[Math.round(index * step)]);
}

function ConsumptionChart({ values = [], labels = [], unit = 'kWh', previous = [], compact = false, decorative = false }) {
  const series = values.length ? values.map(Number) : decorative ? demoChartValues : [];
  const xLabels = visibleChartLabels(labels.length ? labels : decorative ? demoChartLabels : []);
  const previousSeries = previous.length ? previous.map(Number) : [];
  const max = Math.max(...series, ...previousSeries, 1);
  const currentPath = chartPath(series, max);
  const previousPath = previousSeries.length ? chartPath(previousSeries, max).line : '';
  const yLabels = [1, 0.75, 0.5, 0.25, 0].map((factor) => `${formatNumber(max * factor, max < 10 ? 1 : 0)} ${unit}`);

  return (
    <div className={`chart-wrap ${compact ? 'chart-compact' : ''}`}>
      <div className="chart-y-labels">{yLabels.map((label, index) => <span key={`${label}-${index}`}>{label}</span>)}</div>
      <svg className="line-chart" viewBox="0 0 480 160" preserveAspectRatio="none" role="img" aria-label={`Gráfica de consumo en ${unit}`}>
        <defs><linearGradient id="chartFill" x1="0" x2="0" y1="0" y2="1"><stop offset="0%" stopColor="#b5f34d" stopOpacity=".17" /><stop offset="100%" stopColor="#b5f34d" stopOpacity="0" /></linearGradient></defs>
        {[12, 49, 86, 123, 159].map((y) => <line key={y} x1="0" y1={y} x2="480" y2={y} className="chart-gridline" />)}
        {currentPath.area && <path d={currentPath.area} fill="url(#chartFill)" className="chart-area" />}
        {previousPath && <path d={previousPath} className="chart-line chart-line-compare" />}
        {currentPath.line && <path d={currentPath.line} className="chart-line chart-line-current" />}
        {currentPath.last && series.length > 0 && <circle cx={currentPath.last[0]} cy={currentPath.last[1]} r="4" className="chart-point" />}
      </svg>
      <div className="chart-x-labels">{xLabels.map((label, index) => <span key={`${label}-${index}`}>{label}</span>)}</div>
    </div>
  );
}

function BarChart({ data = [] }) {
  const visible = data.slice(0, 7);

  if (!visible.length) {
    return <div className="empty-state"><span className="empty-icon"><Icon name="chart" size={22} /></span><strong>Sin lecturas agrupadas</strong><p>No hay telemetría diaria en el periodo consultado.</p></div>;
  }

  const max = Math.max(...visible.map((item) => Number(item.operational) + Number(item.nonOperational)), 1);
  const yLabels = [1, 0.75, 0.5, 0.25, 0].map((factor) => formatNumber(max * factor, max < 10 ? 1 : 0));

  return <div className="bar-chart">
    <div className="bar-y-labels">{yLabels.map((label, index) => <span key={`${label}-${index}`}>{index === 4 ? `${label} kWh` : label}</span>)}</div>
    <div className="bar-chart-body">
      <div className="bar-grid">{[0, 1, 2, 3].map((n) => <i key={n} />)}</div>
      <div className="bar-groups">{visible.map((item) => (
        <div className="bar-group" key={`${item.label}-${item.zone || ''}`}>
          <div className="bar-pair">
            <i className="bar bar-primary" style={{ '--bar-height': `${(Number(item.operational) / max) * 100}%` }} />
            <i className="bar bar-secondary" style={{ '--bar-height': `${(Number(item.nonOperational) / max) * 100}%` }} />
          </div>
          <small>{String(item.label).length > 12 ? `${String(item.label).slice(0, 12)}…` : item.label}</small>
        </div>
      ))}</div>
    </div>
  </div>;
}

const rangeDays = {
  'Últimos 30 días': 30,
  'Últimos 7 días': 7,
  'Este año': 365,
};

function Overview({ goTo, session }) {
  const [range, setRange] = useState('Últimos 30 días');
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const dateLabel = new Intl.DateTimeFormat('es-MX', { weekday: 'long', day: 'numeric', month: 'long' }).format(new Date()).toUpperCase();

  const load = async (days = rangeDays[range]) => {
    setLoading(true);
    setError('');
    try {
      setData(await apiGet(`/overview?days=${days}`));
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const changeRange = (event) => {
    const next = event.target.value;
    setRange(next);
    load(rangeDays[next] || 30);
  };

  if (loading && !data) return <LoadingState />;
  if (error && !data) return <ErrorState error={error} onRetry={() => load()} />;

  const metrics = data.metrics;
  const firstName = (session?.user?.name || 'Gadiel').split(' ')[0];
  const chartTotal = data.chart.values.reduce((total, value) => total + Number(value), 0);
  const chartPeak = Math.max(...data.chart.values, 0);
  const score = metrics.efficiency ?? 0;
  const barData = data.daily.map((item) => ({
    label: String(item.label || '').replace(/^CIR-/, ''),
    zone: item.zone,
    operational: item.operational,
    nonOperational: item.nonOperational,
  }));

  return (
    <div className="page-content page-enter">
      <PageHeading eyebrow={dateLabel} title={`Buenos días, ${firstName}`} description="Aquí tienes el resumen energético de tu edificio.">
        <Button onClick={() => goTo('history')}><Icon name="chart" size={16} /> Ver reportes</Button>
      </PageHeading>
      {error && <div className="toast-message"><Icon name="help" size={16} />{error}<button onClick={() => setError('')} aria-label="Cerrar aviso"><Icon name="close" size={15} /></button></div>}
      <div className="metric-grid">
        <MetricCard label="Consumo del periodo" value={formatNumber(metrics.consumptionKwh, 1)} unit="kWh" detail={data.period.label} icon="bolt" />
        <MetricCard label="Costo estimado" value={formatMoney(metrics.costMxn)} unit="MXN" detail={metrics.tariffName || 'tarifa configurada'} icon="chart" tone="purple" />
        <MetricCard label="Huella CO₂e" value={formatNumber(metrics.co2Kg, 1)} unit="kg" detail={`factor ${formatNumber(metrics.co2Factor, 3)} kg/kWh`} icon="leaf" tone="amber" />
        <MetricCard
          label="Eficiencia energética"
          value={metrics.efficiency == null ? '—' : formatNumber(metrics.efficiency, 1)}
          unit="/100"
          change={metrics.efficiencyDelta == null ? null : `${metrics.efficiencyDelta >= 0 ? '+' : ''}${formatNumber(metrics.efficiencyDelta, 1)} pts`}
          detail={`${metrics.efficiencyPeriod || 'Sin periodo'} · ${metrics.efficiencyLabel || 'Sin índice'}`}
          icon="arrow"
          tone="blue"
        />
      </div>
      <div className="overview-grid">
        <section className="panel consumption-panel">
          <div className="panel-heading">
            <div><h2>Consumo energético</h2><p>Telemetría agregada del periodo disponible en MySQL</p></div>
            <select className="select-control" value={range} onChange={changeRange} aria-label="Periodo del gráfico"><option>Últimos 30 días</option><option>Últimos 7 días</option><option>Este año</option></select>
          </div>
          <div className="chart-legend">
            <span><i className="legend-dot green-dot" /> {data.chart.unit === 'kW' ? 'Potencia' : 'Consumo'} <strong>{formatNumber(chartTotal, 1)} {data.chart.unit}</strong></span>
            <span><i className="legend-dot dashed-dot" /> Pico <strong>{formatNumber(chartPeak, 1)} {data.chart.unit}</strong></span>
          </div>
          {data.chart.values.length
            ? <ConsumptionChart values={data.chart.values} labels={data.chart.labels} unit={data.chart.unit} />
            : <div className="empty-state"><span className="empty-icon"><Icon name="chart" size={22} /></span><strong>Sin telemetría en el periodo</strong><p>La base no tiene lecturas para estas fechas.</p></div>}
          <div className="chart-summary"><span><i className="legend-dot green-dot" /> Datos de {data.period.dataThrough ? data.period.dataThrough.slice(0, 10) : 'MySQL'}</span><strong><Icon name="arrow" size={13} /> {formatNumber(chartTotal, 1)} {data.chart.unit} <small>en el periodo</small></strong></div>
        </section>
        <section className="panel efficiency-panel">
          <div className="panel-heading"><div><h2>Eficiencia energética</h2><p>Índice de eficiencia del edificio</p></div><button className="icon-button subtle-button" onClick={() => goTo('help')} aria-label="Más información sobre eficiencia"><Icon name="help" size={17} /></button></div>
          <div className="efficiency-gauge">
            <svg viewBox="0 0 200 116" aria-hidden="true"><path className="gauge-track" d="M20 100 A80 80 0 0 1 180 100" /><path className="gauge-value" d={gaugeArc(score)} /></svg>
            <div className="gauge-copy"><strong>{formatNumber(score, 1)}<span>/100</span></strong><small>{metrics.efficiencyLabel || 'Sin índice'}</small></div>
          </div>
          <div className="efficiency-scale"><span>Necesita atención</span><span>Excelente</span></div>
          <div className="efficiency-foot"><span className="scale-indicator" /> <span>{metrics.efficiencyDelta == null ? 'Sin periodo anterior para comparar' : <>Variación de <strong>{metrics.efficiencyDelta >= 0 ? '+' : ''}{formatNumber(metrics.efficiencyDelta, 1)} puntos</strong> vs. {metrics.previousEfficiencyPeriod}</>}</span><Icon name="arrow" size={14} /></div>
        </section>
      </div>
      <div className="overview-grid bottom-grid">
        <section className="panel daily-panel">
          <div className="panel-heading"><div><h2>Consumo por circuito</h2><p>Energía operativa y fuera de horario · {data.period.label}</p></div><button className="text-button" onClick={() => goTo('history')}>Ver histórico <Icon name="chevron" size={14} /></button></div>
          <div className="bar-legend"><span><i className="legend-dot blue-dot" /> Horario operativo</span><span><i className="legend-dot orange-dot" /> Fuera de horario</span></div>
          <BarChart data={barData} />
        </section>
        <section className="panel alerts-preview">
          <div className="panel-heading"><div><h2>Alertas recientes</h2><p>Lo que necesita tu atención</p></div><button className="icon-button subtle-button" onClick={() => goTo('alerts')} aria-label="Ver todas las alertas"><Icon name="chevron" /></button></div>
          {data.alerts.length
            ? data.alerts.slice(0, 3).map((alert) => <AlertRow key={alert.id} level={alert.level} title={alert.title} place={alert.place} time={alert.time} resolved={alert.resolved} />)
            : <div className="empty-state"><span className="empty-icon"><Icon name="check" size={22} /></span><strong>Todo en orden</strong><p>No hay alertas registradas.</p></div>}
          <button className="all-alerts-button" onClick={() => goTo('alerts')}>Ver todas las alertas <Icon name="chevron" size={14} /></button>
        </section>
      </div>
      <footer className="page-footer"><span>Última actualización: {data.updatedAtLabel}</span><span><i className="live-dot" /> Datos sincronizados desde MySQL · {metrics.circuits} circuitos</span></footer>
    </div>
  );
}

function AlertRow({ level, title, place, time, onResolve, resolved = false }) {
  return (
    <div className={`alert-row alert-${level} ${resolved ? 'alert-resolved' : ''}`}>
      <span className="alert-symbol">{resolved ? <Icon name="check" size={16} /> : <Icon name={level === 'critical' ? 'bolt' : level === 'warning' ? 'chart' : 'check'} size={16} />}</span>
      <div className="alert-copy"><strong>{title}</strong><span>{place}</span></div>
      <span className="alert-time">{resolved ? 'Resuelta' : time}</span>
      {onResolve && !resolved && <button className="resolve-button" onClick={onResolve} title="Marcar como resuelta" aria-label={`Resolver: ${title}`}><Icon name="check" size={15} /></button>}
    </div>
  );
}

function AlertsPage({ onDataChanged }) {
  const [alerts, setAlerts] = useState([]);
  const [filter, setFilter] = useState('Todas');
  const [status, setStatus] = useState('Pendientes');
  const [query, setQuery] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [busy, setBusy] = useState(false);

  const load = async () => {
    setLoading(true);
    setError('');
    try {
      const payload = await apiGet('/alerts');
      setAlerts(payload.alerts || []);
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const normalizedQuery = query.trim().toLowerCase();
  const filtered = alerts.filter((alert) =>
    (filter === 'Todas' || alert.level === filter) &&
    (status === 'Todas' || (status === 'Pendientes' ? !alert.resolved : alert.resolved)) &&
    (!normalizedQuery || `${alert.title} ${alert.place} ${alert.description}`.toLowerCase().includes(normalizedQuery)),
  );

  const pendingCount = alerts.filter((alert) => !alert.resolved).length;
  const stats = {
    critical: alerts.filter((alert) => alert.level === 'critical' && !alert.resolved).length,
    warning: alerts.filter((alert) => alert.level === 'warning' && !alert.resolved).length,
    info: alerts.filter((alert) => alert.level === 'info' && !alert.resolved).length,
  };

  const resolve = async (id) => {
    setBusy(true);
    setError('');
    try {
      await apiPatch(`/alerts/${id}`, { status: 'resuelta' });
      setNotice('Alerta marcada como resuelta en MySQL.');
      await load();
      onDataChanged?.();
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const resolveAll = async () => {
    setBusy(true);
    setError('');
    try {
      const result = await apiPost('/alerts/resolve-all');
      setNotice(result.message || 'Alertas resueltas.');
      await load();
      onDataChanged?.();
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  if (loading && !alerts.length) return <LoadingState />;
  if (error && !alerts.length) return <ErrorState error={error} onRetry={load} />;

  return (
    <div className="page-content page-enter">
      <PageHeading eyebrow="MONITOREO EN TIEMPO REAL" title="Centro de alertas" description="Revisa eventos y mantén el consumo bajo control.">
        <Button onClick={resolveAll} disabled={busy || pendingCount === 0}><Icon name="check" size={16} /> {busy ? 'Procesando…' : 'Resolver todas'}</Button>
      </PageHeading>
      {notice && <div className="toast-message"><Icon name="check" size={16} />{notice}<button onClick={() => setNotice('')} aria-label="Cerrar aviso"><Icon name="close" size={15} /></button></div>}
      {error && <div className="toast-message"><Icon name="help" size={16} />{error}<button onClick={() => setError('')} aria-label="Cerrar aviso"><Icon name="close" size={15} /></button></div>}
      <div className="alert-stats">
        <div className="alert-stat-card"><span className="stat-icon critical-icon"><Icon name="bolt" /></span><div><small>CRÍTICAS</small><strong>{stats.critical.toString().padStart(2, '0')}</strong></div></div>
        <div className="alert-stat-card"><span className="stat-icon warning-icon"><Icon name="bell" /></span><div><small>ADVERTENCIAS</small><strong>{stats.warning.toString().padStart(2, '0')}</strong></div></div>
        <div className="alert-stat-card"><span className="stat-icon info-icon"><Icon name="check" /></span><div><small>INFORMATIVAS</small><strong>{stats.info.toString().padStart(2, '0')}</strong></div></div>
        <div className="alert-stat-card"><span className="stat-icon total-icon"><Icon name="grid" /></span><div><small>PENDIENTES</small><strong>{pendingCount.toString().padStart(2, '0')}</strong></div></div>
      </div>
      <section className="panel alerts-list-panel">
        <div className="list-toolbar">
          <div className="filter-tabs">{['Pendientes', 'Todas', 'Resueltas'].map((value) => <button key={value} className={status === value ? 'filter-active' : ''} onClick={() => setStatus(value)}>{value}{value === 'Pendientes' && <span>{pendingCount}</span>}</button>)}</div>
          <div className="toolbar-right"><label className="search-field"><Icon name="search" size={16} /><input placeholder="Buscar alerta..." aria-label="Buscar alerta" value={query} onChange={(e) => setQuery(e.target.value)} /></label><select className="select-control" value={filter} onChange={(e) => setFilter(e.target.value)} aria-label="Filtrar por prioridad"><option>Todas</option><option value="critical">Críticas</option><option value="warning">Advertencias</option><option value="info">Informativas</option></select></div>
        </div>
        <div className="alert-list">{filtered.length ? filtered.map((alert) => <div className="full-alert" key={alert.id}><AlertRow {...alert} onResolve={busy ? undefined : () => resolve(alert.id)} /><p>{alert.description}</p></div>) : <div className="empty-state"><span className="empty-icon"><Icon name="check" size={22} /></span><strong>Todo en orden</strong><p>No hay alertas en esta categoría.</p></div>}</div>
      </section>
      <footer className="page-footer"><span>Mostrando {filtered.length} de {alerts.length} eventos</span><span><i className="live-dot" /> Datos de alertas_anomalias · MySQL</span></footer>
    </div>
  );
}

const historyRanges = [
  ['7', '7 días'],
  ['30', '30 días'],
  ['90', '90 días'],
  ['365', 'Este año'],
];

function HistoryPage() {
  const [range, setRange] = useState('30');
  const [view, setView] = useState('Consumo');
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [dateRange, setDateRange] = useState({ from: '', to: '' });
  const [draftDateRange, setDraftDateRange] = useState({ from: '', to: '' });
  const [datePickerOpen, setDatePickerOpen] = useState(false);

  const load = async ({ range: nextRange, from, to } = {}) => {
    setLoading(true);
    setError('');
    try {
      const search = new URLSearchParams();
      if (from && to) {
        search.set('from', from);
        search.set('to', to);
      } else {
        search.set('range', nextRange || range);
      }
      const payload = await apiGet(`/history?${search.toString()}`);
      setData(payload);
      setDateRange({ from: payload.period.from, to: payload.period.to });
      setDraftDateRange({ from: payload.period.from, to: payload.period.to });
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load({ range: '30' });
  }, []);

  const flash = (message) => {
    setNotice(message);
    window.setTimeout(() => setNotice(''), 3500);
  };

  const changeRange = (event) => {
    const next = event.target.value;
    setRange(next);
    load({ range: next });
  };

  const applyDates = (event) => {
    event.preventDefault();
    setDatePickerOpen(false);
    if (!draftDateRange.from || !draftDateRange.to) return;
    load({ from: draftDateRange.from, to: draftDateRange.to });
  };

  const formatDate = (date) => {
    if (!date) return '—';
    return new Intl.DateTimeFormat('es-MX', { day: '2-digit', month: 'short' }).format(new Date(`${String(date).slice(0, 10)}T12:00:00`));
  };

  if (loading && !data) return <LoadingState label="Cargando histórico desde MySQL…" />;
  if (error && !data) return <ErrorState error={error} onRetry={() => load({ range })} />;

  const summary = data.summary;
  const rate = summary.rate || 0;
  const emissionFactor = summary.emissionFactor || 0;
  const multiplier = view === 'Costo' ? rate : view === 'CO₂e' ? emissionFactor : 1;
  const chartValues = data.series.values.map((value) => Number((Number(value) * multiplier).toFixed(2)));
  const chartUnit = view === 'Costo' ? 'MXN' : view === 'CO₂e' ? 'kg' : data.series.unit;
  const total = view === 'Consumo' ? summary.consumptionKwh : view === 'Costo' ? summary.costMxn : summary.co2Kg;
  const totalUnit = view === 'Consumo' ? 'kWh' : view === 'Costo' ? 'MXN' : 'kg CO₂e';
  const hasRows = data.rows.length > 0;

  const downloadCsv = () => {
    if (!hasRows) {
      flash('No hay lecturas para exportar en este periodo.');
      return;
    }
    const lines = [
      ['Fecha', 'Circuito', 'Zona', 'Consumo (kWh)', 'Costo (MXN)', 'CO2e (kg)', 'Vs promedio (%)'],
      ...data.rows.map((row) => [
        row.date,
        row.code,
        row.zone,
        row.kwh,
        row.costMxn,
        row.co2Kg,
        row.vsAveragePct ?? '',
      ]),
    ];
    const csv = lines
      .map((line) => line.map((cell) => `"${String(cell).replace(/"/g, '""')}"`).join(','))
      .join('\r\n');
    const link = document.createElement('a');
    const url = URL.createObjectURL(new Blob([`\uFEFF${csv}`], { type: 'text/csv;charset=utf-8' }));
    link.href = url;
    link.download = `bitwatt-historico-${data.period.from}_${data.period.to}.csv`;
    link.click();
    window.setTimeout(() => URL.revokeObjectURL(url), 1000);
    flash(`Reporte generado con ${data.rows.length} lecturas de MySQL.`);
  };

  return (
    <div className="page-content page-enter">
      <PageHeading eyebrow="ANÁLISIS DE DATOS" title="Histórico de consumo" description="Entiende tus tendencias y compara periodos.">
        <Button onClick={downloadCsv}><Icon name="download" size={16} /> Exportar CSV</Button>
        <Button variant="primary" onClick={downloadCsv}><Icon name="plus" size={17} /> Crear reporte</Button>
      </PageHeading>
      {notice && <div className="toast-message"><Icon name="check" size={16} />{notice}<button onClick={() => setNotice('')} aria-label="Cerrar"><Icon name="close" size={15} /></button></div>}
      {error && <div className="toast-message"><Icon name="help" size={16} />{error}<button onClick={() => setError('')} aria-label="Cerrar aviso"><Icon name="close" size={15} /></button></div>}
      <section className="panel history-panel">
        <div className="history-toolbar">
          <div className="segmented-control">{['Consumo', 'Costo', 'CO₂e'].map((item) => <button key={item} className={view === item ? 'segment-active' : ''} onClick={() => setView(item)}>{item}</button>)}</div>
          <div className="toolbar-right">
            <select className="select-control" value={range} onChange={changeRange} aria-label="Periodo del histórico">{historyRanges.map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select>
            <div className="date-picker-wrap">
              <button className="date-button" onClick={() => { setDraftDateRange(dateRange); setDatePickerOpen((open) => !open); }} aria-expanded={datePickerOpen}><Icon name="clock" size={15} /> {formatDate(dateRange.from)} — {formatDate(dateRange.to)} <Icon name="down" size={14} /></button>
              {datePickerOpen && <form className="date-picker-popover" onSubmit={applyDates}>
                <label>Desde<input type="date" value={draftDateRange.from} max={draftDateRange.to || data.available.to} onChange={(event) => setDraftDateRange((current) => ({ ...current, from: event.target.value }))} required /></label>
                <label>Hasta<input type="date" value={draftDateRange.to} min={draftDateRange.from || data.available.from} max={data.available.to} onChange={(event) => setDraftDateRange((current) => ({ ...current, to: event.target.value }))} required /></label>
                <Button type="submit" variant="primary">Aplicar fechas</Button>
              </form>}
            </div>
          </div>
        </div>
        <div className="history-highlight">
          <div>
            <span className="eyebrow">TOTAL DEL PERIODO · {data.period.label.toUpperCase()}</span>
            <strong>{formatNumber(total, view === 'Costo' ? 2 : 1)} <small>{totalUnit}</small></strong>
          </div>
          <span className="history-change">
            {summary.changePct == null
              ? <><Icon name="grid" size={14} /> {summary.circuits} circuitos <small>con lecturas</small></>
              : <><Icon name={summary.changePct >= 0 ? 'arrow' : 'arrowDown'} size={14} /> {formatNumber(Math.abs(summary.changePct), 1)}% <small>IEE vs. periodo anterior</small></>}
          </span>
        </div>
        {chartValues.length
          ? <ConsumptionChart values={chartValues} labels={data.series.labels} unit={chartUnit} />
          : <div className="empty-state"><span className="empty-icon"><Icon name="chart" size={22} /></span><strong>Sin telemetría en el periodo</strong><p>La base de datos no tiene lecturas para estas fechas.</p></div>}
        <div className="chart-legend history-legend">
          <span><i className="legend-dot green-dot" /> {view} del periodo</span>
          <span><i className="legend-dot dashed-dot" /> Datos hasta {formatDate(data.period.dataThrough)}</span>
        </div>
      </section>
      <section className="panel readings-panel">
        <div className="panel-heading">
          <div><h2>Detalle diario</h2><p>Lecturas agrupadas por día y circuito · {data.period.label}</p></div>
          <button className="text-button" onClick={downloadCsv}>Descargar CSV <Icon name="download" size={15} /></button>
        </div>
        <div className="table-scroll">
          <table>
            <thead><tr><th>FECHA</th><th>CONSUMO</th><th>COSTO ESTIMADO</th><th>HUELLA CO₂e</th><th>VS. PROMEDIO</th></tr></thead>
            <tbody>
              {hasRows ? data.rows.map((row) => (
                <tr key={`${row.date}-${row.code}`}>
                  <td>{row.dateLabel} <small>{row.code}</small></td>
                  <td>{formatNumber(row.kwh, 2)} kWh</td>
                  <td>{formatMoney(row.costMxn)} MXN</td>
                  <td>{formatNumber(row.co2Kg, 3)} kg</td>
                  <td className={row.vsAveragePct == null ? '' : row.vsAveragePct >= 0 ? 'table-up' : 'table-down'}>
                    {row.vsAveragePct == null
                      ? '—'
                      : <><Icon name={row.vsAveragePct >= 0 ? 'arrow' : 'arrowDown'} size={13} />{row.vsAveragePct >= 0 ? '+' : ''}{formatNumber(row.vsAveragePct, 1)}%</>}
                  </td>
                </tr>
              )) : (
                <tr><td colSpan="5">Sin lecturas registradas en el periodo seleccionado.</td></tr>
              )}
            </tbody>
          </table>
        </div>
      </section>
      <footer className="page-footer">
        <span>{hasRows ? `${data.rows.length} lecturas · ${summary.circuits} circuitos · ${summary.tariffName || 'tarifa configurada'}` : 'Sin lecturas en el periodo'}</span>
        <span>Datos de MySQL · {formatDate(data.period.from)} — {formatDate(data.period.to)}</span>
      </footer>
    </div>
  );
}

const circuitToggleKey = 'bitwatt-monitoring-circuits';

function readCircuitToggles() {
  try {
    const stored = window.localStorage.getItem(circuitToggleKey);
    const parsed = stored ? JSON.parse(stored) : {};
    return parsed && typeof parsed === 'object' && !Array.isArray(parsed) ? parsed : {};
  } catch {
    return {};
  }
}

function SettingsPage() {
  const [config, setConfig] = useState(null);
  const [meta, setMeta] = useState(null);
  const [toggles, setToggles] = useState(readCircuitToggles);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [saving, setSaving] = useState(false);

  const applyPayload = (payload) => {
    setMeta(payload);
    setConfig({
      rate: String(payload.values.rate ?? ''),
      emissionFactor: String(payload.values.emissionFactor ?? ''),
      openingHour: String(payload.values.openingHour ?? ''),
      closingHour: String(payload.values.closingHour ?? ''),
      maxDemand: String(payload.values.maxDemand ?? ''),
      afterHoursPeak: String(payload.values.afterHoursPeak ?? ''),
      standbyLimit: String(payload.values.standbyLimit ?? ''),
    });
  };

  const load = async () => {
    setLoading(true);
    setError('');
    try {
      applyPayload(await apiGet('/settings'));
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  useEffect(() => {
    try {
      window.localStorage.setItem(circuitToggleKey, JSON.stringify(toggles));
    } catch {
      /* el estado de los interruptores es solo visual */
    }
  }, [toggles]);

  const update = (key) => (event) => setConfig((current) => ({ ...current, [key]: event.target.value }));

  const toggleCircuit = (id) => setToggles((current) => {
    const enabled = current[id] !== false;
    return { ...current, [id]: !enabled };
  });

  const save = async () => {
    setSaving(true);
    setError('');
    setNotice('');
    try {
      const payload = await apiPut('/settings', config);
      applyPayload(payload);
      setNotice(payload.message || 'Configuración guardada en MySQL.');
    } catch (err) {
      setError(err.message);
    } finally {
      setSaving(false);
    }
  };

  if (loading && !config) return <LoadingState label="Cargando configuración desde MySQL…" />;
  if (error && !config) return <ErrorState error={error} onRetry={load} />;

  const field = (label, key, unit, description, { readOnly = false } = {}) => (
    <label className="reference-field">
      <span>{label}</span>
      <div className="reference-input">
        <input type="number" min="0" step="any" value={config[key]} onChange={update(key)} readOnly={readOnly} aria-readonly={readOnly} />
        <small>{unit}</small>
      </div>
      <small className="field-description">{description}</small>
    </label>
  );

  const enabledCount = meta.circuits.filter((circuit) => toggles[circuit.id] !== false).length;

  return (
    <div className="page-content page-enter settings-reference">
      <div className="settings-reference-top">
        <PageHeading eyebrow="PREFERENCIAS" title="Configuración" description="Tarifa, umbrales y zonas monitoreadas desde MySQL." />
        {notice && <div className="settings-save-status" role="status"><Icon name="check" size={14} />{notice}<button onClick={() => setNotice('')} aria-label="Cerrar aviso"><Icon name="close" size={14} /></button></div>}
      </div>
      {error && <div className="toast-message"><Icon name="help" size={16} />{error}<button onClick={() => setError('')} aria-label="Cerrar aviso"><Icon name="close" size={15} /></button></div>}
      <div className="settings-reference-top-grid">
        <section className="panel reference-panel">
          <div className="reference-panel-heading">
            <h2>Tarifa y factor de emisión</h2>
            <p>{meta.tariff?.name || 'Tarifa activa'}{meta.factor?.year ? ` · factor ${meta.factor.year}` : ''}</p>
          </div>
          <div className="reference-fields two-fields">
            {field('Tarifa eléctrica', 'rate', 'MXN/kWh', 'Precio promedio por kWh; se aplica a base, intermedio y punta.')}
            {field('Factor de emisión', 'emissionFactor', 'kg CO₂e/kWh', meta.factor?.source || 'Factor del Sistema Eléctrico Nacional.')}
          </div>
        </section>
        <section className="panel reference-panel">
          <div className="reference-panel-heading"><h2>Horario operativo</h2><p>Fuera de este horario cualquier consumo se considera atípico</p></div>
          <div className="reference-fields two-fields">
            {field('Hora de apertura', 'openingHour', 'h', 'Hora de inicio de actividades (lunes a viernes).')}
            {field('Hora de cierre', 'closingHour', 'h', 'Hora en que el edificio queda sin ocupantes.')}
          </div>
        </section>
      </div>
      <section className="panel reference-panel">
        <div className="reference-panel-heading"><h2>Umbrales de alerta</h2><p>Las alertas automáticas se generan cuando se superan estos valores</p></div>
        <div className="reference-fields three-fields">
          {field('Demanda máxima', 'maxDemand', 'kW', 'Calculada con voltaje × amperaje de los circuitos; solo lectura.', { readOnly: true })}
          {field('Pico fuera de horario', 'afterHoursPeak', 'W por circuito', 'Consumo nocturno o en fin de semana que indica equipos encendidos.')}
          {field('Límite de espera (standby)', 'standbyLimit', 'W por circuito', 'Carga base sostenida que delata vampirismo energético.')}
        </div>
      </section>
      <section className="panel reference-panel zones-panel">
        <div className="reference-panel-heading">
          <h2>Circuitos y zonas monitoreadas</h2>
          <p>{meta.circuits.length} circuitos en MySQL · {enabledCount} activos en esta vista{meta.building?.name ? ` · ${meta.building.name}` : ''}</p>
        </div>
        <div className="zones-list">
          {meta.circuits.map((circuit) => {
            const enabled = toggles[circuit.id] !== false;
            return (
              <div className="zone-row" key={circuit.id}>
                <span className="zone-copy">
                  <strong>{circuit.zone || circuit.building || 'Zona sin nombre'} <small>{circuit.code}</small></strong>
                  <span>{[circuit.building, circuit.floor, circuit.sensorModel].filter(Boolean).join(' · ') || 'Sin detalle registrado'}</span>
                </span>
                <button className={`zone-switch ${enabled ? 'zone-switch-on' : ''}`} onClick={() => toggleCircuit(circuit.id)} aria-label={`${enabled ? 'Desactivar' : 'Activar'} ${circuit.code}`} aria-pressed={enabled}><i /></button>
              </div>
            );
          })}
        </div>
      </section>
      <div className="settings-reference-actions" style={{ gap: 8 }}>
        <Button onClick={load} disabled={saving}><Icon name="clock" size={15} /> Descartar cambios</Button>
        <Button variant="primary" onClick={save} disabled={saving}><Icon name="check" size={15} /> {saving ? 'Guardando…' : 'Guardar en MySQL'}</Button>
      </div>
    </div>
  );
}

function HelpPage({ goTo }) {
  const [query, setQuery] = useState('');
  const helpTopics = [
    { title: '¿Cómo interpreto el consumo actual?', text: 'El resumen compara el consumo acumulado del periodo con el periodo anterior. Usa el Histórico para cambiar la escala y exportar las lecturas.' },
    { title: '¿Qué hago cuando recibo una alerta?', text: 'Abre el Centro de alertas, revisa el circuito y la descripción del evento. Al terminar la revisión, márcala como resuelta para mantener la lista al día.' },
    { title: '¿Cómo configuro tarifas y umbrales?', text: 'En Configuración puedes actualizar la tarifa eléctrica, el factor de emisión, el horario operativo y los límites que generan alertas.' },
    { title: '¿Cómo administro los circuitos?', text: 'Activa o pausa cada zona en Configuración. El estado se guarda en este navegador y puedes restaurar los valores predeterminados cuando quieras.' },
  ];
  const topics = helpTopics.filter(({ title, text }) => `${title} ${text}`.toLowerCase().includes(query.trim().toLowerCase()));
  return (
    <div className="page-content page-enter">
      <PageHeading eyebrow="ASISTENCIA BITWATT" title="Centro de ayuda" description="Encuentra respuestas rápidas sobre monitoreo, alertas y configuración." />
      <section className="panel help-intro">
        <span className="help-intro-icon"><Icon name="help" size={22} /></span>
        <div><h2>¿En qué podemos ayudarte?</h2><p>Consulta las guías o visita directamente el apartado que necesitas.</p></div>
        <label className="search-field help-search"><Icon name="search" size={16} /><input placeholder="Buscar en la ayuda..." aria-label="Buscar en la ayuda" value={query} onChange={(event) => setQuery(event.target.value)} /></label>
      </section>
      <section className="help-links" aria-label="Accesos rápidos">
        <button className="panel help-link-card" onClick={() => goTo('overview')}><Icon name="grid" /><span><strong>Resumen</strong><small>Consumo y eficiencia del edificio</small></span><Icon name="chevron" size={16} /></button>
        <button className="panel help-link-card" onClick={() => goTo('history')}><Icon name="chart" /><span><strong>Histórico</strong><small>Revisa y exporta tus lecturas</small></span><Icon name="chevron" size={16} /></button>
        <button className="panel help-link-card" onClick={() => goTo('alerts')}><Icon name="bell" /><span><strong>Alertas</strong><small>Revisa eventos y resuélvelos</small></span><Icon name="chevron" size={16} /></button>
        <button className="panel help-link-card" onClick={() => goTo('settings')}><Icon name="sliders" /><span><strong>Configuración</strong><small>Tarifas, horarios y circuitos</small></span><Icon name="chevron" size={16} /></button>
      </section>
      <section className="panel help-faq">
        <div className="panel-heading"><div><h2>Preguntas frecuentes</h2><p>Guías rápidas para las tareas más comunes.</p></div></div>
        <div className="help-faq-list">{topics.length ? topics.map(({ title, text }) => <details key={title}><summary>{title}<Icon name="down" size={16} /></summary><p>{text}</p></details>) : <div className="help-empty">No encontramos artículos para “{query}”. Prueba con otra búsqueda.</div>}</div>
      </section>
      <section className="help-contact"><span><strong>¿Necesitas más ayuda?</strong><small>Escríbenos y el equipo de BitWatt te orientará.</small></span><a className="button" href="mailto:soporte@bitwatt.mx?subject=Ayuda%20con%20BitWatt"><Icon name="help" size={15} /> Contactar soporte</a></section>
    </div>
  );
}

function AuthPage({ onAuthenticated, onSwitch }) {
  const [showPassword, setShowPassword] = useState(false);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const submit = async (event) => {
    event.preventDefault();
    setError('');
    setLoading(true);

    try {
      const payload = await apiPost('/login', { email, password });
      onAuthenticated(payload);
    } catch (requestError) {
      setError(requestError.message || 'No se pudo iniciar sesión.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <main className="auth-page page-enter">
      <div className="auth-main">
        <div className="auth-header"><Logo /><span>¿Necesitas ayuda? <a href="mailto:soporte@bitwatt.mx">Contáctanos</a></span></div>
        <div className="auth-content">
          <div className="auth-mark"><Icon name="bolt" size={19} /></div>
          <div className="eyebrow">QUÉ BUENO TENERTE DE VUELTA</div>
          <h1>Monitorea tu energía.<br /><span>Impulsa el cambio.</span></h1>
          <p className="auth-description">Inicia sesión para continuar con la gestión energética de tu edificio.</p>
          <form className="auth-form" onSubmit={submit}>
            <label className="field-label">Correo electrónico<div className="auth-input"><Icon name="user" size={17} /><input type="email" placeholder="tu@empresa.com" value={email} onChange={(e) => setEmail(e.target.value)} autoComplete="email" required disabled={loading} /></div></label>
            <label className="field-label">Contraseña<div className="auth-input"><Icon name="lock" size={17} /><input type={showPassword ? 'text' : 'password'} placeholder="Ingresa tu contraseña" value={password} onChange={(e) => setPassword(e.target.value)} autoComplete="current-password" required disabled={loading} /><button type="button" className="show-password" onClick={() => setShowPassword(!showPassword)} aria-label={showPassword ? 'Ocultar contraseña' : 'Mostrar contraseña'}><Icon name="eye" size={17} /></button></div></label>
            {error && <div className="auth-alert" role="alert">{error}</div>}
            <div className="auth-options"><label className="checkbox-label"><input type="checkbox" /> <span>Recordarme</span></label><a href="mailto:soporte@bitwatt.mx?subject=Recuperar%20contrase%C3%B1a">¿Olvidaste tu contraseña?</a></div>
            <Button type="submit" variant="primary" className="auth-submit" disabled={loading}>{loading ? 'Verificando…' : <>Iniciar sesión <Icon name="chevron" size={16} /></>}</Button>
          </form>
          <div className="auth-switch">¿Aún no tienes una cuenta? <button onClick={() => onSwitch('register')}>Crear cuenta <Icon name="chevron" size={14} /></button></div>
        </div>
        <div className="auth-footer"><span>© 2026 BitWatt GridSense</span><span><Icon name="lock" size={13} /> Conexión segura y cifrada</span></div>
      </div>
      <div className="auth-aside">
        <div className="auth-orbit orbit-one" /><div className="auth-orbit orbit-two" />
        <span className="aside-glow" />
        <div className="aside-content">
          <div className="aside-kicker"><span className="live-dot" /> ENERGÍA CONSCIENTE, FUTURO SOSTENIBLE</div>
          <h2>Cada kilowatt<br />cuenta<span>.</span></h2>
          <p>Transforma los datos de tu edificio en decisiones que hacen la diferencia.</p>
          <div className="aside-graph">
            <div className="aside-graph-head"><span>Consumo optimizado</span><strong>−18.6% <Icon name="arrowDown" size={15} /></strong></div>
            <ConsumptionChart compact decorative />
          </div>
          <div className="aside-foot"><span><Icon name="leaf" size={16} /> Monitoreo inteligente</span><span><Icon name="building" size={16} /> Edificios sostenibles</span></div>
        </div>
        <div className="aside-footer">ODS 7 · Energía asequible y no contaminante</div>
      </div>
    </main>
  );
}

function RegisterPage({ onAuthenticated, onSwitch }) {
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const submit = async (event) => {
    event.preventDefault();
    setError('');
    setLoading(true);

    try {
      const payload = await apiPost('/register', { name, email, password });
      onAuthenticated(payload);
    } catch (requestError) {
      setError(requestError.message || 'No se pudo crear la cuenta.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <main className="auth-page page-enter">
      <div className="auth-main">
        <div className="auth-header"><Logo /><span>¿Ya tienes una cuenta? <button onClick={() => onSwitch('login')}>Inicia sesión</button></span></div>
        <div className="auth-content register-content">
          <div className="auth-mark"><Icon name="bolt" size={19} /></div>
          <div className="eyebrow">EMPIEZA A AHORRAR ENERGÍA</div>
          <h1>Tu edificio más<br /><span>inteligente.</span></h1>
          <p className="auth-description">Crea tu espacio de trabajo y descubre lo que pasa con tu energía.</p>
          <form className="auth-form" onSubmit={submit}>
            <label className="field-label">Nombre completo<div className="auth-input"><Icon name="user" size={17} /><input placeholder="Tu nombre" value={name} onChange={(e) => setName(e.target.value)} autoComplete="name" minLength="2" maxLength="150" required disabled={loading} /></div></label>
            <label className="field-label">Correo electrónico<div className="auth-input"><Icon name="user" size={17} /><input type="email" placeholder="tu@empresa.com" value={email} onChange={(e) => setEmail(e.target.value)} autoComplete="email" required disabled={loading} /></div></label>
            <label className="field-label">Contraseña<div className="auth-input"><Icon name="lock" size={17} /><input type="password" placeholder="Mínimo 8 caracteres" value={password} onChange={(e) => setPassword(e.target.value)} autoComplete="new-password" minLength="8" maxLength="128" required disabled={loading} /></div></label>
            {error && <div className="auth-alert" role="alert">{error}</div>}
            <label className="checkbox-label terms-label"><input type="checkbox" required disabled={loading} /> <span>Acepto los <a href="#terminos">términos de servicio</a> y la <a href="#privacidad">política de privacidad</a>.</span></label>
            <Button type="submit" variant="primary" className="auth-submit" disabled={loading}>{loading ? 'Creando cuenta…' : <>Crear mi cuenta <Icon name="chevron" size={16} /></>}</Button>
          </form>
          <div className="auth-switch">¿Ya eres parte de BitWatt? <button onClick={() => onSwitch('login')}>Iniciar sesión <Icon name="chevron" size={14} /></button></div>
        </div>
        <div className="auth-footer"><span>© 2026 BitWatt GridSense</span><span><Icon name="lock" size={13} /> Conexión segura y cifrada</span></div>
      </div>
      <div className="auth-aside">
        <div className="auth-orbit orbit-one" /><div className="auth-orbit orbit-two" /><span className="aside-glow" />
        <div className="aside-content">
          <div className="aside-kicker"><span className="live-dot" /> ENERGÍA CONSCIENTE, FUTURO SOSTENIBLE</div>
          <h2>El cambio<br />empieza <span>hoy.</span></h2>
          <p>Únete a los edificios que están construyendo un futuro más eficiente.</p>
          <div className="signup-benefits"><div><span className="benefit-icon"><Icon name="chart" /></span><span><strong>Visibilidad en tiempo real</strong><small>Entiende cada consumo, cada día.</small></span></div><div><span className="benefit-icon"><Icon name="leaf" /></span><span><strong>Impacto medible</strong><small>Conoce tu ahorro y huella de carbono.</small></span></div><div><span className="benefit-icon"><Icon name="bell" /></span><span><strong>Alertas inteligentes</strong><small>Actúa antes de que el consumo crezca.</small></span></div></div>
          <div className="aside-quote">“Lo que se mide, se puede mejorar.”<small>— Principio de eficiencia energética</small></div>
        </div><div className="aside-footer">ODS 7 · Energía asequible y no contaminante</div>
      </div>
    </main>
  );
}

function SessionLoading() {
  return (
    <main className="auth-page page-enter">
      <div className="auth-main">
        <div className="auth-header"><Logo /></div>
        <div className="auth-content auth-loading">
          <div className="auth-mark"><Icon name="lock" size={19} /></div>
          <div className="eyebrow">CONEXIÓN SEGURA</div>
          <h1>Verificando sesión<span>.</span></h1>
          <p className="auth-description">Estamos comprobando el permiso que entregó el servidor.</p>
        </div>
        <div className="auth-footer"><span>© 2026 BitWatt GridSense</span><span><Icon name="lock" size={13} /> Conexión segura y cifrada</span></div>
      </div>
    </main>
  );
}

export default function App() {
  const [route, setRoute] = useState(getRoute);
  const [menuOpen, setMenuOpen] = useState(false);
  const [session, setSession] = useState(null);
  const [authStatus, setAuthStatus] = useState(() => (getToken() ? 'checking' : 'anonymous'));

  const loadSession = async () => {
    try {
      const data = await apiGet('/me');
      setSession(data);
      setAuthStatus('authenticated');
      return data;
    } catch (requestError) {
      if (requestError.status === 401) {
        clearToken();
        setSession(null);
        setAuthStatus('anonymous');
      } else if (getToken()) {
        setAuthStatus('authenticated');
      } else {
        setAuthStatus('anonymous');
      }
      return null;
    }
  };

  const handleAuthenticated = async (payload) => {
    if (payload?.token) setToken(payload.token);
    if (payload?.user) setSession({ user: payload.user });
    setAuthStatus('authenticated');
    setMenuOpen(false);
    window.location.hash = '/overview';
    setRoute('overview');
    await loadSession();
  };

  const logout = async () => {
    try {
      await apiPost('/logout');
    } catch {
      /* la sesión local se cierra de todos modos */
    }

    clearToken();
    setSession(null);
    setAuthStatus('anonymous');
    setMenuOpen(false);
    window.location.hash = '/login';
    setRoute('login');
  };

  useEffect(() => {
    if (!window.location.hash) {
      window.location.hash = getToken() ? '/overview' : '/login';
    }

    const syncRoute = () => setRoute(getRoute());
    const onUnauthorized = () => {
      clearToken();
      setSession(null);
      setAuthStatus('anonymous');
      setMenuOpen(false);
      window.location.hash = '/login';
      setRoute('login');
    };

    window.addEventListener('hashchange', syncRoute);
    window.addEventListener('bitwatt:unauthorized', onUnauthorized);

    return () => {
      window.removeEventListener('hashchange', syncRoute);
      window.removeEventListener('bitwatt:unauthorized', onUnauthorized);
    };
  }, []);

  useEffect(() => {
    if (getToken()) {
      loadSession();
    } else {
      setAuthStatus('anonymous');
    }
  }, []);

  useEffect(() => {
    if (authStatus === 'checking') return;

    const authRoute = route === 'login' || route === 'register';

    if (authStatus === 'anonymous' && !authRoute) {
      window.location.hash = '/login';
      setRoute('login');
      return;
    }

    if (authStatus === 'authenticated' && authRoute) {
      window.location.hash = '/overview';
      setRoute('overview');
    }
  }, [authStatus, route]);

  useEffect(() => {
    const title = pageTitles[route]?.[0] || (route === 'login' ? 'Iniciar sesión' : 'Crear cuenta');
    document.title = `BitWatt — ${title}`;
    window.scrollTo(0, 0);
  }, [route]);

  const goTo = (next) => {
    setMenuOpen(false);
    const authRoute = next === 'login' || next === 'register';
    const target = !authRoute && authStatus !== 'authenticated' ? 'login' : next;

    if (routes.has(target) && target !== route) {
      window.location.hash = `/${target}`;
      setRoute(target);
    }
  };

  if (authStatus === 'checking' && route !== 'login' && route !== 'register') {
    return <SessionLoading />;
  }

  if (authStatus === 'authenticated' && (route === 'login' || route === 'register')) {
    return <SessionLoading />;
  }

  if (route === 'login') {
    return <AuthPage onAuthenticated={handleAuthenticated} onSwitch={goTo} />;
  }

  if (route === 'register') {
    return <RegisterPage onAuthenticated={handleAuthenticated} onSwitch={goTo} />;
  }

  if (authStatus !== 'authenticated') {
    return <AuthPage onAuthenticated={handleAuthenticated} onSwitch={goTo} />;
  }

  return (
    <div className="app-shell">
      <Sidebar page={route} setPage={goTo} open={menuOpen} onClose={() => setMenuOpen(false)} onLogout={logout} session={session} />
      <div className="main-shell"><Topbar title={pageTitles[route][0]} onMenu={() => setMenuOpen(true)} onLogout={logout} onNotifications={() => goTo('alerts')} session={session} />
        <main className="main-content">
          {route === 'overview' && <Overview goTo={goTo} session={session} />}
          {route === 'alerts' && <AlertsPage onDataChanged={loadSession} />}
          {route === 'history' && <HistoryPage />}
          {route === 'settings' && <SettingsPage />}
          {route === 'help' && <HelpPage goTo={goTo} />}
        </main>
      </div>
    </div>
  );
}
