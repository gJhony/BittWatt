<a id="inicio"></a>

<div align="center">

<img src="./assets/logo.png" alt="BitWatt â€” GridSense" width="120" />

# BitWatt â€” GridSense

**Sistema Inteligente de Monitoreo y GestiÃ³n EnergÃ©tica** para edificios pÃºblicos, institucionales y educativos.

![Status](https://img.shields.io/badge/Estado-Prototipo%20%2F%20MVP-blue)
![Hardware](https://img.shields.io/badge/IoT-ESP32%20%7C%20SCT--013-00979D?logo=espressif&logoColor=white)
![Backend](https://img.shields.io/badge/Backend-Node.js%20%7C%20MQTT-339933?logo=nodedotjs&logoColor=white)
![Frontend](https://img.shields.io/badge/Frontend-React%20%7C%20Vite-61DAFB?logo=react&logoColor=black)
![Database](https://img.shields.io/badge/Database-MySQL%208.0-4479A1?logo=mysql&logoColor=white)
![ODS](https://img.shields.io/badge/ODS-7%20%26%2011-green)

[ðŸ“‹ Ãndice](#tabla-de-contenidos) Â· [ðŸš€ InstalaciÃ³n](#instalacion) Â· [ðŸ—„ï¸ Base de datos](#base-de-datos) Â· [ðŸŽ¨ Prototipo](#prototipo) Â· [ðŸ‘¥ Equipo](#equipo)

</div>

GridSense captura, centraliza y visualiza el consumo elÃ©ctrico con alta frecuencia mediante nodos IoT de bajo costo, transformando lecturas tÃ©cnicas (kWh) en indicadores accionables de **costo monetario (MXN)**, **impacto ambiental ($\text{CO}_2\text{e}$)** e **Ãndice de Eficiencia EnergÃ©tica (IEE)** para combatir la gestiÃ³n reactiva y los consumos hormiga fuera de horario.

---

<a id="tabla-de-contenidos"></a>

## ðŸ“‹ Tabla de Contenidos

| # | SecciÃ³n | QuÃ© encontrarÃ¡s |
| :-: | :--- | :--- |
| 1 | [ðŸŽ¯ ProblemÃ¡tica y Propuesta de Valor](#problematica) | El problema energÃ©tico institucional y cÃ³mo lo resuelve GridSense. |
| 2 | [ðŸ—ï¸ Arquitectura del Sistema](#arquitectura) | Capas Edge/IoT, comunicaciÃ³n, backend, analÃ­tica y persistencia Â· [Flujo de datos](#flujo-de-datos). |
| 3 | [âœ¨ CaracterÃ­sticas Principales](#caracteristicas) | Monitoreo granular, indicadores ejecutivos, alertas y simulaciÃ³n. |
| 4 | [ðŸ“ Estructura del Repositorio](#estructura) | OrganizaciÃ³n real de carpetas y archivos del proyecto. |
| 5 | [ðŸ—„ï¸ Modelo de Base de Datos](#base-de-datos) | Esquema `bitwatt_db` en MySQL 8.0 Â· [24 tablas](#tablas). |
| 6 | [ðŸŽ¨ Prototipo UI/UX](#prototipo) | Mockups y pantallas del dashboard en Figma. |
| 7 | [ðŸš€ InstalaciÃ³n y Despliegue](#instalacion) | [Requisitos](#requisitos) y [pasos de arranque](#pasos). |
| 8 | [ðŸŒ± AlineaciÃ³n con los ODS](#ods) | VÃ­nculo con los Objetivos de Desarrollo Sostenible 7 y 11. |
| 9 | [ðŸ‘¥ Equipo de Desarrollo](#equipo) | Integrantes, roles y [organigrama](#organigrama). |

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<a id="problematica"></a>

## ðŸŽ¯ ProblemÃ¡tica y Propuesta de Valor

En la mayorÃ­a de inmuebles institucionales, el gasto energÃ©tico se conoce de forma global y tardÃ­a a travÃ©s del recibo mensual o bimestral, generando **ceguera operativa energÃ©tica**. GridSense resuelve esto mediante:

- **Visibilidad continua:** Seguimiento granular por edificio, piso, zona y circuito elÃ©ctrico.
- **DetecciÃ³n de desperdicios:** IdentificaciÃ³n de consumos fantasma y equipos encendidos en horarios no operativos.
- **TraducciÃ³n ejecutiva:** ConversiÃ³n automÃ¡tica de energÃ­a consumida a impacto econÃ³mico (tarifas base, intermedia y punta) y huella de carbono ($\text{kg CO}_2\text{e}$).
- **SoberanÃ­a tecnolÃ³gica:** Arquitectura basada en hardware abierto y desarrollo interno de bajo costo.

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<a id="arquitectura"></a>

## ðŸ—ï¸ Arquitectura del Sistema

El sistema estÃ¡ desacoplado en capas independientes para facilitar pruebas, escalabilidad y mantenimiento:

| Capa | TecnologÃ­as | Responsabilidad |
| :--- | :--- | :--- |
| **AdquisiciÃ³n (Edge/IoT)** | ESP32 + Sensores no invasivos SCT-013 | Lectura de corriente RMS, calibraciÃ³n bÃ¡sica y empaquetado de telemetrÃ­a. |
| **ComunicaciÃ³n** | Wi-Fi + Protocolo MQTT | Transporte ligero y de baja latencia desde los nodos fÃ­sicos hacia el servidor. |
| **Procesamiento (Backend)** | Node.js | Ingesta de telemetrÃ­a, validaciÃ³n de datos, motor de reglas, cÃ¡lculo de tarifas/$\text{CO}_2$ y API REST. |
| **AnalÃ­tica y OptimizaciÃ³n** | Reglas Horarias + Algoritmo GenÃ©tico | Ajuste dinÃ¡mico de umbrales, detecciÃ³n de anomalÃ­as y simulaciÃ³n de ahorro energÃ©tico. |
| **Persistencia** | MySQL 8.0 (`bitwatt_db`) | Almacenamiento relacional de telemetrÃ­a cruda, agregaciones horarias/diarias y catÃ¡logos. |
| **VisualizaciÃ³n (Frontend)** | React 18 + Vite + Prototipo UI/UX en Figma | Dashboard ejecutivo, grÃ¡ficas histÃ³ricas, gestiÃ³n de alertas y reportes. |

<a id="flujo-de-datos"></a>

### ðŸ”„ Flujo de Datos

```text
[Sensor SCT-013] â”€â”€â–º [Nodo ESP32] â”€â”€(MQTT / Wi-Fi)â”€â”€â–º [Backend Node.js] â”€â”€â–º [MySQL: bitwatt_db]
                                                             â”‚
                                                             â–¼
                                                [Dashboard Web en React]
```

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<a id="caracteristicas"></a>

## âœ¨ CaracterÃ­sticas Principales

- **Monitoreo elÃ©ctrico granular:** Captura continua de telemetrÃ­a mediante nodos ESP32 y sensores SCT-013 conectados por MQTT, segmentada por edificio, piso, zona y circuito.
- **Indicadores operativos y ejecutivos:** TraducciÃ³n automÃ¡tica del consumo en `kWh` a costo estimado en **MXN**, impacto en **$\text{kg CO}_2\text{e}$** e **Ãndice de Eficiencia EnergÃ©tica (IEE)**.
- **DetecciÃ³n de consumo fuera de horario:** IdentificaciÃ³n de cargas residuales ("consumo hormiga") y comportamientos atÃ­picos mediante reglas horarias y umbrales.
- **OptimizaciÃ³n y simulaciÃ³n:** Apoyo en analÃ­tica y algoritmo genÃ©tico para refinar umbrales y proyectar escenarios de reducciÃ³n de consumo.
- **Historial estructurado (`bitwatt_db`):** Almacenamiento relacional en MySQL 8.0 con catÃ¡logos, datos crudos y resÃºmenes temporales para consultas Ã¡giles.
- **Interfaz web en React:** Panel de control con grÃ¡ficas histÃ³ricas, estado de nodos/circuitos, alertas y reportes orientados a toma de decisiones.

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<a id="estructura"></a>

## ðŸ“ Estructura del Repositorio

```text
BittWatt/
â”œâ”€â”€ assets/                     # Identidad visual y material de diseÃ±o
â”‚   â”œâ”€â”€ logo.png
â”‚   â””â”€â”€ figma/
â”‚       â”œâ”€â”€ mockups/            # Paleta, tipografÃ­a, iconografÃ­a y mockups
â”‚       â”œâ”€â”€ Prototipo-web/      # Pantallas finales del dashboard
â”‚       â”œâ”€â”€ sketch/             # Bocetos iniciales
â”‚       â””â”€â”€ wireframes/         # Wireframes de baja fidelidad
â”œâ”€â”€ backend/                    # API y servicios Node.js (en construcciÃ³n)
â”‚   â””â”€â”€ src/
â”œâ”€â”€ database/                   # Scripts SQL de bitwatt_db (MySQL 8.0)
â”‚   â””â”€â”€ bitwatt_db_1711.sql     # Esquema vigente
â”œâ”€â”€ frontend/                   # AplicaciÃ³n React + Vite
â”‚   â”œâ”€â”€ src/
â”‚   â”œâ”€â”€ index.html
â”‚   â””â”€â”€ package.json
â””â”€â”€ README.md
```

> **Nota:** la carpeta `backend/` es un espacio reservado para la API Node.js; por ahora el repositorio contiene la estructura base, el esquema de base de datos y el frontend en React.

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<a id="base-de-datos"></a>

## ðŸ—„ï¸ Modelo de Base de Datos (`bitwatt_db`)

El esquema relacional en **MySQL 8.0** estÃ¡ en [`database/bitwatt_db_1711.sql`](./database/bitwatt_db_1711.sql) y organiza la informaciÃ³n en los siguientes bloques:

- **Estructura fÃ­sica y zonas:** CatÃ¡logos de edificios, pisos, zonas y circuitos elÃ©ctricos para ubicar cada mediciÃ³n.
- **Nodos y sensores:** Registro de nodos ESP32 y sensores SCT-013 asociados a sus respectivos circuitos y estados operativos.
- **TelemetrÃ­a y agregaciones:** Almacenamiento de lecturas elÃ©ctricas (`kWh` / corriente / potencia) y resÃºmenes temporales para consultas rÃ¡pidas.
- **Tarifas, reglas y alertas:** ParÃ¡metros de tarifas (base, intermedia y punta), factores de emisiÃ³n ($\text{kg CO}_2\text{e}$), umbrales horarios y registro de incidencias.

<a id="tablas"></a>

<details>
<summary><b>ðŸ“Š Ver las 24 tablas del esquema</b></summary>

<br />

| Bloque | Tablas |
| :--- | :--- |
| **CatÃ¡logos y ubicaciÃ³n** | `edificios` Â· `pisos` Â· `zonas` Â· `circuitos_electricos` Â· `tipos_equipo` Â· `equipos_electricos` |
| **Nodos y sensores** | `nodos_esp32` Â· `sensores_corriente` Â· `mantenimiento_nodos` |
| **TelemetrÃ­a** | `telemetria_lecturas` Â· `telemetria_agregada_horaria` Â· `telemetria_agregada_diaria` |
| **Costos y emisiones** | `tarifas_electricas` Â· `calculos_costos` Â· `factores_emision_co2` Â· `registro_emisiones_co2` Â· `indices_eficiencia` |
| **Reglas y alertas** | `reglas_anomalias` Â· `alertas_anomalias` Â· `acciones_mitigacion` |
| **Seguridad y auditorÃ­a** | `usuarios` Â· `roles` Â· `usuario_roles` Â· `auditoria_logs` |

</details>

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<a id="prototipo"></a>

## ðŸŽ¨ Prototipo UI/UX

El diseÃ±o de la interfaz se construyÃ³ en **Figma** y se encuentra versionado en [`assets/figma/`](./assets/figma/). Incluye paleta de colores, tipografÃ­a, iconografÃ­a, wireframes y las pantallas finales del dashboard:

| Inicio de sesiÃ³n | Resumen ejecutivo |
| :---: | :---: |
| <img src="./assets/figma/Prototipo-web/login.png" alt="Pantalla de inicio de sesiÃ³n" width="100%" /> | <img src="./assets/figma/Prototipo-web/resumen.png" alt="Pantalla de resumen ejecutivo" width="100%" /> |
| **HistÃ³rico de consumo** | **Alertas y anomalÃ­as** |
| <img src="./assets/figma/Prototipo-web/historico.png" alt="Pantalla de histÃ³rico de consumo" width="100%" /> | <img src="./assets/figma/Prototipo-web/alertas.png" alt="Pantalla de alertas y anomalÃ­as" width="100%" /> |

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<a id="instalacion"></a>

## ðŸš€ InstalaciÃ³n y Despliegue

El proyecto se plantea de forma progresiva â€”iniciando con el prototipo de interfaz en Figma y pruebas controladas antes de escalar a piloto institucional y entorno VPS/cloudâ€”.

<a id="requisitos"></a>

### ðŸ§° Requisitos

| Herramienta | VersiÃ³n / Uso |
| :--- | :--- |
| **Node.js** | 18 o superior (frontend con Vite 6 y React 18) |
| **MySQL** | 8.0 (base de datos `bitwatt_db`) |
| **Broker MQTT** | Mosquitto u otro compatible (telemetrÃ­a) |
| **Git** | Control de versiones |
| **Hardware** | Nodo ESP32 + sensores no invasivos SCT-013 |

<a id="pasos"></a>

### âš™ï¸ Pasos

1. **Clonar el repositorio:**

   ```bash
   git clone https://github.com/gJhony/BittWatt.git
   cd BittWatt
   ```

2. **Preparar la base de datos:**

   Crea la base y carga el esquema desde [`database/bitwatt_db_1711.sql`](./database/bitwatt_db_1711.sql) en MySQL 8.0:

   ```bash
   mysql -u root -p < database/bitwatt_db_1711.sql
   ```

   > La documentaciÃ³n de formulaciÃ³n tambiÃ©n contempla PostgreSQL en su propuesta inicial; el esquema versionado estÃ¡ preparado para MySQL 8.0.

3. **Configurar y levantar el frontend:**

   ```bash
   cd frontend
   npm install
   npm run dev
   ```

   Configura las credenciales de base de datos, el broker **MQTT** y los puertos en las variables de entorno del backend (`backend/`) y del frontend (`frontend/`).

4. **Hardware e integraciÃ³n IoT (fase fÃ­sica / piloto):**

   Calibra los sensores **SCT-013** y el nodo **ESP32** sobre red Wi-Fi local y valida la telemetrÃ­a por MQTT en un circuito controlado antes de ampliar a mÃ¡s zonas.

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<a id="ods"></a>

## ðŸŒ± AlineaciÃ³n con Sustentabilidad (ODS)

GridSense se vincula con los Objetivos de Desarrollo Sostenible bajo un enfoque de transparencia de datos y toma de decisiones:

- **ODS 7 â€” EnergÃ­a asequible y no contaminante:** Fomenta un uso mÃ¡s consciente y eficiente de la electricidad al hacer visibles consumos en espera ("consumo hormiga"), costos estimados y emisiones en $\text{kg CO}_2\text{e}$.
- **ODS 11 â€” Ciudades y comunidades sostenibles:** Apoya la gestiÃ³n energÃ©tica en edificios pÃºblicos, escolares e institucionales para reducir desperdicios operativos y promover hÃ¡bitos responsables.

El monitoreo por sÃ­ solo no reduce el gasto automÃ¡ticamente; su valor estÃ¡ en entregar evidencia clara para que el personal responsable ajuste horarios, mantenimiento y operaciÃ³n.

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<a id="equipo"></a>

## ðŸ‘¥ Equipo de Desarrollo

| Integrante | MatrÃ­cula | Rol en el Proyecto |
| :--- | :---: | :--- |
| **Ricardo Gadiel Bobadilla Gabriel** | `240349` | LÃ­der del equipo, coordinaciÃ³n y desarrollo Frontend |
| **Margaret Isabela Rojas de Leon** | `240242` | Desarrollo Frontend y documentaciÃ³n tÃ©cnica |
| **Mario Banda SÃ¡nchez** | `240597` | Desarrollo Backend y diseÃ±o de bases de datos |
| **Jhonatan Eliel Ibarra Gonzales** | `240080` | Desarrollo Backend y administraciÃ³n de bases de datos |
| **Vanessa Vergara DomÃ­nguez** | `240270` | DiseÃ±o UI/UX y prototipado en Figma |
| **Harold Alexis RamÃ­rez Peralta** | `240497` | DiseÃ±o de experiencia de usuario (UX), navegaciÃ³n e interacciones en Figma |

<a id="organigrama"></a>

### ðŸ§­ Organigrama

```mermaid
flowchart TD
    LIDER["ðŸ‘‘ <b>Ricardo Gadiel Bobadilla Gabriel</b><br/><i>240349 â€¢ LÃ­der del Proyecto, CoordinaciÃ³n y Frontend</i>"]

    LIDER --> FE["ðŸ’» <b>Margaret Isabela Rojas de Leon</b><br/><i>240242 â€¢ Desarrollo Frontend y DocumentaciÃ³n TÃ©cnica</i>"]
    LIDER --> BE1["âš™ï¸ <b>Mario Banda SÃ¡nchez</b><br/><i>240597 â€¢ Desarrollo Backend y DiseÃ±o de BD</i>"]
    LIDER --> BE2["ðŸ—„ï¸ <b>Jhonatan Eliel Ibarra Gonzales</b><br/><i>240080 â€¢ Desarrollo Backend y AdministraciÃ³n de BD</i>"]
    LIDER --> UX1["ðŸŽ¨ <b>Vanessa Vergara DomÃ­nguez</b><br/><i>240270 â€¢ DiseÃ±o UI/UX y Prototipado en Figma</i>"]
    LIDER --> UX2["ðŸ§­ <b>Harold Alexis RamÃ­rez Peralta</b><br/><i>240497 â€¢ Experiencia de Usuario (UX) e Interacciones</i>"]

    classDef leader fill:#163020,stroke:#84CC16,stroke-width:2px,color:#FFFFFF
    classDef member fill:#0F172A,stroke:#38BDF8,stroke-width:1.5px,color:#F8FAFC

    class LIDER leader
    class FE,BE1,BE2,UX1,UX2 member
```

<p align="right"><a href="#inicio">â¬† Volver al inicio</a></p>

---

<div align="center">

**BitWatt â€” GridSense** Â· Proyecto acadÃ©mico de monitoreo y gestiÃ³n energÃ©tica

[â¬† Volver al inicio](#inicio) Â· [ðŸ“‹ Ãndice](#tabla-de-contenidos) Â· [ðŸ™ Repositorio](https://github.com/gJhony/BittWatt)

</div>
