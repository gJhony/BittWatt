-- =============================================================================
-- SCRIPT COMPLETO DE VISTAS (24 VIEWS - UNA POR CADA TABLA)
-- PROYECTO: BITWATT - GRIDSENSE (MySQL 8.0+ / MariaDB)
-- Cada vista enriquece su tabla base con los JOINs más útiles para el Dashboard
-- =============================================================================

USE bitwatt_db;

-- 1. Vista para: usuarios (oculta password_hash por seguridad y muestra sus roles)
CREATE OR REPLACE VIEW vw_usuarios AS
SELECT 
    u.id_usuario,
    u.nombre_completo,
    u.email,
    u.estado,
    u.fecha_creacion,
    GROUP_CONCAT(r.nombre_rol SEPARATOR ', ') AS roles_asignados
FROM usuarios u
LEFT JOIN usuario_roles ur ON u.id_usuario = ur.id_usuario
LEFT JOIN roles r ON ur.id_rol = r.id_rol
GROUP BY u.id_usuario, u.nombre_completo, u.email, u.estado, u.fecha_creacion;

-- 2. Vista para: roles (incluye conteo de usuarios asignados por rol)
CREATE OR REPLACE VIEW vw_roles AS
SELECT 
    r.id_rol,
    r.nombre_rol,
    r.descripcion,
    COUNT(ur.id_usuario) AS total_usuarios
FROM roles r
LEFT JOIN usuario_roles ur ON r.id_rol = ur.id_rol
GROUP BY r.id_rol, r.nombre_rol, r.descripcion;

-- 3. Vista para: usuario_roles (muestra nombres legibles en lugar de solo IDs)
CREATE OR REPLACE VIEW vw_usuario_roles AS
SELECT 
    ur.id_usuario_rol,
    u.nombre_completo AS usuario,
    u.email,
    r.nombre_rol AS rol,
    ur.fecha_asignacion
FROM usuario_roles ur
INNER JOIN usuarios u ON ur.id_usuario = u.id_usuario
INNER JOIN roles r ON ur.id_rol = r.id_rol;

-- 4. Vista para: edificios (resume pisos, zonas y circuitos por inmueble)
CREATE OR REPLACE VIEW vw_edificios AS
SELECT 
    e.id_edificio,
    e.nombre_edificio,
    e.direccion,
    e.superficie_m2,
    e.tipo_inmueble,
    COUNT(DISTINCT p.id_piso) AS total_pisos,
    COUNT(DISTINCT z.id_zona) AS total_zonas,
    COUNT(DISTINCT c.id_circuito) AS total_circuitos
FROM edificios e
LEFT JOIN pisos p ON e.id_edificio = p.id_edificio
LEFT JOIN zonas z ON p.id_piso = z.id_piso
LEFT JOIN circuitos_electricos c ON z.id_zona = c.id_zona
GROUP BY e.id_edificio, e.nombre_edificio, e.direccion, e.superficie_m2, e.tipo_inmueble;

-- 5. Vista para: pisos (incluye nombre del edificio y conteo de zonas)
CREATE OR REPLACE VIEW vw_pisos AS
SELECT 
    p.id_piso,
    e.nombre_edificio,
    p.numero_piso,
    p.nombre_piso,
    COUNT(z.id_zona) AS total_zonas
FROM pisos p
INNER JOIN edificios e ON p.id_edificio = e.id_edificio
LEFT JOIN zonas z ON p.id_piso = z.id_piso
GROUP BY p.id_piso, e.nombre_edificio, p.numero_piso, p.nombre_piso;

-- 6. Vista para: zonas (ubicación jerárquica completa y carga instalada en Watts)
CREATE OR REPLACE VIEW vw_zonas AS
SELECT 
    z.id_zona,
    e.nombre_edificio,
    p.nombre_piso,
    z.nombre_zona,
    z.capacidad_personas,
    COALESCE(SUM(eq.potencia_nominal_w), 0) AS carga_instalada_watts
FROM zonas z
INNER JOIN pisos p ON z.id_piso = p.id_piso
INNER JOIN edificios e ON p.id_edificio = e.id_edificio
LEFT JOIN equipos_electricos eq ON z.id_zona = eq.id_zona
GROUP BY z.id_zona, e.nombre_edificio, p.nombre_piso, z.nombre_zona, z.capacidad_personas;

