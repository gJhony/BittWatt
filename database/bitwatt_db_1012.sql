CREATE DATABASE  IF NOT EXISTS `bitwatt_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `bitwatt_db`;
-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: bitwatt_db
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `acciones_mitigacion`
--

DROP TABLE IF EXISTS `acciones_mitigacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `acciones_mitigacion` (
  `id_accion` bigint NOT NULL AUTO_INCREMENT,
  `id_alerta` bigint NOT NULL,
  `id_usuario` bigint NOT NULL,
  `descripcion_accion` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_atencion` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_accion`),
  KEY `fk_acciones_alerta` (`id_alerta`),
  KEY `fk_acciones_usuario` (`id_usuario`),
  CONSTRAINT `fk_acciones_alerta` FOREIGN KEY (`id_alerta`) REFERENCES `alertas_anomalias` (`id_alerta`) ON DELETE CASCADE,
  CONSTRAINT `fk_acciones_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `acciones_mitigacion`
--

LOCK TABLES `acciones_mitigacion` WRITE;
/*!40000 ALTER TABLE `acciones_mitigacion` DISABLE KEYS */;
INSERT INTO `acciones_mitigacion` VALUES (1,1,3,'Se acudió al Laboratorio de Redes e IoT y se apagó el Aire Acondicionado de 24k BTU que quedó encendido tras la clase nocturna.','2026-09-15 07:45:00');
/*!40000 ALTER TABLE `acciones_mitigacion` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_mitigacion_insert` AFTER INSERT ON `acciones_mitigacion` FOR EACH ROW BEGIN
    UPDATE alertas_anomalias SET estado_alerta = 'resuelta' WHERE id_alerta = NEW.id_alerta;
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NEW.id_usuario, CONCAT('INSERT acciones_mitigacion | ID:', NEW.id_accion, ' | AlertaID:', NEW.id_alerta), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_mitigacion_update` AFTER UPDATE ON `acciones_mitigacion` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NEW.id_usuario, CONCAT('UPDATE acciones_mitigacion | ID:', NEW.id_accion), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_mitigacion_delete` AFTER DELETE ON `acciones_mitigacion` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE acciones_mitigacion | ID:', OLD.id_accion, ' | AlertaID:', OLD.id_alerta), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `alertas_anomalias`
--

DROP TABLE IF EXISTS `alertas_anomalias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `alertas_anomalias` (
  `id_alerta` bigint NOT NULL AUTO_INCREMENT,
  `id_regla` int NOT NULL,
  `id_sensor` int NOT NULL,
  `timestamp_alerta` datetime NOT NULL,
  `valor_medido_kw` decimal(8,4) NOT NULL,
  `estado_alerta` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT 'nueva',
  PRIMARY KEY (`id_alerta`),
  KEY `fk_alertas_regla` (`id_regla`),
  KEY `fk_alertas_sensor` (`id_sensor`),
  CONSTRAINT `fk_alertas_regla` FOREIGN KEY (`id_regla`) REFERENCES `reglas_anomalias` (`id_regla`) ON DELETE CASCADE,
  CONSTRAINT `fk_alertas_sensor` FOREIGN KEY (`id_sensor`) REFERENCES `sensores_corriente` (`id_sensor`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `alertas_anomalias`
--

LOCK TABLES `alertas_anomalias` WRITE;
/*!40000 ALTER TABLE `alertas_anomalias` DISABLE KEYS */;
INSERT INTO `alertas_anomalias` VALUES (1,1,3,'2026-09-15 02:30:00',1.9580,'resuelta'),(2,3,1,'2026-09-15 03:15:00',1.3400,'en_revision');
/*!40000 ALTER TABLE `alertas_anomalias` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_alertas_insert` AFTER INSERT ON `alertas_anomalias` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT alertas_anomalias | ID:', NEW.id_alerta, ' | kW:', NEW.valor_medido_kw), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_alertas_update` AFTER UPDATE ON `alertas_anomalias` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE alertas_anomalias | ID:', NEW.id_alerta, ' | Estado:', OLD.estado_alerta, '->', NEW.estado_alerta), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_alertas_delete` AFTER DELETE ON `alertas_anomalias` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE alertas_anomalias | ID:', OLD.id_alerta), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `auditoria_logs`
--

DROP TABLE IF EXISTS `auditoria_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auditoria_logs` (
  `id_log` bigint NOT NULL AUTO_INCREMENT,
  `id_usuario` bigint DEFAULT NULL,
  `accion` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip_origen` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `timestamp_evento` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_log`),
  KEY `fk_auditoria_usuario` (`id_usuario`),
  CONSTRAINT `fk_auditoria_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=77 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auditoria_logs`
--

LOCK TABLES `auditoria_logs` WRITE;
/*!40000 ALTER TABLE `auditoria_logs` DISABLE KEYS */;
INSERT INTO `auditoria_logs` VALUES (1,NULL,'INSERT roles | ID:1 | Rol:Administrador','127.0.0.1','2026-12-10 23:24:29'),(2,NULL,'INSERT roles | ID:2 | Rol:Técnico IoT','127.0.0.1','2026-12-10 23:24:29'),(3,NULL,'INSERT roles | ID:3 | Rol:Directivo','127.0.0.1','2026-12-10 23:24:29'),(4,NULL,'INSERT roles | ID:4 | Rol:Auditor Ambiental','127.0.0.1','2026-12-10 23:24:29'),(5,1,'INSERT usuarios | ID:1 | Email:ricardo.bobadilla@bitwatt.mx','127.0.0.1','2026-12-10 23:24:29'),(6,2,'INSERT usuarios | ID:2 | Email:margaret.rojas@bitwatt.mx','127.0.0.1','2026-12-10 23:24:29'),(7,3,'INSERT usuarios | ID:3 | Email:mario.banda@bitwatt.mx','127.0.0.1','2026-12-10 23:24:29'),(8,4,'INSERT usuarios | ID:4 | Email:vanessa.vergara@bitwatt.mx','127.0.0.1','2026-12-10 23:24:29'),(9,5,'INSERT usuarios | ID:5 | Email:harold.ramirez@bitwatt.mx','127.0.0.1','2026-12-10 23:24:29'),(10,6,'INSERT usuarios | ID:6 | Email:jhonatan.ibarra@bitwatt.mx','127.0.0.1','2026-12-10 23:24:29'),(11,1,'INSERT usuario_roles | ID:1 | RolID:1','127.0.0.1','2026-12-10 23:24:29'),(12,2,'INSERT usuario_roles | ID:2 | RolID:3','127.0.0.1','2026-12-10 23:24:29'),(13,3,'INSERT usuario_roles | ID:3 | RolID:2','127.0.0.1','2026-12-10 23:24:29'),(14,4,'INSERT usuario_roles | ID:4 | RolID:4','127.0.0.1','2026-12-10 23:24:29'),(15,5,'INSERT usuario_roles | ID:5 | RolID:2','127.0.0.1','2026-12-10 23:24:29'),(16,6,'INSERT usuario_roles | ID:6 | RolID:1','127.0.0.1','2026-12-10 23:24:29'),(17,NULL,'INSERT edificios | ID:1 | Nombre:Edificio de Ingeniería y Laboratorios A','127.0.0.1','2026-12-10 23:24:29'),(18,NULL,'INSERT edificios | ID:2 | Nombre:Edificio Administrativo Central','127.0.0.1','2026-12-10 23:24:29'),(19,NULL,'INSERT pisos | ID:1 | EdificioID:1','127.0.0.1','2026-12-10 23:24:29'),(20,NULL,'INSERT pisos | ID:2 | EdificioID:1','127.0.0.1','2026-12-10 23:24:29'),(21,NULL,'INSERT pisos | ID:3 | EdificioID:2','127.0.0.1','2026-12-10 23:24:29'),(22,NULL,'INSERT zonas | ID:1 | Zona:Taller de Electrónica y Prototipado','127.0.0.1','2026-12-10 23:24:29'),(23,NULL,'INSERT zonas | ID:2 | Zona:Laboratorio de Redes e IoT','127.0.0.1','2026-12-10 23:24:29'),(24,NULL,'INSERT zonas | ID:3 | Zona:Sala de Servidores y Telecomunicaciones','127.0.0.1','2026-12-10 23:24:29'),(25,NULL,'INSERT zonas | ID:4 | Zona:Oficinas Administrativas Generales','127.0.0.1','2026-12-10 23:24:29'),(26,NULL,'INSERT circuitos | ID:1 | Cod:CIR-TALLER-01','127.0.0.1','2026-12-10 23:24:29'),(27,NULL,'INSERT circuitos | ID:2 | Cod:CIR-LABIOT-01','127.0.0.1','2026-12-10 23:24:29'),(28,NULL,'INSERT circuitos | ID:3 | Cod:CIR-LABIOT-CLIMA','127.0.0.1','2026-12-10 23:24:29'),(29,NULL,'INSERT circuitos | ID:4 | Cod:CIR-SITE-247','127.0.0.1','2026-12-10 23:24:29'),(30,NULL,'INSERT circuitos | ID:5 | Cod:CIR-ADMIN-01','127.0.0.1','2026-12-10 23:24:29'),(31,NULL,'INSERT nodos_esp32 | ID:1 | MAC:24:6F:28:A1:B2:01','127.0.0.1','2026-12-10 23:24:29'),(32,NULL,'INSERT nodos_esp32 | ID:2 | MAC:24:6F:28:A1:B2:02','127.0.0.1','2026-12-10 23:24:29'),(33,NULL,'INSERT nodos_esp32 | ID:3 | MAC:24:6F:28:A1:B2:03','127.0.0.1','2026-12-10 23:24:29'),(34,NULL,'INSERT nodos_esp32 | ID:4 | MAC:24:6F:28:A1:B2:04','127.0.0.1','2026-12-10 23:24:29'),(35,NULL,'INSERT sensores | ID:1 | Modelo:SCT-013-030 (30A/1V)','127.0.0.1','2026-12-10 23:24:29'),(36,NULL,'INSERT sensores | ID:2 | Modelo:SCT-013-030 (30A/1V)','127.0.0.1','2026-12-10 23:24:29'),(37,NULL,'INSERT sensores | ID:3 | Modelo:SCT-013-050 (50A/1V)','127.0.0.1','2026-12-10 23:24:29'),(38,NULL,'INSERT sensores | ID:4 | Modelo:SCT-013-030 (30A/1V)','127.0.0.1','2026-12-10 23:24:29'),(39,NULL,'INSERT sensores | ID:5 | Modelo:SCT-013-030 (30A/1V)','127.0.0.1','2026-12-10 23:24:29'),(40,NULL,'INSERT tipos_equipo | ID:1 | Cat:Climatización','127.0.0.1','2026-12-10 23:24:29'),(41,NULL,'INSERT tipos_equipo | ID:2 | Cat:Cómputo y Redes','127.0.0.1','2026-12-10 23:24:29'),(42,NULL,'INSERT tipos_equipo | ID:3 | Cat:Iluminación','127.0.0.1','2026-12-10 23:24:29'),(43,NULL,'INSERT tipos_equipo | ID:4 | Cat:Instrumentación','127.0.0.1','2026-12-10 23:24:29'),(44,NULL,'INSERT equipos | ID:1 | Equipo:Aire Acondicionado Inverter 24,000 BTU','127.0.0.1','2026-12-10 23:24:29'),(45,NULL,'INSERT equipos | ID:2 | Equipo:20 Estaciones de Trabajo Dell OptiPlex','127.0.0.1','2026-12-10 23:24:29'),(46,NULL,'INSERT equipos | ID:3 | Equipo:Rack Servidores Principales + Switch Core','127.0.0.1','2026-12-10 23:24:29'),(47,NULL,'INSERT equipos | ID:4 | Equipo:Bancos de Pruebas Electrónicas (10 mesas)','127.0.0.1','2026-12-10 23:24:29'),(48,NULL,'INSERT equipos | ID:5 | Equipo:Paneles LED Oficina Administrativa (24 pzas)','127.0.0.1','2026-12-10 23:24:29'),(49,NULL,'INSERT agregada_horaria | ID:1 | kWh:1.7850','127.0.0.1','2026-12-10 23:24:29'),(50,NULL,'INSERT agregada_horaria | ID:2 | kWh:1.8120','127.0.0.1','2026-12-10 23:24:29'),(51,NULL,'INSERT agregada_horaria | ID:3 | kWh:1.9500','127.0.0.1','2026-12-10 23:24:29'),(52,NULL,'INSERT agregada_horaria | ID:4 | kWh:1.4100','127.0.0.1','2026-12-10 23:24:29'),(53,NULL,'INSERT agregada_diaria | ID:1 | Fecha:2026-09-14','127.0.0.1','2026-12-10 23:24:29'),(54,NULL,'INSERT agregada_diaria | ID:2 | Fecha:2026-09-14','127.0.0.1','2026-12-10 23:24:29'),(55,NULL,'INSERT agregada_diaria | ID:3 | Fecha:2026-09-14','127.0.0.1','2026-12-10 23:24:29'),(56,NULL,'INSERT tarifas | ID:1 | Tarifa:CFE GDMTH - Región Central','127.0.0.1','2026-12-10 23:24:29'),(57,NULL,'INSERT tarifas | ID:2 | Tarifa:CFE GDMTO - Tarifa Ordinaria','127.0.0.1','2026-12-10 23:24:29'),(58,NULL,'INSERT calculos_costos | ID:1 | MXN:665.09','127.0.0.1','2026-12-10 23:24:29'),(59,NULL,'INSERT calculos_costos | ID:2 | MXN:1039.30','127.0.0.1','2026-12-10 23:24:29'),(60,NULL,'INSERT calculos_costos | ID:3 | MXN:1087.28','127.0.0.1','2026-12-10 23:24:29'),(61,NULL,'INSERT factores_co2 | ID:1 | Anio:2025','127.0.0.1','2026-12-10 23:24:29'),(62,NULL,'INSERT factores_co2 | ID:2 | Anio:2026','127.0.0.1','2026-12-10 23:24:29'),(63,NULL,'INSERT registro_co2 | ID:1 | kgCO2e:557.8124','127.0.0.1','2026-12-10 23:24:29'),(64,NULL,'INSERT registro_co2 | ID:2 | kgCO2e:265.3600','127.0.0.1','2026-12-10 23:24:29'),(65,NULL,'INSERT reglas_anomalias | ID:1 | Regla:Climatización encendida en madrugada','127.0.0.1','2026-12-10 23:24:29'),(66,NULL,'INSERT reglas_anomalias | ID:2 | Regla:Sobrecarga en Laboratorio IoT','127.0.0.1','2026-12-10 23:24:29'),(67,NULL,'INSERT reglas_anomalias | ID:3 | Regla:Consumo hormiga global nocturno','127.0.0.1','2026-12-10 23:24:29'),(68,NULL,'INSERT alertas_anomalias | ID:1 | kW:1.9580','127.0.0.1','2026-12-10 23:24:29'),(69,NULL,'INSERT alertas_anomalias | ID:2 | kW:1.3400','127.0.0.1','2026-12-10 23:24:29'),(70,NULL,'UPDATE alertas_anomalias | ID:1 | Estado:resuelta->resuelta','127.0.0.1','2026-12-10 23:24:29'),(71,3,'INSERT acciones_mitigacion | ID:1 | AlertaID:1','127.0.0.1','2026-12-10 23:24:29'),(72,NULL,'INSERT mantenimiento_nodos | ID:1 | NodoID:1','127.0.0.1','2026-12-10 23:24:29'),(73,NULL,'INSERT mantenimiento_nodos | ID:2 | NodoID:4','127.0.0.1','2026-12-10 23:24:29'),(74,1,'INICIO_SESION_EXITOSO','192.168.10.15','2026-12-10 23:24:29'),(75,3,'CIERRE_ALERTA_ANOMALIA_ID_1','192.168.10.22','2026-12-10 23:24:29'),(76,2,'DESCARGA_REPORTE_SROI_MENSUAL','192.168.10.18','2026-12-10 23:24:29');
/*!40000 ALTER TABLE `auditoria_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `calculos_costos`
--

