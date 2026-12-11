-- =============================================================================
-- SCRIPT DE POBLADO DE DATOS (SEED) - BITWATT GRIDSENSE (24 TABLAS)
-- Ordenado respetando estrictamente la jerarquía de Foreign Keys (FK)
-- =============================================================================

USE bitwatt_db;

-- 1. ROLES Y USUARIOS (Integrantes del equipo BITWATT)
INSERT INTO roles (nombre_rol, descripcion) VALUES
('Administrador', 'Acceso total a configuración, usuarios, tarifas y reglas.'),
('Técnico IoT', 'Gestión de nodos ESP32, calibración de sensores y atención de alertas.'),
('Directivo', 'Consulta de costos, reportes ejecutivos, SROI e Índice de Eficiencia.'),
('Auditor Ambiental', 'Seguimiento de huella de carbono (CO2e) y sustentabilidad.');

INSERT INTO usuarios (nombre_completo, email, password_hash, estado) VALUES
('Ricardo Gadiel Bobadilla Gabriel', 'ricardo.bobadilla@bitwatt.mx', '$2b$12$eImiTXuWVxfM37uY4JANjQ==', 'activo'),
('Margaret Isabela Rojas de Leon', 'margaret.rojas@bitwatt.mx', '$2b$12$eImiTXuWVxfM37uY4JANjQ==', 'activo'),
('Mario Banda Sánchez', 'mario.banda@bitwatt.mx', '$2b$12$eImiTXuWVxfM37uY4JANjQ==', 'activo'),
('Vanessa Vergara Domínguez', 'vanessa.vergara@bitwatt.mx', '$2b$12$eImiTXuWVxfM37uY4JANjQ==', 'activo'),
('Harold Alexis Ramírez Peralta', 'harold.ramirez@bitwatt.mx', '$2b$12$eImiTXuWVxfM37uY4JANjQ==', 'activo'),
('Jhonatan Eliel Ibarra Gonzales', 'jhonatan.ibarra@bitwatt.mx', '$2b$12$eImiTXuWVxfM37uY4JANjQ==', 'activo');

INSERT INTO usuario_roles (id_usuario, id_rol) VALUES
(1, 1), -- Ricardo -> Administrador
(2, 3), -- Margaret -> Directivo
(3, 2), -- Mario -> Técnico IoT
(4, 4), -- Vanessa -> Auditor Ambiental
(5, 2), -- Harold -> Técnico IoT
(6, 1); -- Jhonatan -> Administrador

-- 2. INFRAESTRUCTURA FÍSICA (Edificios, Pisos, Zonas)
INSERT INTO edificios (nombre_edificio, direccion, superficie_m2, tipo_inmueble) VALUES
('Edificio de Ingeniería y Laboratorios A', 'Av. Universidad 1500, Campus Norte', 1850.50, 'Educativo'),
('Edificio Administrativo Central', 'Av. Universidad 1500, Plaza Principal', 1200.00, 'Administrativo');

INSERT INTO pisos (id_edificio, numero_piso, nombre_piso) VALUES
(1, 0, 'Planta Baja - Talleres'),
(1, 1, 'Primer Nivel - Laboratorios de Cómputo e IoT'),
(2, 0, 'Planta Baja - Atención y Dirección');

INSERT INTO zonas (id_piso, nombre_zona, capacidad_personas) VALUES
(1, 'Taller de Electrónica y Prototipado', 35),
(2, 'Laboratorio de Redes e IoT', 40),
(2, 'Sala de Servidores y Telecomunicaciones', 5),
(3, 'Oficinas Administrativas Generales', 25);

-- 3. CIRCUITOS ELÉCTRICOS Y HARDWARE IOT (ESP32 + SCT-013)
INSERT INTO circuitos_electricos (id_zona, codigo_circuito, voltaje_nominal, amperaje_maximo) VALUES
(1, 'CIR-TALLER-01', 127.00, 30.00),
(2, 'CIR-LABIOT-01', 127.00, 30.00),
(2, 'CIR-LABIOT-CLIMA', 220.00, 40.00),
(3, 'CIR-SITE-247', 127.00, 20.00),
(4, 'CIR-ADMIN-01', 127.00, 30.00);