-- 7. Vista para: circuitos_electricos (calcula capacidad máxima en kW)
CREATE OR REPLACE VIEW vw_circuitos_electricos AS
SELECT 
    c.id_circuito,
    c.codigo_circuito,
    e.nombre_edificio,
    z.nombre_zona,
    c.voltaje_nominal,
    c.amperaje_maximo,
    ROUND((c.voltaje_nominal * c.amperaje_maximo) / 1000, 2) AS capacidad_maxima_kw
FROM circuitos_electricos c
INNER JOIN zonas z ON c.id_zona = z.id_zona
INNER JOIN pisos p ON z.id_piso = p.id_piso
INNER JOIN edificios e ON p.id_edificio = e.id_edificio;

-- 8. Vista para: nodos_esp32 (muestra cuántos sensores tiene conectados cada ESP32)
CREATE OR REPLACE VIEW vw_nodos_esp32 AS
SELECT 
    n.id_nodo,
    n.mac_address,
    n.ip_local,
    n.firmware_version,
    n.estado_nodo,
    n.ultima_conexion,
    COUNT(s.id_sensor) AS sensores_conectados
FROM nodos_esp32 n
LEFT JOIN sensores_corriente s ON n.id_nodo = s.id_nodo
GROUP BY n.id_nodo, n.mac_address, n.ip_local, n.firmware_version, n.estado_nodo, n.ultima_conexion;

-- 9. Vista para: sensores_corriente (une el sensor con su nodo ESP32, circuito y zona)
CREATE OR REPLACE VIEW vw_sensores_corriente AS
SELECT 
    s.id_sensor,
    s.modelo_sensor,
    s.factor_calibracion,
    n.mac_address AS nodo_esp32,
    n.estado_nodo,
    c.codigo_circuito,
    z.nombre_zona
FROM sensores_corriente s
INNER JOIN nodos_esp32 n ON s.id_nodo = n.id_nodo
INNER JOIN circuitos_electricos c ON s.id_circuito = c.id_circuito
INNER JOIN zonas z ON c.id_zona = z.id_zona;

-- 10. Vista para: tipos_equipo (total de equipos y potencia acumulada por categoría)
CREATE OR REPLACE VIEW vw_tipos_equipo AS
SELECT 
    te.id_tipo_equipo,
    te.categoria,
    te.descripcion,
    COUNT(eq.id_equipo) AS cantidad_equipos,
    COALESCE(SUM(eq.potencia_nominal_w), 0) AS potencia_total_w
FROM tipos_equipo te
LEFT JOIN equipos_electricos eq ON te.id_tipo_equipo = eq.id_tipo_equipo
GROUP BY te.id_tipo_equipo, te.categoria, te.descripcion;

-- 11. Vista para: equipos_electricos (inventario detallado con ubicación y categoría)
CREATE OR REPLACE VIEW vw_equipos_electricos AS
SELECT 
    eq.id_equipo,
    eq.nombre_equipo,
    te.categoria AS tipo_equipo,
    e.nombre_edificio,
    z.nombre_zona,
    eq.potencia_nominal_w,
    ROUND(eq.potencia_nominal_w / 1000, 3) AS potencia_nominal_kw,
    IF(eq.es_consumo_critico = 1, 'Sí (24/7)', 'No') AS consumo_critico
FROM equipos_electricos eq
INNER JOIN tipos_equipo te ON eq.id_tipo_equipo = te.id_tipo_equipo
INNER JOIN zonas z ON eq.id_zona = z.id_zona
INNER JOIN pisos p ON z.id_piso = p.id_piso
INNER JOIN edificios e ON p.id_edificio = e.id_edificio;

-- 12. Vista para: telemetria_lecturas (lecturas en tiempo real listas para el Dashboard)
CREATE OR REPLACE VIEW vw_telemetria_lecturas AS
SELECT 
    tl.id_lectura,
    tl.timestamp_lectura,
    e.nombre_edificio,
    z.nombre_zona,
    c.codigo_circuito,
    s.modelo_sensor,
    tl.corriente_rms,
    tl.potencia_activa_kw,
    tl.energia_kwh