DROP TABLE IF EXISTS `calculos_costos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `calculos_costos` (
  `id_calculo_costo` bigint NOT NULL AUTO_INCREMENT,
  `id_circuito` int NOT NULL,
  `id_tarifa` int NOT NULL,
  `periodo_inicio` datetime NOT NULL,
  `periodo_fin` datetime NOT NULL,
  `kwh_consumidos` decimal(10,4) NOT NULL,
  `monto_mxn` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_calculo_costo`),
  KEY `fk_costos_circuito` (`id_circuito`),
  KEY `fk_costos_tarifa` (`id_tarifa`),
  CONSTRAINT `fk_costos_circuito` FOREIGN KEY (`id_circuito`) REFERENCES `circuitos_electricos` (`id_circuito`) ON DELETE CASCADE,
  CONSTRAINT `fk_costos_tarifa` FOREIGN KEY (`id_tarifa`) REFERENCES `tarifas_electricas` (`id_tarifa`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `calculos_costos`
--

LOCK TABLES `calculos_costos` WRITE;
/*!40000 ALTER TABLE `calculos_costos` DISABLE KEYS */;
INSERT INTO `calculos_costos` VALUES (1,2,1,'2026-09-01 00:00:00','2026-09-15 23:59:59',310.5000,665.09),(2,3,1,'2026-09-01 00:00:00','2026-09-15 23:59:59',485.2000,1039.30),(3,4,1,'2026-09-01 00:00:00','2026-09-15 23:59:59',507.6000,1087.28);
/*!40000 ALTER TABLE `calculos_costos` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_costos_insert` AFTER INSERT ON `calculos_costos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT calculos_costos | ID:', NEW.id_calculo_costo, ' | MXN:', NEW.monto_mxn), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_costos_update` AFTER UPDATE ON `calculos_costos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE calculos_costos | ID:', NEW.id_calculo_costo, ' | MXN:', OLD.monto_mxn, '->', NEW.monto_mxn), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_costos_delete` AFTER DELETE ON `calculos_costos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE calculos_costos | ID:', OLD.id_calculo_costo, ' | MXN:', OLD.monto_mxn), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `circuitos_electricos`
--

DROP TABLE IF EXISTS `circuitos_electricos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `circuitos_electricos` (
  `id_circuito` int NOT NULL AUTO_INCREMENT,
  `id_zona` int NOT NULL,
  `codigo_circuito` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `voltaje_nominal` decimal(5,2) DEFAULT '120.00',
  `amperaje_maximo` decimal(5,2) NOT NULL,
  PRIMARY KEY (`id_circuito`),
  UNIQUE KEY `codigo_circuito` (`codigo_circuito`),
  KEY `fk_circuitos_zona` (`id_zona`),
  CONSTRAINT `fk_circuitos_zona` FOREIGN KEY (`id_zona`) REFERENCES `zonas` (`id_zona`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `circuitos_electricos`
--

LOCK TABLES `circuitos_electricos` WRITE;
/*!40000 ALTER TABLE `circuitos_electricos` DISABLE KEYS */;
INSERT INTO `circuitos_electricos` VALUES (1,1,'CIR-TALLER-01',127.00,30.00),(2,2,'CIR-LABIOT-01',127.00,30.00),(3,2,'CIR-LABIOT-CLIMA',220.00,40.00),(4,3,'CIR-SITE-247',127.00,20.00),(5,4,'CIR-ADMIN-01',127.00,30.00);
/*!40000 ALTER TABLE `circuitos_electricos` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_circuitos_insert` AFTER INSERT ON `circuitos_electricos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT circuitos | ID:', NEW.id_circuito, ' | Cod:', NEW.codigo_circuito), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_circuitos_update` AFTER UPDATE ON `circuitos_electricos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE circuitos | ID:', NEW.id_circuito, ' | Cod:', NEW.codigo_circuito), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_circuitos_delete` AFTER DELETE ON `circuitos_electricos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE circuitos | ID:', OLD.id_circuito, ' | Cod:', OLD.codigo_circuito), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `edificios`
--

DROP TABLE IF EXISTS `edificios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `edificios` (
  `id_edificio` int NOT NULL AUTO_INCREMENT,
  `nombre_edificio` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `direccion` text COLLATE utf8mb4_unicode_ci,
  `superficie_m2` decimal(10,2) DEFAULT NULL,
  `tipo_inmueble` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_edificio`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `edificios`
--

LOCK TABLES `edificios` WRITE;
/*!40000 ALTER TABLE `edificios` DISABLE KEYS */;
INSERT INTO `edificios` VALUES (1,'Edificio de Ingeniería y Laboratorios A','Av. Universidad 1500, Campus Norte',1850.50,'Educativo'),(2,'Edificio Administrativo Central','Av. Universidad 1500, Plaza Principal',1200.00,'Administrativo');
/*!40000 ALTER TABLE `edificios` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_edificios_insert` AFTER INSERT ON `edificios` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT edificios | ID:', NEW.id_edificio, ' | Nombre:', NEW.nombre_edificio), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_edificios_update` AFTER UPDATE ON `edificios` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE edificios | ID:', NEW.id_edificio, ' | Nombre:', NEW.nombre_edificio), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_edificios_delete` AFTER DELETE ON `edificios` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE edificios | ID:', OLD.id_edificio, ' | Nombre:', OLD.nombre_edificio), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `equipos_electricos`
--

DROP TABLE IF EXISTS `equipos_electricos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `equipos_electricos` (
  `id_equipo` bigint NOT NULL AUTO_INCREMENT,
  `id_zona` int NOT NULL,
  `id_tipo_equipo` int NOT NULL,
  `nombre_equipo` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `potencia_nominal_w` decimal(8,2) NOT NULL,
  `es_consumo_critico` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id_equipo`),
  KEY `fk_equipos_zona` (`id_zona`),
  KEY `fk_equipos_tipo` (`id_tipo_equipo`),
  CONSTRAINT `fk_equipos_tipo` FOREIGN KEY (`id_tipo_equipo`) REFERENCES `tipos_equipo` (`id_tipo_equipo`) ON DELETE CASCADE,
  CONSTRAINT `fk_equipos_zona` FOREIGN KEY (`id_zona`) REFERENCES `zonas` (`id_zona`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `equipos_electricos`
--

LOCK TABLES `equipos_electricos` WRITE;
/*!40000 ALTER TABLE `equipos_electricos` DISABLE KEYS */;
INSERT INTO `equipos_electricos` VALUES (1,2,1,'Aire Acondicionado Inverter 24,000 BTU',2100.00,0),(2,2,2,'20 Estaciones de Trabajo Dell OptiPlex',3600.00,0),(3,3,2,'Rack Servidores Principales + Switch Core',1450.00,1),(4,1,4,'Bancos de Pruebas Electrónicas (10 mesas)',1800.00,0),(5,4,3,'Paneles LED Oficina Administrativa (24 pzas)',960.00,0);
/*!40000 ALTER TABLE `equipos_electricos` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_equipos_insert` AFTER INSERT ON `equipos_electricos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT equipos | ID:', NEW.id_equipo, ' | Equipo:', NEW.nombre_equipo), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_equipos_update` AFTER UPDATE ON `equipos_electricos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE equipos | ID:', NEW.id_equipo, ' | W:', NEW.potencia_nominal_w), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_equipos_delete` AFTER DELETE ON `equipos_electricos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE equipos | ID:', OLD.id_equipo, ' | Equipo:', OLD.nombre_equipo), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `factores_emision_co2`
--

DROP TABLE IF EXISTS `factores_emision_co2`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `factores_emision_co2` (
  `id_factor_co2` int NOT NULL AUTO_INCREMENT,
  `anio` int NOT NULL,
  `factor_kg_co2_kwh` decimal(8,5) NOT NULL,
  `fuente_oficial` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_factor_co2`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `factores_emision_co2`
--

LOCK TABLES `factores_emision_co2` WRITE;
/*!40000 ALTER TABLE `factores_emision_co2` DISABLE KEYS */;
INSERT INTO `factores_emision_co2` VALUES (1,2025,0.43500,'SEMARNAT / CRE - Factor de Emisión del Sistema Eléctrico Nacional'),(2,2026,0.42800,'SEMARNAT / CRE - Factor de Emisión del Sistema Eléctrico Nacional');
/*!40000 ALTER TABLE `factores_emision_co2` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_factores_co2_insert` AFTER INSERT ON `factores_emision_co2` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT factores_co2 | ID:', NEW.id_factor_co2, ' | Anio:', NEW.anio), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_factores_co2_update` AFTER UPDATE ON `factores_emision_co2` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE factores_co2 | ID:', NEW.id_factor_co2, ' | Factor:', NEW.factor_kg_co2_kwh), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_factores_co2_delete` AFTER DELETE ON `factores_emision_co2` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE factores_co2 | ID:', OLD.id_factor_co2, ' | Anio:', OLD.anio), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `indices_eficiencia`
--

DROP TABLE IF EXISTS `indices_eficiencia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `indices_eficiencia` (
  `id_indice` bigint NOT NULL AUTO_INCREMENT,
  `id_edificio` int NOT NULL,
  `periodo_mes_anio` varchar(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kwh_por_m2` decimal(8,4) NOT NULL,
  `puntaje_iee` decimal(5,2) NOT NULL,
  PRIMARY KEY (`id_indice`),
  KEY `fk_indices_edificio` (`id_edificio`),
  CONSTRAINT `fk_indices_edificio` FOREIGN KEY (`id_edificio`) REFERENCES `edificios` (`id_edificio`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `indices_eficiencia`
--

LOCK TABLES `indices_eficiencia` WRITE;
/*!40000 ALTER TABLE `indices_eficiencia` DISABLE KEYS */;
INSERT INTO `indices_eficiencia` VALUES (1,1,'2026-08',1.6500,74.50),(2,1,'2026-09',1.4080,86.20),(3,2,'2026-09',1.0330,91.00);
/*!40000 ALTER TABLE `indices_eficiencia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mantenimiento_nodos`
--

DROP TABLE IF EXISTS `mantenimiento_nodos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mantenimiento_nodos` (
  `id_mantenimiento` int NOT NULL AUTO_INCREMENT,
  `id_nodo` int NOT NULL,
  `fecha_mantenimiento` date NOT NULL,
  `tipo_intervencion` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `observaciones` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id_mantenimiento`),
  KEY `fk_mantenimiento_nodo` (`id_nodo`),
  CONSTRAINT `fk_mantenimiento_nodo` FOREIGN KEY (`id_nodo`) REFERENCES `nodos_esp32` (`id_nodo`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mantenimiento_nodos`
--

LOCK TABLES `mantenimiento_nodos` WRITE;
/*!40000 ALTER TABLE `mantenimiento_nodos` DISABLE KEYS */;
INSERT INTO `mantenimiento_nodos` VALUES (1,1,'2026-09-02','Calibración SCT-013','Ajuste con pinza amperimétrica Fluke de referencia; desviación menor al 1.2%.'),(2,4,'2026-09-14','Actualización Firmware OTA','Actualización a v1.2.4-mqtt y reemplazo de fuente 5V.');
/*!40000 ALTER TABLE `mantenimiento_nodos` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_mantenimiento_insert` AFTER INSERT ON `mantenimiento_nodos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT mantenimiento_nodos | ID:', NEW.id_mantenimiento, ' | NodoID:', NEW.id_nodo), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_mantenimiento_update` AFTER UPDATE ON `mantenimiento_nodos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE mantenimiento_nodos | ID:', NEW.id_mantenimiento, ' | Tipo:', NEW.tipo_intervencion), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `nodos_esp32`
--

DROP TABLE IF EXISTS `nodos_esp32`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `nodos_esp32` (
  `id_nodo` int NOT NULL AUTO_INCREMENT,
  `mac_address` varchar(17) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip_local` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `firmware_version` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado_nodo` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT 'online',
  `ultima_conexion` datetime DEFAULT NULL,
  PRIMARY KEY (`id_nodo`),
  UNIQUE KEY `mac_address` (`mac_address`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `nodos_esp32`
--

LOCK TABLES `nodos_esp32` WRITE;
/*!40000 ALTER TABLE `nodos_esp32` DISABLE KEYS */;
INSERT INTO `nodos_esp32` VALUES (1,'24:6F:28:A1:B2:01','192.168.10.101','v1.2.4-mqtt','online','2026-09-15 10:30:00'),(2,'24:6F:28:A1:B2:02','192.168.10.102','v1.2.4-mqtt','online','2026-09-15 02:30:00'),(3,'24:6F:28:A1:B2:03','192.168.10.103','v1.2.4-mqtt','online','2026-09-15 10:00:00'),(4,'24:6F:28:A1:B2:04','192.168.10.104','v1.1.9-mqtt','mantenimiento','2026-09-14 18:00:00');
/*!40000 ALTER TABLE `nodos_esp32` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_nodos_insert` AFTER INSERT ON `nodos_esp32` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT nodos_esp32 | ID:', NEW.id_nodo, ' | MAC:', NEW.mac_address), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_nodos_update` AFTER UPDATE ON `nodos_esp32` FOR EACH ROW BEGIN
    IF OLD.estado_nodo <> NEW.estado_nodo OR OLD.firmware_version <> NEW.firmware_version THEN
        INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
        VALUES (NULL, CONCAT('UPDATE nodos_esp32 | ID:', NEW.id_nodo, ' | Estado:', NEW.estado_nodo), '127.0.0.1');
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_nodos_delete` AFTER DELETE ON `nodos_esp32` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE nodos_esp32 | ID:', OLD.id_nodo, ' | MAC:', OLD.mac_address), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `pisos`
--

DROP TABLE IF EXISTS `pisos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pisos` (
  `id_piso` int NOT NULL AUTO_INCREMENT,
  `id_edificio` int NOT NULL,
  `numero_piso` int NOT NULL,
  `nombre_piso` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_piso`),
  KEY `fk_pisos_edificio` (`id_edificio`),
  CONSTRAINT `fk_pisos_edificio` FOREIGN KEY (`id_edificio`) REFERENCES `edificios` (`id_edificio`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pisos`
--

LOCK TABLES `pisos` WRITE;
/*!40000 ALTER TABLE `pisos` DISABLE KEYS */;
INSERT INTO `pisos` VALUES (1,1,0,'Planta Baja - Talleres'),(2,1,1,'Primer Nivel - Laboratorios de Cómputo e IoT'),(3,2,0,'Planta Baja - Atención y Dirección');
/*!40000 ALTER TABLE `pisos` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_pisos_insert` AFTER INSERT ON `pisos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT pisos | ID:', NEW.id_piso, ' | EdificioID:', NEW.id_edificio), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_pisos_update` AFTER UPDATE ON `pisos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE pisos | ID:', NEW.id_piso, ' | Piso:', NEW.numero_piso), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_pisos_delete` AFTER DELETE ON `pisos` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE pisos | ID:', OLD.id_piso, ' | EdificioID:', OLD.id_edificio), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `registro_emisiones_co2`
--

DROP TABLE IF EXISTS `registro_emisiones_co2`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registro_emisiones_co2` (
  `id_registro_emision` bigint NOT NULL AUTO_INCREMENT,
  `id_edificio` int NOT NULL,
  `id_factor_co2` int NOT NULL,
  `periodo_fecha` date NOT NULL,
  `total_kwh` decimal(10,4) NOT NULL,
  `kg_co2_equivalente` decimal(10,4) NOT NULL,
  PRIMARY KEY (`id_registro_emision`),
  KEY `fk_emisiones_edificio` (`id_edificio`),
  KEY `fk_emisiones_factor` (`id_factor_co2`),
  CONSTRAINT `fk_emisiones_edificio` FOREIGN KEY (`id_edificio`) REFERENCES `edificios` (`id_edificio`) ON DELETE CASCADE,
  CONSTRAINT `fk_emisiones_factor` FOREIGN KEY (`id_factor_co2`) REFERENCES `factores_emision_co2` (`id_factor_co2`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `registro_emisiones_co2`
--

LOCK TABLES `registro_emisiones_co2` WRITE;
/*!40000 ALTER TABLE `registro_emisiones_co2` DISABLE KEYS */;
INSERT INTO `registro_emisiones_co2` VALUES (1,1,2,'2026-09-15',1303.3000,557.8124),(2,2,2,'2026-09-15',620.0000,265.3600);
/*!40000 ALTER TABLE `registro_emisiones_co2` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_emisiones_co2_insert` AFTER INSERT ON `registro_emisiones_co2` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT registro_co2 | ID:', NEW.id_registro_emision, ' | kgCO2e:', NEW.kg_co2_equivalente), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_emisiones_co2_update` AFTER UPDATE ON `registro_emisiones_co2` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE registro_co2 | ID:', NEW.id_registro_emision, ' | kgCO2e:', NEW.kg_co2_equivalente), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_emisiones_co2_delete` AFTER DELETE ON `registro_emisiones_co2` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE registro_co2 | ID:', OLD.id_registro_emision), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `reglas_anomalias`
--

DROP TABLE IF EXISTS `reglas_anomalias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reglas_anomalias` (
  `id_regla` int NOT NULL AUTO_INCREMENT,
  `id_circuito` int DEFAULT NULL,
  `nombre_regla` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `umbral_kw_max` decimal(8,2) NOT NULL,
  `hora_inicio_permitida` time DEFAULT NULL,
  `hora_fin_permitida` time DEFAULT NULL,
  PRIMARY KEY (`id_regla`),
  KEY `fk_reglas_circuito` (`id_circuito`),
  CONSTRAINT `fk_reglas_circuito` FOREIGN KEY (`id_circuito`) REFERENCES `circuitos_electricos` (`id_circuito`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reglas_anomalias`
--

LOCK TABLES `reglas_anomalias` WRITE;
/*!40000 ALTER TABLE `reglas_anomalias` DISABLE KEYS */;
INSERT INTO `reglas_anomalias` VALUES (1,3,'Climatización encendida en madrugada',0.50,'07:00:00','21:00:00'),(2,2,'Sobrecarga en Laboratorio IoT',3.50,'07:00:00','22:00:00'),(3,NULL,'Consumo hormiga global nocturno',1.20,'06:00:00','22:00:00');
/*!40000 ALTER TABLE `reglas_anomalias` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_reglas_insert` AFTER INSERT ON `reglas_anomalias` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT reglas_anomalias | ID:', NEW.id_regla, ' | Regla:', NEW.nombre_regla), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_reglas_update` AFTER UPDATE ON `reglas_anomalias` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE reglas_anomalias | ID:', NEW.id_regla, ' | Umbral:', OLD.umbral_kw_max, '->', NEW.umbral_kw_max), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_reglas_delete` AFTER DELETE ON `reglas_anomalias` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE reglas_anomalias | ID:', OLD.id_regla, ' | Regla:', OLD.nombre_regla), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id_rol` int NOT NULL AUTO_INCREMENT,
  `nombre_rol` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id_rol`),
  UNIQUE KEY `nombre_rol` (`nombre_rol`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'Administrador','Acceso total a configuración, usuarios, tarifas y reglas.'),(2,'Técnico IoT','Gestión de nodos ESP32, calibración de sensores y atención de alertas.'),(3,'Directivo','Consulta de costos, reportes ejecutivos, SROI e Índice de Eficiencia.'),(4,'Auditor Ambiental','Seguimiento de huella de carbono (CO2e) y sustentabilidad.');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_roles_insert` AFTER INSERT ON `roles` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT roles | ID:', NEW.id_rol, ' | Rol:', NEW.nombre_rol), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_roles_update` AFTER UPDATE ON `roles` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE roles | ID:', NEW.id_rol, ' | Rol:', OLD.nombre_rol, '->', NEW.nombre_rol), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_roles_delete` AFTER DELETE ON `roles` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE roles | ID:', OLD.id_rol, ' | Rol:', OLD.nombre_rol), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `sensores_corriente`
--

DROP TABLE IF EXISTS `sensores_corriente`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sensores_corriente` (
  `id_sensor` int NOT NULL AUTO_INCREMENT,
  `id_nodo` int NOT NULL,
  `id_circuito` int NOT NULL,
  `modelo_sensor` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `factor_calibracion` decimal(8,4) DEFAULT '1.0000',
  PRIMARY KEY (`id_sensor`),
  KEY `fk_sensores_nodo` (`id_nodo`),
  KEY `fk_sensores_circuito` (`id_circuito`),
  CONSTRAINT `fk_sensores_circuito` FOREIGN KEY (`id_circuito`) REFERENCES `circuitos_electricos` (`id_circuito`) ON DELETE CASCADE,
  CONSTRAINT `fk_sensores_nodo` FOREIGN KEY (`id_nodo`) REFERENCES `nodos_esp32` (`id_nodo`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sensores_corriente`
--

LOCK TABLES `sensores_corriente` WRITE;
/*!40000 ALTER TABLE `sensores_corriente` DISABLE KEYS */;
INSERT INTO `sensores_corriente` VALUES (1,1,1,'SCT-013-030 (30A/1V)',1.0120),(2,2,2,'SCT-013-030 (30A/1V)',0.9985),(3,2,3,'SCT-013-050 (50A/1V)',1.0050),(4,3,4,'SCT-013-030 (30A/1V)',1.0000),(5,4,5,'SCT-013-030 (30A/1V)',1.0150);
/*!40000 ALTER TABLE `sensores_corriente` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_sensores_insert` AFTER INSERT ON `sensores_corriente` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT sensores | ID:', NEW.id_sensor, ' | Modelo:', NEW.modelo_sensor), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_sensores_update` AFTER UPDATE ON `sensores_corriente` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE sensores | ID:', NEW.id_sensor, ' | Calib:', NEW.factor_calibracion), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_sensores_delete` AFTER DELETE ON `sensores_corriente` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE sensores | ID:', OLD.id_sensor, ' | Modelo:', OLD.modelo_sensor), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tarifas_electricas`
--

DROP TABLE IF EXISTS `tarifas_electricas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tarifas_electricas` (
  `id_tarifa` int NOT NULL AUTO_INCREMENT,
  `nombre_tarifa` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `costo_kwh_base` decimal(8,4) NOT NULL,
  `costo_kwh_intermedio` decimal(8,4) NOT NULL,
  `costo_kwh_punta` decimal(8,4) NOT NULL,
  `vigencia_inicio` date NOT NULL,
  PRIMARY KEY (`id_tarifa`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tarifas_electricas`
--

LOCK TABLES `tarifas_electricas` WRITE;
/*!40000 ALTER TABLE `tarifas_electricas` DISABLE KEYS */;
INSERT INTO `tarifas_electricas` VALUES (1,'CFE GDMTH - Región Central',1.3850,2.1420,2.8950,'2026-09-01'),(2,'CFE GDMTO - Tarifa Ordinaria',1.9540,1.9540,1.9540,'2026-09-01');
/*!40000 ALTER TABLE `tarifas_electricas` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_tarifas_insert` AFTER INSERT ON `tarifas_electricas` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT tarifas | ID:', NEW.id_tarifa, ' | Tarifa:', NEW.nombre_tarifa), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_tarifas_update` AFTER UPDATE ON `tarifas_electricas` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE tarifas | ID:', NEW.id_tarifa, ' | Base:', OLD.costo_kwh_base, '->', NEW.costo_kwh_base), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_tarifas_delete` AFTER DELETE ON `tarifas_electricas` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE tarifas | ID:', OLD.id_tarifa, ' | Tarifa:', OLD.nombre_tarifa), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `telemetria_agregada_diaria`
--

DROP TABLE IF EXISTS `telemetria_agregada_diaria`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `telemetria_agregada_diaria` (
  `id_agregado_dia` bigint NOT NULL AUTO_INCREMENT,
  `id_sensor` int NOT NULL,
  `fecha` date NOT NULL,
  `kwh_total_dia` decimal(10,4) NOT NULL,
  `kwh_horario_operativo` decimal(10,4) NOT NULL,
  `kwh_horario_no_operativo` decimal(10,4) NOT NULL,
  PRIMARY KEY (`id_agregado_dia`),
  KEY `fk_agregado_dia_sensor` (`id_sensor`),
  CONSTRAINT `fk_agregado_dia_sensor` FOREIGN KEY (`id_sensor`) REFERENCES `sensores_corriente` (`id_sensor`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `telemetria_agregada_diaria`
--

LOCK TABLES `telemetria_agregada_diaria` WRITE;
/*!40000 ALTER TABLE `telemetria_agregada_diaria` DISABLE KEYS */;
INSERT INTO `telemetria_agregada_diaria` VALUES (1,2,'2026-09-14',22.4500,19.8000,2.6500),(2,3,'2026-09-14',34.1000,20.5000,13.6000),(3,4,'2026-09-14',33.8400,16.9200,16.9200);
/*!40000 ALTER TABLE `telemetria_agregada_diaria` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_agregada_dia_insert` AFTER INSERT ON `telemetria_agregada_diaria` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT agregada_diaria | ID:', NEW.id_agregado_dia, ' | Fecha:', NEW.fecha), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_agregada_dia_update` AFTER UPDATE ON `telemetria_agregada_diaria` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE agregada_diaria | ID:', NEW.id_agregado_dia, ' | kWh:', NEW.kwh_total_dia), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_agregada_dia_delete` AFTER DELETE ON `telemetria_agregada_diaria` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE agregada_diaria | ID:', OLD.id_agregado_dia, ' | Fecha:', OLD.fecha), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `telemetria_agregada_horaria`
--

DROP TABLE IF EXISTS `telemetria_agregada_horaria`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `telemetria_agregada_horaria` (
  `id_agregado_hora` bigint NOT NULL AUTO_INCREMENT,
  `id_sensor` int NOT NULL,
  `fecha_hora` datetime NOT NULL,
  `kwh_total` decimal(10,4) NOT NULL,
  `kw_promedio` decimal(8,4) NOT NULL,
  `kw_maximo` decimal(8,4) NOT NULL,
  PRIMARY KEY (`id_agregado_hora`),
  KEY `fk_agregado_hora_sensor` (`id_sensor`),
  CONSTRAINT `fk_agregado_hora_sensor` FOREIGN KEY (`id_sensor`) REFERENCES `sensores_corriente` (`id_sensor`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `telemetria_agregada_horaria`
--

LOCK TABLES `telemetria_agregada_horaria` WRITE;
/*!40000 ALTER TABLE `telemetria_agregada_horaria` DISABLE KEYS */;
INSERT INTO `telemetria_agregada_horaria` VALUES (1,2,'2026-09-15 09:00:00',1.7850,1.7850,2.1200),(2,2,'2026-09-15 10:00:00',1.8120,1.8120,2.2500),(3,3,'2026-09-15 02:00:00',1.9500,1.9500,2.0900),(4,4,'2026-09-15 10:00:00',1.4100,1.4100,1.4800);
/*!40000 ALTER TABLE `telemetria_agregada_horaria` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_agregada_hora_insert` AFTER INSERT ON `telemetria_agregada_horaria` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT agregada_horaria | ID:', NEW.id_agregado_hora, ' | kWh:', NEW.kwh_total), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_agregada_hora_update` AFTER UPDATE ON `telemetria_agregada_horaria` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE agregada_horaria | ID:', NEW.id_agregado_hora, ' | kWh:', NEW.kwh_total), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_agregada_hora_delete` AFTER DELETE ON `telemetria_agregada_horaria` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE agregada_horaria | ID:', OLD.id_agregado_hora), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `telemetria_lecturas`
--

DROP TABLE IF EXISTS `telemetria_lecturas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `telemetria_lecturas` (
  `id_lectura` bigint NOT NULL AUTO_INCREMENT,
  `id_sensor` int NOT NULL,
  `timestamp_lectura` datetime NOT NULL,
  `corriente_rms` decimal(8,3) NOT NULL,
  `potencia_activa_kw` decimal(8,4) NOT NULL,
  `energia_kwh` decimal(10,5) NOT NULL,
  PRIMARY KEY (`id_lectura`),
  KEY `fk_lecturas_sensor` (`id_sensor`),
  CONSTRAINT `fk_lecturas_sensor` FOREIGN KEY (`id_sensor`) REFERENCES `sensores_corriente` (`id_sensor`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `telemetria_lecturas`
--

LOCK TABLES `telemetria_lecturas` WRITE;
/*!40000 ALTER TABLE `telemetria_lecturas` DISABLE KEYS */;
INSERT INTO `telemetria_lecturas` VALUES (1,2,'2026-09-15 10:00:00',14.200,1.8034,0.03010),(2,2,'2026-09-15 10:01:00',14.350,1.8225,0.03040),(3,3,'2026-09-15 10:00:00',9.500,2.0900,0.03480),(4,3,'2026-09-15 02:30:00',8.900,1.9580,0.03260),(5,4,'2026-09-15 10:00:00',11.100,1.4097,0.02350);
/*!40000 ALTER TABLE `telemetria_lecturas` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_telemetria_insert` AFTER INSERT ON `telemetria_lecturas` FOR EACH ROW BEGIN
    DECLARE v_id_circuito INT;
    DECLARE v_id_regla INT;

    -- Actualizar heartbeat del ESP32
    UPDATE nodos_esp32 n
    INNER JOIN sensores_corriente s ON n.id_nodo = s.id_nodo
    SET n.ultima_conexion = NEW.timestamp_lectura,
        n.estado_nodo = 'online'
    WHERE s.id_sensor = NEW.id_sensor;

    -- Evaluar anomalía
    SELECT id_circuito INTO v_id_circuito
    FROM sensores_corriente WHERE id_sensor = NEW.id_sensor LIMIT 1;

    SELECT id_regla INTO v_id_regla
    FROM reglas_anomalias
    WHERE (id_circuito = v_id_circuito OR id_circuito IS NULL)
      AND NEW.potencia_activa_kw > umbral_kw_max
      AND (hora_inicio_permitida IS NULL OR hora_fin_permitida IS NULL
           OR TIME(NEW.timestamp_lectura) < hora_inicio_permitida
           OR TIME(NEW.timestamp_lectura) > hora_fin_permitida)
    LIMIT 1;

    IF v_id_regla IS NOT NULL THEN
        INSERT INTO alertas_anomalias (id_regla, id_sensor, timestamp_alerta, valor_medido_kw, estado_alerta)
        VALUES (v_id_regla, NEW.id_sensor, NEW.timestamp_lectura, NEW.potencia_activa_kw, 'nueva');
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_telemetria_update` AFTER UPDATE ON `telemetria_lecturas` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE telemetria_lecturas | ID:', NEW.id_lectura, ' | kW:', OLD.potencia_activa_kw, '->', NEW.potencia_activa_kw), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_telemetria_delete` AFTER DELETE ON `telemetria_lecturas` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE telemetria_lecturas | ID:', OLD.id_lectura, ' | SensorID:', OLD.id_sensor), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tipos_equipo`
--

DROP TABLE IF EXISTS `tipos_equipo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tipos_equipo` (
  `id_tipo_equipo` int NOT NULL AUTO_INCREMENT,
  `categoria` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id_tipo_equipo`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tipos_equipo`
--

LOCK TABLES `tipos_equipo` WRITE;
/*!40000 ALTER TABLE `tipos_equipo` DISABLE KEYS */;
INSERT INTO `tipos_equipo` VALUES (1,'Climatización','Aires acondicionados tipo Mini-Split y sistemas HVAC'),(2,'Cómputo y Redes','Computadoras de escritorio, monitores, switches y servidores'),(3,'Iluminación','Luminarias LED institucionales de techo'),(4,'Instrumentación','Osciloscopios, fuentes de poder y cautines de laboratorio');
/*!40000 ALTER TABLE `tipos_equipo` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_tipos_equipo_insert` AFTER INSERT ON `tipos_equipo` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT tipos_equipo | ID:', NEW.id_tipo_equipo, ' | Cat:', NEW.categoria), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_tipos_equipo_update` AFTER UPDATE ON `tipos_equipo` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE tipos_equipo | ID:', NEW.id_tipo_equipo, ' | Cat:', NEW.categoria), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_tipos_equipo_delete` AFTER DELETE ON `tipos_equipo` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE tipos_equipo | ID:', OLD.id_tipo_equipo, ' | Cat:', OLD.categoria), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `usuario_roles`
--

DROP TABLE IF EXISTS `usuario_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario_roles` (
  `id_usuario_rol` bigint NOT NULL AUTO_INCREMENT,
  `id_usuario` bigint NOT NULL,
  `id_rol` int NOT NULL,
  `fecha_asignacion` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario_rol`),
  KEY `fk_useroles_usuario` (`id_usuario`),
  KEY `fk_useroles_rol` (`id_rol`),
  CONSTRAINT `fk_useroles_rol` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id_rol`) ON DELETE CASCADE,
  CONSTRAINT `fk_useroles_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario_roles`
--

LOCK TABLES `usuario_roles` WRITE;
/*!40000 ALTER TABLE `usuario_roles` DISABLE KEYS */;
INSERT INTO `usuario_roles` VALUES (1,1,1,'2026-12-10 23:24:29'),(2,2,3,'2026-12-10 23:24:29'),(3,3,2,'2026-12-10 23:24:29'),(4,4,4,'2026-12-10 23:24:29'),(5,5,2,'2026-12-10 23:24:29'),(6,6,1,'2026-12-10 23:24:29');
/*!40000 ALTER TABLE `usuario_roles` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_usuario_roles_insert` AFTER INSERT ON `usuario_roles` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NEW.id_usuario, CONCAT('INSERT usuario_roles | ID:', NEW.id_usuario_rol, ' | RolID:', NEW.id_rol), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_usuario_roles_update` AFTER UPDATE ON `usuario_roles` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NEW.id_usuario, CONCAT('UPDATE usuario_roles | ID:', NEW.id_usuario_rol, ' | RolID:', OLD.id_rol, '->', NEW.id_rol), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_usuario_roles_delete` AFTER DELETE ON `usuario_roles` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE usuario_roles | ID:', OLD.id_usuario_rol, ' | UserID:', OLD.id_usuario), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuarios` (
  `id_usuario` bigint NOT NULL AUTO_INCREMENT,
  `nombre_completo` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT 'activo',
  `fecha_creacion` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuarios`
--

LOCK TABLES `usuarios` WRITE;
/*!40000 ALTER TABLE `usuarios` DISABLE KEYS */;
INSERT INTO `usuarios` VALUES (1,'Ricardo Gadiel Bobadilla Gabriel','ricardo.bobadilla@bitwatt.mx','$2b$12$eImiTXuWVxfM37uY4JANjQ==','activo','2026-12-10 23:24:29'),(2,'Margaret Isabela Rojas de Leon','margaret.rojas@bitwatt.mx','$2b$12$eImiTXuWVxfM37uY4JANjQ==','activo','2026-12-10 23:24:29'),(3,'Mario Banda Sánchez','mario.banda@bitwatt.mx','$2b$12$eImiTXuWVxfM37uY4JANjQ==','activo','2026-12-10 23:24:29'),(4,'Vanessa Vergara Domínguez','vanessa.vergara@bitwatt.mx','$2b$12$eImiTXuWVxfM37uY4JANjQ==','activo','2026-12-10 23:24:29'),(5,'Harold Alexis Ramírez Peralta','harold.ramirez@bitwatt.mx','$2b$12$eImiTXuWVxfM37uY4JANjQ==','activo','2026-12-10 23:24:29'),(6,'Jhonatan Eliel Ibarra Gonzales','jhonatan.ibarra@bitwatt.mx','$2b$12$eImiTXuWVxfM37uY4JANjQ==','activo','2026-12-10 23:24:29');
/*!40000 ALTER TABLE `usuarios` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_usuarios_insert` AFTER INSERT ON `usuarios` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NEW.id_usuario, CONCAT('INSERT usuarios | ID:', NEW.id_usuario, ' | Email:', NEW.email), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_usuarios_update` AFTER UPDATE ON `usuarios` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NEW.id_usuario, CONCAT('UPDATE usuarios | ID:', NEW.id_usuario, ' | Estado:', OLD.estado, '->', NEW.estado), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_usuarios_delete` AFTER DELETE ON `usuarios` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE usuarios | ID:', OLD.id_usuario, ' | Email:', OLD.email), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `vw_acciones_mitigacion`
--

DROP TABLE IF EXISTS `vw_acciones_mitigacion`;
/*!50001 DROP VIEW IF EXISTS `vw_acciones_mitigacion`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_acciones_mitigacion` AS SELECT 
 1 AS `id_accion`,
 1 AS `id_alerta`,
 1 AS `alerta_atendida`,
 1 AS `tecnico_responsable`,
 1 AS `descripcion_accion`,
 1 AS `fecha_atencion`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_alertas_anomalias`
--

DROP TABLE IF EXISTS `vw_alertas_anomalias`;
/*!50001 DROP VIEW IF EXISTS `vw_alertas_anomalias`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_alertas_anomalias` AS SELECT 
 1 AS `id_alerta`,
 1 AS `timestamp_alerta`,
 1 AS `nombre_regla`,
 1 AS `codigo_circuito`,
 1 AS `nombre_zona`,
 1 AS `limite_kw`,
 1 AS `valor_medido_kw`,
 1 AS `exceso_kw`,
 1 AS `estado_alerta`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_auditoria_logs`
--

DROP TABLE IF EXISTS `vw_auditoria_logs`;
/*!50001 DROP VIEW IF EXISTS `vw_auditoria_logs`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_auditoria_logs` AS SELECT 
 1 AS `id_log`,
 1 AS `timestamp_evento`,
 1 AS `usuario`,
 1 AS `accion`,
 1 AS `ip_origen`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_calculos_costos`
--

DROP TABLE IF EXISTS `vw_calculos_costos`;
/*!50001 DROP VIEW IF EXISTS `vw_calculos_costos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_calculos_costos` AS SELECT 
 1 AS `id_calculo_costo`,
 1 AS `nombre_edificio`,
 1 AS `nombre_zona`,
 1 AS `codigo_circuito`,
 1 AS `nombre_tarifa`,
 1 AS `periodo_inicio`,
 1 AS `periodo_fin`,
 1 AS `kwh_consumidos`,
 1 AS `monto_mxn`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_circuitos_electricos`
--

DROP TABLE IF EXISTS `vw_circuitos_electricos`;
/*!50001 DROP VIEW IF EXISTS `vw_circuitos_electricos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_circuitos_electricos` AS SELECT 
 1 AS `id_circuito`,
 1 AS `codigo_circuito`,
 1 AS `nombre_edificio`,
 1 AS `nombre_zona`,
 1 AS `voltaje_nominal`,
 1 AS `amperaje_maximo`,
 1 AS `capacidad_maxima_kw`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_edificios`
--

DROP TABLE IF EXISTS `vw_edificios`;
/*!50001 DROP VIEW IF EXISTS `vw_edificios`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_edificios` AS SELECT 
 1 AS `id_edificio`,
 1 AS `nombre_edificio`,
 1 AS `direccion`,
 1 AS `superficie_m2`,
 1 AS `tipo_inmueble`,
 1 AS `total_pisos`,
 1 AS `total_zonas`,
 1 AS `total_circuitos`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_equipos_electricos`
--

DROP TABLE IF EXISTS `vw_equipos_electricos`;
/*!50001 DROP VIEW IF EXISTS `vw_equipos_electricos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_equipos_electricos` AS SELECT 
 1 AS `id_equipo`,
 1 AS `nombre_equipo`,
 1 AS `tipo_equipo`,
 1 AS `nombre_edificio`,
 1 AS `nombre_zona`,
 1 AS `potencia_nominal_w`,
 1 AS `potencia_nominal_kw`,
 1 AS `consumo_critico`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_factores_emision_co2`
--

DROP TABLE IF EXISTS `vw_factores_emision_co2`;
/*!50001 DROP VIEW IF EXISTS `vw_factores_emision_co2`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_factores_emision_co2` AS SELECT 
 1 AS `id_factor_co2`,
 1 AS `anio`,
 1 AS `factor_kg_co2_kwh`,
 1 AS `fuente_oficial`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_indices_eficiencia`
--

DROP TABLE IF EXISTS `vw_indices_eficiencia`;
/*!50001 DROP VIEW IF EXISTS `vw_indices_eficiencia`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_indices_eficiencia` AS SELECT 
 1 AS `id_indice`,
 1 AS `nombre_edificio`,
 1 AS `superficie_m2`,
 1 AS `periodo_mes_anio`,
 1 AS `kwh_por_m2`,
 1 AS `puntaje_iee`,
 1 AS `nivel_eficiencia`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_mantenimiento_nodos`
--

DROP TABLE IF EXISTS `vw_mantenimiento_nodos`;
/*!50001 DROP VIEW IF EXISTS `vw_mantenimiento_nodos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_mantenimiento_nodos` AS SELECT 
 1 AS `id_mantenimiento`,
 1 AS `nodo_esp32`,
 1 AS `ip_local`,
 1 AS `fecha_mantenimiento`,
 1 AS `tipo_intervencion`,
 1 AS `observaciones`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_nodos_esp32`
--

DROP TABLE IF EXISTS `vw_nodos_esp32`;
/*!50001 DROP VIEW IF EXISTS `vw_nodos_esp32`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_nodos_esp32` AS SELECT 
 1 AS `id_nodo`,
 1 AS `mac_address`,
 1 AS `ip_local`,
 1 AS `firmware_version`,
 1 AS `estado_nodo`,
 1 AS `ultima_conexion`,
 1 AS `sensores_conectados`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_pisos`
--

DROP TABLE IF EXISTS `vw_pisos`;
/*!50001 DROP VIEW IF EXISTS `vw_pisos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_pisos` AS SELECT 
 1 AS `id_piso`,
 1 AS `nombre_edificio`,
 1 AS `numero_piso`,
 1 AS `nombre_piso`,
 1 AS `total_zonas`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_registro_emisiones_co2`
--

DROP TABLE IF EXISTS `vw_registro_emisiones_co2`;
/*!50001 DROP VIEW IF EXISTS `vw_registro_emisiones_co2`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_registro_emisiones_co2` AS SELECT 
 1 AS `id_registro_emision`,
 1 AS `nombre_edificio`,
 1 AS `periodo_fecha`,
 1 AS `total_kwh`,
 1 AS `factor_kg_co2_kwh`,
 1 AS `kg_co2_equivalente`,
 1 AS `toneladas_co2e`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_reglas_anomalias`
--

DROP TABLE IF EXISTS `vw_reglas_anomalias`;
/*!50001 DROP VIEW IF EXISTS `vw_reglas_anomalias`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_reglas_anomalias` AS SELECT 
 1 AS `id_regla`,
 1 AS `nombre_regla`,
 1 AS `alcance_circuito`,
 1 AS `umbral_kw_max`,
 1 AS `hora_inicio_permitida`,
 1 AS `hora_fin_permitida`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_roles`
--

DROP TABLE IF EXISTS `vw_roles`;
/*!50001 DROP VIEW IF EXISTS `vw_roles`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_roles` AS SELECT 
 1 AS `id_rol`,
 1 AS `nombre_rol`,
 1 AS `descripcion`,
 1 AS `total_usuarios`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_sensores_corriente`
--

DROP TABLE IF EXISTS `vw_sensores_corriente`;
/*!50001 DROP VIEW IF EXISTS `vw_sensores_corriente`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_sensores_corriente` AS SELECT 
 1 AS `id_sensor`,
 1 AS `modelo_sensor`,
 1 AS `factor_calibracion`,
 1 AS `nodo_esp32`,
 1 AS `estado_nodo`,
 1 AS `codigo_circuito`,
 1 AS `nombre_zona`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_tarifas_electricas`
--

DROP TABLE IF EXISTS `vw_tarifas_electricas`;
/*!50001 DROP VIEW IF EXISTS `vw_tarifas_electricas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_tarifas_electricas` AS SELECT 
 1 AS `id_tarifa`,
 1 AS `nombre_tarifa`,
 1 AS `costo_kwh_base`,
 1 AS `costo_kwh_intermedio`,
 1 AS `costo_kwh_punta`,
 1 AS `tarifa_promedio_kwh`,
 1 AS `vigencia_inicio`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_telemetria_agregada_diaria`
--

DROP TABLE IF EXISTS `vw_telemetria_agregada_diaria`;
/*!50001 DROP VIEW IF EXISTS `vw_telemetria_agregada_diaria`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_telemetria_agregada_diaria` AS SELECT 
 1 AS `id_agregado_dia`,
 1 AS `fecha`,
 1 AS `codigo_circuito`,
 1 AS `nombre_zona`,
 1 AS `kwh_total_dia`,
 1 AS `kwh_horario_operativo`,
 1 AS `kwh_horario_no_operativo`,
 1 AS `porcentaje_consumo_hormiga`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_telemetria_agregada_horaria`
--

DROP TABLE IF EXISTS `vw_telemetria_agregada_horaria`;
/*!50001 DROP VIEW IF EXISTS `vw_telemetria_agregada_horaria`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_telemetria_agregada_horaria` AS SELECT 
 1 AS `id_agregado_hora`,
 1 AS `fecha_hora`,
 1 AS `codigo_circuito`,
 1 AS `nombre_zona`,
 1 AS `kwh_total`,
 1 AS `kw_promedio`,
 1 AS `kw_maximo`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_telemetria_lecturas`
--

DROP TABLE IF EXISTS `vw_telemetria_lecturas`;
/*!50001 DROP VIEW IF EXISTS `vw_telemetria_lecturas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_telemetria_lecturas` AS SELECT 
 1 AS `id_lectura`,
 1 AS `timestamp_lectura`,
 1 AS `nombre_edificio`,
 1 AS `nombre_zona`,
 1 AS `codigo_circuito`,
 1 AS `modelo_sensor`,
 1 AS `corriente_rms`,
 1 AS `potencia_activa_kw`,
 1 AS `energia_kwh`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_tipos_equipo`
--

DROP TABLE IF EXISTS `vw_tipos_equipo`;
/*!50001 DROP VIEW IF EXISTS `vw_tipos_equipo`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_tipos_equipo` AS SELECT 
 1 AS `id_tipo_equipo`,
 1 AS `categoria`,
 1 AS `descripcion`,
 1 AS `cantidad_equipos`,
 1 AS `potencia_total_w`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_usuario_roles`
--

DROP TABLE IF EXISTS `vw_usuario_roles`;
/*!50001 DROP VIEW IF EXISTS `vw_usuario_roles`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_usuario_roles` AS SELECT 
 1 AS `id_usuario_rol`,
 1 AS `usuario`,
 1 AS `email`,
 1 AS `rol`,
 1 AS `fecha_asignacion`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_usuarios`
--

DROP TABLE IF EXISTS `vw_usuarios`;
/*!50001 DROP VIEW IF EXISTS `vw_usuarios`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_usuarios` AS SELECT 
 1 AS `id_usuario`,
 1 AS `nombre_completo`,
 1 AS `email`,
 1 AS `estado`,
 1 AS `fecha_creacion`,
 1 AS `roles_asignados`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_zonas`
--

DROP TABLE IF EXISTS `vw_zonas`;
/*!50001 DROP VIEW IF EXISTS `vw_zonas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_zonas` AS SELECT 
 1 AS `id_zona`,
 1 AS `nombre_edificio`,
 1 AS `nombre_piso`,
 1 AS `nombre_zona`,
 1 AS `capacidad_personas`,
 1 AS `carga_instalada_watts`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `zonas`
--

DROP TABLE IF EXISTS `zonas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `zonas` (
  `id_zona` int NOT NULL AUTO_INCREMENT,
  `id_piso` int NOT NULL,
  `nombre_zona` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `capacidad_personas` int DEFAULT NULL,
  PRIMARY KEY (`id_zona`),
  KEY `fk_zonas_piso` (`id_piso`),
  CONSTRAINT `fk_zonas_piso` FOREIGN KEY (`id_piso`) REFERENCES `pisos` (`id_piso`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `zonas`
--

LOCK TABLES `zonas` WRITE;
/*!40000 ALTER TABLE `zonas` DISABLE KEYS */;
INSERT INTO `zonas` VALUES (1,1,'Taller de Electrónica y Prototipado',35),(2,2,'Laboratorio de Redes e IoT',40),(3,2,'Sala de Servidores y Telecomunicaciones',5),(4,3,'Oficinas Administrativas Generales',25);
/*!40000 ALTER TABLE `zonas` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_zonas_insert` AFTER INSERT ON `zonas` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('INSERT zonas | ID:', NEW.id_zona, ' | Zona:', NEW.nombre_zona), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_zonas_update` AFTER UPDATE ON `zonas` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('UPDATE zonas | ID:', NEW.id_zona, ' | Zona:', NEW.nombre_zona), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_zonas_delete` AFTER DELETE ON `zonas` FOR EACH ROW BEGIN
    INSERT INTO auditoria_logs (id_usuario, accion, ip_origen)
    VALUES (NULL, CONCAT('DELETE zonas | ID:', OLD.id_zona, ' | Zona:', OLD.nombre_zona), '127.0.0.1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Dumping events for database 'bitwatt_db'
--

--
-- Dumping routines for database 'bitwatt_db'
--

--
-- Final view structure for view `vw_acciones_mitigacion`
--

/*!50001 DROP VIEW IF EXISTS `vw_acciones_mitigacion`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_acciones_mitigacion` AS select `am`.`id_accion` AS `id_accion`,`am`.`id_alerta` AS `id_alerta`,`r`.`nombre_regla` AS `alerta_atendida`,`u`.`nombre_completo` AS `tecnico_responsable`,`am`.`descripcion_accion` AS `descripcion_accion`,`am`.`fecha_atencion` AS `fecha_atencion` from (((`acciones_mitigacion` `am` join `alertas_anomalias` `a` on((`am`.`id_alerta` = `a`.`id_alerta`))) join `reglas_anomalias` `r` on((`a`.`id_regla` = `r`.`id_regla`))) join `usuarios` `u` on((`am`.`id_usuario` = `u`.`id_usuario`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_alertas_anomalias`
--

/*!50001 DROP VIEW IF EXISTS `vw_alertas_anomalias`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_alertas_anomalias` AS select `a`.`id_alerta` AS `id_alerta`,`a`.`timestamp_alerta` AS `timestamp_alerta`,`r`.`nombre_regla` AS `nombre_regla`,`c`.`codigo_circuito` AS `codigo_circuito`,`z`.`nombre_zona` AS `nombre_zona`,`r`.`umbral_kw_max` AS `limite_kw`,`a`.`valor_medido_kw` AS `valor_medido_kw`,round((`a`.`valor_medido_kw` - `r`.`umbral_kw_max`),4) AS `exceso_kw`,`a`.`estado_alerta` AS `estado_alerta` from ((((`alertas_anomalias` `a` join `reglas_anomalias` `r` on((`a`.`id_regla` = `r`.`id_regla`))) join `sensores_corriente` `s` on((`a`.`id_sensor` = `s`.`id_sensor`))) join `circuitos_electricos` `c` on((`s`.`id_circuito` = `c`.`id_circuito`))) join `zonas` `z` on((`c`.`id_zona` = `z`.`id_zona`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_auditoria_logs`
--

/*!50001 DROP VIEW IF EXISTS `vw_auditoria_logs`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_auditoria_logs` AS select `al`.`id_log` AS `id_log`,`al`.`timestamp_evento` AS `timestamp_evento`,coalesce(`u`.`nombre_completo`,'Sistema / Proceso Automático') AS `usuario`,`al`.`accion` AS `accion`,`al`.`ip_origen` AS `ip_origen` from (`auditoria_logs` `al` left join `usuarios` `u` on((`al`.`id_usuario` = `u`.`id_usuario`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_calculos_costos`
--

/*!50001 DROP VIEW IF EXISTS `vw_calculos_costos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_calculos_costos` AS select `cc`.`id_calculo_costo` AS `id_calculo_costo`,`e`.`nombre_edificio` AS `nombre_edificio`,`z`.`nombre_zona` AS `nombre_zona`,`c`.`codigo_circuito` AS `codigo_circuito`,`t`.`nombre_tarifa` AS `nombre_tarifa`,`cc`.`periodo_inicio` AS `periodo_inicio`,`cc`.`periodo_fin` AS `periodo_fin`,`cc`.`kwh_consumidos` AS `kwh_consumidos`,`cc`.`monto_mxn` AS `monto_mxn` from (((((`calculos_costos` `cc` join `circuitos_electricos` `c` on((`cc`.`id_circuito` = `c`.`id_circuito`))) join `zonas` `z` on((`c`.`id_zona` = `z`.`id_zona`))) join `pisos` `p` on((`z`.`id_piso` = `p`.`id_piso`))) join `edificios` `e` on((`p`.`id_edificio` = `e`.`id_edificio`))) join `tarifas_electricas` `t` on((`cc`.`id_tarifa` = `t`.`id_tarifa`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_circuitos_electricos`
--

/*!50001 DROP VIEW IF EXISTS `vw_circuitos_electricos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_circuitos_electricos` AS select `c`.`id_circuito` AS `id_circuito`,`c`.`codigo_circuito` AS `codigo_circuito`,`e`.`nombre_edificio` AS `nombre_edificio`,`z`.`nombre_zona` AS `nombre_zona`,`c`.`voltaje_nominal` AS `voltaje_nominal`,`c`.`amperaje_maximo` AS `amperaje_maximo`,round(((`c`.`voltaje_nominal` * `c`.`amperaje_maximo`) / 1000),2) AS `capacidad_maxima_kw` from (((`circuitos_electricos` `c` join `zonas` `z` on((`c`.`id_zona` = `z`.`id_zona`))) join `pisos` `p` on((`z`.`id_piso` = `p`.`id_piso`))) join `edificios` `e` on((`p`.`id_edificio` = `e`.`id_edificio`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_edificios`
--

/*!50001 DROP VIEW IF EXISTS `vw_edificios`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_edificios` AS select `e`.`id_edificio` AS `id_edificio`,`e`.`nombre_edificio` AS `nombre_edificio`,`e`.`direccion` AS `direccion`,`e`.`superficie_m2` AS `superficie_m2`,`e`.`tipo_inmueble` AS `tipo_inmueble`,count(distinct `p`.`id_piso`) AS `total_pisos`,count(distinct `z`.`id_zona`) AS `total_zonas`,count(distinct `c`.`id_circuito`) AS `total_circuitos` from (((`edificios` `e` left join `pisos` `p` on((`e`.`id_edificio` = `p`.`id_edificio`))) left join `zonas` `z` on((`p`.`id_piso` = `z`.`id_piso`))) left join `circuitos_electricos` `c` on((`z`.`id_zona` = `c`.`id_zona`))) group by `e`.`id_edificio`,`e`.`nombre_edificio`,`e`.`direccion`,`e`.`superficie_m2`,`e`.`tipo_inmueble` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_equipos_electricos`
--

/*!50001 DROP VIEW IF EXISTS `vw_equipos_electricos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_equipos_electricos` AS select `eq`.`id_equipo` AS `id_equipo`,`eq`.`nombre_equipo` AS `nombre_equipo`,`te`.`categoria` AS `tipo_equipo`,`e`.`nombre_edificio` AS `nombre_edificio`,`z`.`nombre_zona` AS `nombre_zona`,`eq`.`potencia_nominal_w` AS `potencia_nominal_w`,round((`eq`.`potencia_nominal_w` / 1000),3) AS `potencia_nominal_kw`,if((`eq`.`es_consumo_critico` = 1),'Sí (24/7)','No') AS `consumo_critico` from ((((`equipos_electricos` `eq` join `tipos_equipo` `te` on((`eq`.`id_tipo_equipo` = `te`.`id_tipo_equipo`))) join `zonas` `z` on((`eq`.`id_zona` = `z`.`id_zona`))) join `pisos` `p` on((`z`.`id_piso` = `p`.`id_piso`))) join `edificios` `e` on((`p`.`id_edificio` = `e`.`id_edificio`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_factores_emision_co2`
--

/*!50001 DROP VIEW IF EXISTS `vw_factores_emision_co2`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_factores_emision_co2` AS select `factores_emision_co2`.`id_factor_co2` AS `id_factor_co2`,`factores_emision_co2`.`anio` AS `anio`,`factores_emision_co2`.`factor_kg_co2_kwh` AS `factor_kg_co2_kwh`,`factores_emision_co2`.`fuente_oficial` AS `fuente_oficial` from `factores_emision_co2` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_indices_eficiencia`
--

/*!50001 DROP VIEW IF EXISTS `vw_indices_eficiencia`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_indices_eficiencia` AS select `ie`.`id_indice` AS `id_indice`,`e`.`nombre_edificio` AS `nombre_edificio`,`e`.`superficie_m2` AS `superficie_m2`,`ie`.`periodo_mes_anio` AS `periodo_mes_anio`,`ie`.`kwh_por_m2` AS `kwh_por_m2`,`ie`.`puntaje_iee` AS `puntaje_iee`,(case when (`ie`.`puntaje_iee` >= 85) then 'Óptimo' when (`ie`.`puntaje_iee` >= 70) then 'Aceptable' else 'Requiere Atención' end) AS `nivel_eficiencia` from (`indices_eficiencia` `ie` join `edificios` `e` on((`ie`.`id_edificio` = `e`.`id_edificio`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_mantenimiento_nodos`
--

/*!50001 DROP VIEW IF EXISTS `vw_mantenimiento_nodos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_mantenimiento_nodos` AS select `m`.`id_mantenimiento` AS `id_mantenimiento`,`n`.`mac_address` AS `nodo_esp32`,`n`.`ip_local` AS `ip_local`,`m`.`fecha_mantenimiento` AS `fecha_mantenimiento`,`m`.`tipo_intervencion` AS `tipo_intervencion`,`m`.`observaciones` AS `observaciones` from (`mantenimiento_nodos` `m` join `nodos_esp32` `n` on((`m`.`id_nodo` = `n`.`id_nodo`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_nodos_esp32`
--

/*!50001 DROP VIEW IF EXISTS `vw_nodos_esp32`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_nodos_esp32` AS select `n`.`id_nodo` AS `id_nodo`,`n`.`mac_address` AS `mac_address`,`n`.`ip_local` AS `ip_local`,`n`.`firmware_version` AS `firmware_version`,`n`.`estado_nodo` AS `estado_nodo`,`n`.`ultima_conexion` AS `ultima_conexion`,count(`s`.`id_sensor`) AS `sensores_conectados` from (`nodos_esp32` `n` left join `sensores_corriente` `s` on((`n`.`id_nodo` = `s`.`id_nodo`))) group by `n`.`id_nodo`,`n`.`mac_address`,`n`.`ip_local`,`n`.`firmware_version`,`n`.`estado_nodo`,`n`.`ultima_conexion` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_pisos`
--

/*!50001 DROP VIEW IF EXISTS `vw_pisos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_pisos` AS select `p`.`id_piso` AS `id_piso`,`e`.`nombre_edificio` AS `nombre_edificio`,`p`.`numero_piso` AS `numero_piso`,`p`.`nombre_piso` AS `nombre_piso`,count(`z`.`id_zona`) AS `total_zonas` from ((`pisos` `p` join `edificios` `e` on((`p`.`id_edificio` = `e`.`id_edificio`))) left join `zonas` `z` on((`p`.`id_piso` = `z`.`id_piso`))) group by `p`.`id_piso`,`e`.`nombre_edificio`,`p`.`numero_piso`,`p`.`nombre_piso` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_registro_emisiones_co2`
--

/*!50001 DROP VIEW IF EXISTS `vw_registro_emisiones_co2`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_registro_emisiones_co2` AS select `re`.`id_registro_emision` AS `id_registro_emision`,`e`.`nombre_edificio` AS `nombre_edificio`,`re`.`periodo_fecha` AS `periodo_fecha`,`re`.`total_kwh` AS `total_kwh`,`f`.`factor_kg_co2_kwh` AS `factor_kg_co2_kwh`,`re`.`kg_co2_equivalente` AS `kg_co2_equivalente`,round((`re`.`kg_co2_equivalente` / 1000),4) AS `toneladas_co2e` from ((`registro_emisiones_co2` `re` join `edificios` `e` on((`re`.`id_edificio` = `e`.`id_edificio`))) join `factores_emision_co2` `f` on((`re`.`id_factor_co2` = `f`.`id_factor_co2`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_reglas_anomalias`
--

/*!50001 DROP VIEW IF EXISTS `vw_reglas_anomalias`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_reglas_anomalias` AS select `r`.`id_regla` AS `id_regla`,`r`.`nombre_regla` AS `nombre_regla`,coalesce(`c`.`codigo_circuito`,'GLOBAL (Todos los circuitos)') AS `alcance_circuito`,`r`.`umbral_kw_max` AS `umbral_kw_max`,`r`.`hora_inicio_permitida` AS `hora_inicio_permitida`,`r`.`hora_fin_permitida` AS `hora_fin_permitida` from (`reglas_anomalias` `r` left join `circuitos_electricos` `c` on((`r`.`id_circuito` = `c`.`id_circuito`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_roles`
--

/*!50001 DROP VIEW IF EXISTS `vw_roles`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_roles` AS select `r`.`id_rol` AS `id_rol`,`r`.`nombre_rol` AS `nombre_rol`,`r`.`descripcion` AS `descripcion`,count(`ur`.`id_usuario`) AS `total_usuarios` from (`roles` `r` left join `usuario_roles` `ur` on((`r`.`id_rol` = `ur`.`id_rol`))) group by `r`.`id_rol`,`r`.`nombre_rol`,`r`.`descripcion` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_sensores_corriente`
--

/*!50001 DROP VIEW IF EXISTS `vw_sensores_corriente`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_sensores_corriente` AS select `s`.`id_sensor` AS `id_sensor`,`s`.`modelo_sensor` AS `modelo_sensor`,`s`.`factor_calibracion` AS `factor_calibracion`,`n`.`mac_address` AS `nodo_esp32`,`n`.`estado_nodo` AS `estado_nodo`,`c`.`codigo_circuito` AS `codigo_circuito`,`z`.`nombre_zona` AS `nombre_zona` from (((`sensores_corriente` `s` join `nodos_esp32` `n` on((`s`.`id_nodo` = `n`.`id_nodo`))) join `circuitos_electricos` `c` on((`s`.`id_circuito` = `c`.`id_circuito`))) join `zonas` `z` on((`c`.`id_zona` = `z`.`id_zona`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_tarifas_electricas`
--

/*!50001 DROP VIEW IF EXISTS `vw_tarifas_electricas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_tarifas_electricas` AS select `tarifas_electricas`.`id_tarifa` AS `id_tarifa`,`tarifas_electricas`.`nombre_tarifa` AS `nombre_tarifa`,`tarifas_electricas`.`costo_kwh_base` AS `costo_kwh_base`,`tarifas_electricas`.`costo_kwh_intermedio` AS `costo_kwh_intermedio`,`tarifas_electricas`.`costo_kwh_punta` AS `costo_kwh_punta`,round((((`tarifas_electricas`.`costo_kwh_base` + `tarifas_electricas`.`costo_kwh_intermedio`) + `tarifas_electricas`.`costo_kwh_punta`) / 3),4) AS `tarifa_promedio_kwh`,`tarifas_electricas`.`vigencia_inicio` AS `vigencia_inicio` from `tarifas_electricas` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_telemetria_agregada_diaria`
--

/*!50001 DROP VIEW IF EXISTS `vw_telemetria_agregada_diaria`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_telemetria_agregada_diaria` AS select `td`.`id_agregado_dia` AS `id_agregado_dia`,`td`.`fecha` AS `fecha`,`c`.`codigo_circuito` AS `codigo_circuito`,`z`.`nombre_zona` AS `nombre_zona`,`td`.`kwh_total_dia` AS `kwh_total_dia`,`td`.`kwh_horario_operativo` AS `kwh_horario_operativo`,`td`.`kwh_horario_no_operativo` AS `kwh_horario_no_operativo`,round(((`td`.`kwh_horario_no_operativo` / nullif(`td`.`kwh_total_dia`,0)) * 100),2) AS `porcentaje_consumo_hormiga` from (((`telemetria_agregada_diaria` `td` join `sensores_corriente` `s` on((`td`.`id_sensor` = `s`.`id_sensor`))) join `circuitos_electricos` `c` on((`s`.`id_circuito` = `c`.`id_circuito`))) join `zonas` `z` on((`c`.`id_zona` = `z`.`id_zona`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_telemetria_agregada_horaria`
--

/*!50001 DROP VIEW IF EXISTS `vw_telemetria_agregada_horaria`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_telemetria_agregada_horaria` AS select `th`.`id_agregado_hora` AS `id_agregado_hora`,`th`.`fecha_hora` AS `fecha_hora`,`c`.`codigo_circuito` AS `codigo_circuito`,`z`.`nombre_zona` AS `nombre_zona`,`th`.`kwh_total` AS `kwh_total`,`th`.`kw_promedio` AS `kw_promedio`,`th`.`kw_maximo` AS `kw_maximo` from (((`telemetria_agregada_horaria` `th` join `sensores_corriente` `s` on((`th`.`id_sensor` = `s`.`id_sensor`))) join `circuitos_electricos` `c` on((`s`.`id_circuito` = `c`.`id_circuito`))) join `zonas` `z` on((`c`.`id_zona` = `z`.`id_zona`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_telemetria_lecturas`
--

/*!50001 DROP VIEW IF EXISTS `vw_telemetria_lecturas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_telemetria_lecturas` AS select `tl`.`id_lectura` AS `id_lectura`,`tl`.`timestamp_lectura` AS `timestamp_lectura`,`e`.`nombre_edificio` AS `nombre_edificio`,`z`.`nombre_zona` AS `nombre_zona`,`c`.`codigo_circuito` AS `codigo_circuito`,`s`.`modelo_sensor` AS `modelo_sensor`,`tl`.`corriente_rms` AS `corriente_rms`,`tl`.`potencia_activa_kw` AS `potencia_activa_kw`,`tl`.`energia_kwh` AS `energia_kwh` from (((((`telemetria_lecturas` `tl` join `sensores_corriente` `s` on((`tl`.`id_sensor` = `s`.`id_sensor`))) join `circuitos_electricos` `c` on((`s`.`id_circuito` = `c`.`id_circuito`))) join `zonas` `z` on((`c`.`id_zona` = `z`.`id_zona`))) join `pisos` `p` on((`z`.`id_piso` = `p`.`id_piso`))) join `edificios` `e` on((`p`.`id_edificio` = `e`.`id_edificio`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_tipos_equipo`
--

/*!50001 DROP VIEW IF EXISTS `vw_tipos_equipo`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_tipos_equipo` AS select `te`.`id_tipo_equipo` AS `id_tipo_equipo`,`te`.`categoria` AS `categoria`,`te`.`descripcion` AS `descripcion`,count(`eq`.`id_equipo`) AS `cantidad_equipos`,coalesce(sum(`eq`.`potencia_nominal_w`),0) AS `potencia_total_w` from (`tipos_equipo` `te` left join `equipos_electricos` `eq` on((`te`.`id_tipo_equipo` = `eq`.`id_tipo_equipo`))) group by `te`.`id_tipo_equipo`,`te`.`categoria`,`te`.`descripcion` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_usuario_roles`
--

/*!50001 DROP VIEW IF EXISTS `vw_usuario_roles`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_usuario_roles` AS select `ur`.`id_usuario_rol` AS `id_usuario_rol`,`u`.`nombre_completo` AS `usuario`,`u`.`email` AS `email`,`r`.`nombre_rol` AS `rol`,`ur`.`fecha_asignacion` AS `fecha_asignacion` from ((`usuario_roles` `ur` join `usuarios` `u` on((`ur`.`id_usuario` = `u`.`id_usuario`))) join `roles` `r` on((`ur`.`id_rol` = `r`.`id_rol`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_usuarios`
--

/*!50001 DROP VIEW IF EXISTS `vw_usuarios`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_usuarios` AS select `u`.`id_usuario` AS `id_usuario`,`u`.`nombre_completo` AS `nombre_completo`,`u`.`email` AS `email`,`u`.`estado` AS `estado`,`u`.`fecha_creacion` AS `fecha_creacion`,group_concat(`r`.`nombre_rol` separator ', ') AS `roles_asignados` from ((`usuarios` `u` left join `usuario_roles` `ur` on((`u`.`id_usuario` = `ur`.`id_usuario`))) left join `roles` `r` on((`ur`.`id_rol` = `r`.`id_rol`))) group by `u`.`id_usuario`,`u`.`nombre_completo`,`u`.`email`,`u`.`estado`,`u`.`fecha_creacion` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_zonas`
--

/*!50001 DROP VIEW IF EXISTS `vw_zonas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_zonas` AS select `z`.`id_zona` AS `id_zona`,`e`.`nombre_edificio` AS `nombre_edificio`,`p`.`nombre_piso` AS `nombre_piso`,`z`.`nombre_zona` AS `nombre_zona`,`z`.`capacidad_personas` AS `capacidad_personas`,coalesce(sum(`eq`.`potencia_nominal_w`),0) AS `carga_instalada_watts` from (((`zonas` `z` join `pisos` `p` on((`z`.`id_piso` = `p`.`id_piso`))) join `edificios` `e` on((`p`.`id_edificio` = `e`.`id_edificio`))) left join `equipos_electricos` `eq` on((`z`.`id_zona` = `eq`.`id_zona`))) group by `z`.`id_zona`,`e`.`nombre_edificio`,`p`.`nombre_piso`,`z`.`nombre_zona`,`z`.`capacidad_personas` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-10 23:29:39