INSERT INTO nodos_esp32 (mac_address, ip_local, firmware_version, estado_nodo, ultima_conexion) VALUES
('24:6F:28:A1:B2:01', '192.168.10.101', 'v1.2.4-mqtt', 'online', '2026-09-15 10:30:00'),
('24:6F:28:A1:B2:02', '192.168.10.102', 'v1.2.4-mqtt', 'online', '2026-09-15 10:30:02'),
('24:6F:28:A1:B2:03', '192.168.10.103', 'v1.2.4-mqtt', 'online', '2026-09-15 10:29:58'),
('24:6F:28:A1:B2:04', '192.168.10.104', 'v1.1.9-mqtt', 'mantenimiento', '2026-09-14 18:00:00');

INSERT INTO sensores_corriente (id_nodo, id_circuito, modelo_sensor, factor_calibracion) VALUES
(1, 1, 'SCT-013-030 (30A/1V)', 1.0120),
(2, 2, 'SCT-013-030 (30A/1V)', 0.9985),
(2, 3, 'SCT-013-050 (50A/1V)', 1.0050),
(3, 4, 'SCT-013-030 (30A/1V)', 1.0000),
(4, 5, 'SCT-013-030 (30A/1V)', 1.0150);

-- 4. INVENTARIO DE CARGAS Y EQUIPOS ELÉCTRICOS
INSERT INTO tipos_equipo (categoria, descripcion) VALUES
('Climatización', 'Aires acondicionados tipo Mini-Split y sistemas HVAC'),
('Cómputo y Redes', 'Computadoras de escritorio, monitores, switches y servidores'),
('Iluminación', 'Luminarias LED institucionales de techo'),
('Instrumentación', 'Osciloscopios, fuentes de poder y cautines de laboratorio');

INSERT INTO equipos_electricos (id_zona, id_tipo_equipo, nombre_equipo, potencia_nominal_w, es_consumo_critico) VALUES
(2, 1, 'Aire Acondicionado Inverter 24,000 BTU', 2100.00, FALSE),
(2, 2, '20 Estaciones de Trabajo Dell OptiPlex', 3600.00, FALSE),
(3, 2, 'Rack Servidores Principales + Switch Core', 1450.00, TRUE),
(1, 4, 'Bancos de Pruebas Electrónicas (10 mesas)', 1800.00, FALSE),
(4, 3, 'Paneles LED Oficina Administrativa (24 pzas)', 960.00, FALSE);

-- 5. TELEMETRÍA EN TIEMPO REAL Y AGREGADOS (HORA Y DÍA)
INSERT INTO telemetria_lecturas (id_sensor, timestamp_lectura, corriente_rms, potencia_activa_kw, energia_kwh) VALUES
(2, '2026-09-15 10:00:00', 14.200, 1.8034, 0.03010),
(2, '2026-09-15 10:01:00', 14.350, 1.8225, 0.03040),
(3, '2026-09-15 10:00:00', 9.500, 2.0900, 0.03480),
(3, '2026-09-15 02:30:00', 8.900, 1.9580, 0.03260), -- Consumo atípico de madrugada (clima olvidado)
(4, '2026-09-15 10:00:00', 11.100, 1.4097, 0.02350);

INSERT INTO telemetria_agregada_horaria (id_sensor, fecha_hora, kwh_total, kw_promedio, kw_maximo) VALUES
(2, '2026-09-15 09:00:00', 1.7850, 1.7850, 2.1200),
(2, '2026-09-15 10:00:00', 1.8120, 1.8120, 2.2500),
(3, '2026-09-15 02:00:00', 1.9500, 1.9500, 2.0900),
(4, '2026-09-15 10:00:00', 1.4100, 1.4100, 1.4800);

INSERT INTO telemetria_agregada_diaria (id_sensor, fecha, kwh_total_dia, kwh_horario_operativo, kwh_horario_no_operativo) VALUES
(2, '2026-09-14', 22.4500, 19.8000, 2.6500),
(3, '2026-09-14', 34.1000, 20.5000, 13.6000), -- Alto consumo no operativo detectado
(4, '2026-09-14', 33.8400, 16.9200, 16.9200); -- Operación continua 24/7 normal