FROM telemetria_lecturas tl
INNER JOIN sensores_corriente s ON tl.id_sensor = s.id_sensor
INNER JOIN circuitos_electricos c ON s.id_circuito = c.id_circuito
INNER JOIN zonas z ON c.id_zona = z.id_zona
INNER JOIN pisos p ON z.id_piso = p.id_piso
INNER JOIN edificios e ON p.id_edificio = e.id_edificio;

-- 13. Vista para: telemetria_agregada_horaria (resumen horario enriquecido)
CREATE OR REPLACE VIEW vw_telemetria_agregada_horaria AS
SELECT 
    th.id_agregado_hora,
    th.fecha_hora,
    c.codigo_circuito,
    z.nombre_zona,
    th.kwh_total,
    th.kw_promedio,
    th.kw_maximo
FROM telemetria_agregada_horaria th
INNER JOIN sensores_corriente s ON th.id_sensor = s.id_sensor
INNER JOIN circuitos_electricos c ON s.id_circuito = c.id_circuito
INNER JOIN zonas z ON c.id_zona = z.id_zona;

-- 14. Vista para: telemetria_agregada_diaria (calcula % de consumo hormiga fuera de horario)
CREATE OR REPLACE VIEW vw_telemetria_agregada_diaria AS
SELECT 
    td.id_agregado_dia,
    td.fecha,
    c.codigo_circuito,
    z.nombre_zona,
    td.kwh_total_dia,
    td.kwh_horario_operativo,
    td.kwh_horario_no_operativo,
    ROUND((td.kwh_horario_no_operativo / NULLIF(td.kwh_total_dia, 0)) * 100, 2) AS porcentaje_consumo_hormiga
FROM telemetria_agregada_diaria td
INNER JOIN sensores_corriente s ON td.id_sensor = s.id_sensor
INNER JOIN circuitos_electricos c ON s.id_circuito = c.id_circuito
INNER JOIN zonas z ON c.id_zona = z.id_zona;

-- 15. Vista para: tarifas_electricas (tarifas vigentes y promedio por kWh)
CREATE OR REPLACE VIEW vw_tarifas_electricas AS
SELECT 
    id_tarifa,
    nombre_tarifa,
    costo_kwh_base,
    costo_kwh_intermedio,
    costo_kwh_punta,
    ROUND((costo_kwh_base + costo_kwh_intermedio + costo_kwh_punta) / 3, 4) AS tarifa_promedio_kwh,
    vigencia_inicio
FROM tarifas_electricas;

-- 16. Vista para: calculos_costos (costos en MXN por circuito, zona y tarifa)
CREATE OR REPLACE VIEW vw_calculos_costos AS
SELECT 
    cc.id_calculo_costo,
    e.nombre_edificio,
    z.nombre_zona,
    c.codigo_circuito,
    t.nombre_tarifa,
    cc.periodo_inicio,
    cc.periodo_fin,
    cc.kwh_consumidos,
    cc.monto_mxn
FROM calculos_costos cc
INNER JOIN circuitos_electricos c ON cc.id_circuito = c.id_circuito
INNER JOIN zonas z ON c.id_zona = z.id_zona
INNER JOIN pisos p ON z.id_piso = p.id_piso
INNER JOIN edificios e ON p.id_edificio = e.id_edificio
INNER JOIN tarifas_electricas t ON cc.id_tarifa = t.id_tarifa;

-- 17. Vista para: factores_emision_co2
CREATE OR REPLACE VIEW vw_factores_emision_co2 AS
SELECT 
    id_factor_co2,
    anio,
    factor_kg_co2_kwh,
    fuente_oficial
FROM factores_emision_co2;

-- 18. Vista para: registro_emisiones_co2 (convierte kg CO2e a toneladas métricas)
CREATE OR REPLACE VIEW vw_registro_emisiones_co2 AS
SELECT 
    re.id_registro_emision,
    e.nombre_edificio,
    re.periodo_fecha,
    re.total_kwh,
    f.factor_kg_co2_kwh,
    re.kg_co2_equivalente,
    ROUND(re.kg_co2_equivalente / 1000, 4) AS toneladas_co2e