-- 6. TARIFAS CFE Y CÁLCULO DE COSTOS (MXN)
INSERT INTO tarifas_electricas (nombre_tarifa, costo_kwh_base, costo_kwh_intermedio, costo_kwh_punta, vigencia_inicio) VALUES
('CFE GDMTH - Región Central', 1.3850, 2.1420, 2.8950, '2026-09-01'),
('CFE GDMTO - Tarifa Ordinaria', 1.9540, 1.9540, 1.9540, '2026-09-01');

INSERT INTO calculos_costos (id_circuito, id_tarifa, periodo_inicio, periodo_fin, kwh_consumidos, monto_mxn) VALUES
(2, 1, '2026-09-01 00:00:00', '2026-09-15 23:59:59', 310.5000, 665.09),
(3, 1, '2026-09-01 00:00:00', '2026-09-15 23:59:59', 485.2000, 1039.30),
(4, 1, '2026-09-01 00:00:00', '2026-09-15 23:59:59', 507.6000, 1087.28);

-- 7. FACTORES DE EMISIÓN Y HUELLA DE CARBONO (CO2e)
INSERT INTO factores_emision_co2 (anio, factor_kg_co2_kwh, fuente_oficial) VALUES
(2025, 0.43500, 'SEMARNAT / CRE - Factor de Emisión del Sistema Eléctrico Nacional'),
(2026, 0.42800, 'SEMARNAT / CRE - Factor de Emisión del Sistema Eléctrico Nacional');

INSERT INTO registro_emisiones_co2 (id_edificio, id_factor_co2, periodo_fecha, total_kwh, kg_co2_equivalente) VALUES
(1, 2, '2026-09-15', 1303.3000, 557.8124),
(2, 2, '2026-09-15', 620.0000, 265.3600);

-- 8. REGLAS DE ANOMALÍAS, ALERTAS Y MITIGACIÓN
INSERT INTO reglas_anomalias (id_circuito, nombre_regla, umbral_kw_max, hora_inicio_permitida, hora_fin_permitida) VALUES
(3, 'Climatización encendida en madrugada', 0.50, '07:00:00', '21:00:00'),
(2, 'Sobrecarga en Laboratorio IoT', 3.50, '07:00:00', '22:00:00'),
(NULL, 'Consumo hormiga global nocturno', 1.20, '06:00:00', '22:00:00');

INSERT INTO alertas_anomalias (id_regla, id_sensor, timestamp_alerta, valor_medido_kw, estado_alerta) VALUES
(1, 3, '2026-09-15 02:30:00', 1.9580, 'resuelta'),
(3, 1, '2026-09-15 03:15:00', 1.3400, 'en_revision');

INSERT INTO acciones_mitigacion (id_alerta, id_usuario, descripcion_accion, fecha_atencion) VALUES
(1, 3, 'Se acudió al Laboratorio de Redes e IoT y se apagó el Aire Acondicionado de 24k BTU que quedó encendido tras la clase nocturna.', '2026-09-15 07:45:00');

-- 9. MANTENIMIENTO IOT, ÍNDICE DE EFICIENCIA (IEE) Y AUDITORÍA
INSERT INTO mantenimiento_nodos (id_nodo, fecha_mantenimiento, tipo_intervencion, observaciones) VALUES
(1, '2026-09-02', 'Calibración SCT-013', 'Ajuste con pinza amperimétrica Fluke de referencia; desviación menor al 1.2%.'),
(4, '2026-09-14', 'Actualización Firmware OTA', 'Actualización a v1.2.4-mqtt y reemplazo de fuente 5V.');

INSERT INTO indices_eficiencia (id_edificio, periodo_mes_anio, kwh_por_m2, puntaje_iee) VALUES
(1, '2026-08', 1.6500, 74.50),
(1, '2026-09', 1.4080, 86.20), -- Mejora tras detectar consumos fuera de horario
(2, '2026-09', 1.0330, 91.00);

INSERT INTO auditoria_logs (id_usuario, accion, ip_origen) VALUES
(1, 'INICIO_SESION_EXITOSO', '192.168.10.15'),
(3, 'CIERRE_ALERTA_ANOMALIA_ID_1', '192.168.10.22'),
(2, 'DESCARGA_REPORTE_SROI_MENSUAL', '192.168.10.18');