FROM registro_emisiones_co2 re
INNER JOIN edificios e ON re.id_edificio = e.id_edificio
INNER JOIN factores_emision_co2 f ON re.id_factor_co2 = f.id_factor_co2;

-- 19. Vista para: reglas_anomalias (indica si es regla global o de circuito específico)
CREATE OR REPLACE VIEW vw_reglas_anomalias AS
SELECT 
    r.id_regla,
    r.nombre_regla,
    COALESCE(c.codigo_circuito, 'GLOBAL (Todos los circuitos)') AS alcance_circuito,
    r.umbral_kw_max,
    r.hora_inicio_permitida,
    r.hora_fin_permitida
FROM reglas_anomalias r
LEFT JOIN circuitos_electricos c ON r.id_circuito = c.id_circuito;

-- 20. Vista para: alertas_anomalias (muestra regla, exceso en kW, circuito y zona)
CREATE OR REPLACE VIEW vw_alertas_anomalias AS
SELECT 
    a.id_alerta,
    a.timestamp_alerta,
    r.nombre_regla,
    c.codigo_circuito,
    z.nombre_zona,
    r.umbral_kw_max AS limite_kw,
    a.valor_medido_kw,
    ROUND(a.valor_medido_kw - r.umbral_kw_max, 4) AS exceso_kw,
    a.estado_alerta
FROM alertas_anomalias a
INNER JOIN reglas_anomalias r ON a.id_regla = r.id_regla
INNER JOIN sensores_corriente s ON a.id_sensor = s.id_sensor
INNER JOIN circuitos_electricos c ON s.id_circuito = c.id_circuito
INNER JOIN zonas z ON c.id_zona = z.id_zona;

-- 21. Vista para: acciones_mitigacion (historial de soluciones y técnico que atendió)
CREATE OR REPLACE VIEW vw_acciones_mitigacion AS
SELECT 
    am.id_accion,
    am.id_alerta,
    r.nombre_regla AS alerta_atendida,
    u.nombre_completo AS tecnico_responsable,
    am.descripcion_accion,
    am.fecha_atencion
FROM acciones_mitigacion am
INNER JOIN alertas_anomalias a ON am.id_alerta = a.id_alerta
INNER JOIN reglas_anomalias r ON a.id_regla = r.id_regla
INNER JOIN usuarios u ON am.id_usuario = u.id_usuario;

-- 22. Vista para: mantenimiento_nodos (historial técnico de los ESP32)
CREATE OR REPLACE VIEW vw_mantenimiento_nodos AS
SELECT 
    m.id_mantenimiento,
    n.mac_address AS nodo_esp32,
    n.ip_local,
    m.fecha_mantenimiento,
    m.tipo_intervencion,
    m.observaciones
FROM mantenimiento_nodos m
INNER JOIN nodos_esp32 n ON m.id_nodo = n.id_nodo;

-- 23. Vista para: indices_eficiencia (clasifica el desempeño energético del edificio)
CREATE OR REPLACE VIEW vw_indices_eficiencia AS
SELECT 
    ie.id_indice,
    e.nombre_edificio,
    e.superficie_m2,
    ie.periodo_mes_anio,
    ie.kwh_por_m2,
    ie.puntaje_iee,
    CASE 
        WHEN ie.puntaje_iee >= 85 THEN 'Óptimo'
        WHEN ie.puntaje_iee >= 70 THEN 'Aceptable'
        ELSE 'Requiere Atención'
    END AS nivel_eficiencia
FROM indices_eficiencia ie
INNER JOIN edificios e ON ie.id_edificio = e.id_edificio;

-- 24. Vista para: auditoria_logs (muestra nombre del usuario en lugar de solo ID)
CREATE OR REPLACE VIEW vw_auditoria_logs AS
SELECT 
    al.id_log,
    al.timestamp_evento,
    COALESCE(u.nombre_completo, 'Sistema / Proceso Automático') AS usuario,
    al.accion,
    al.ip_origen
FROM auditoria_logs al
LEFT JOIN usuarios u ON al.id_usuario = u.id_usuario;
