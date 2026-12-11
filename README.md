<a id="inicio"></a>

<div align="center">

<img src="./assets/logo.png" alt="BitWatt — GridSense" width="120" />

# BitWatt — GridSense

**Sistema Inteligente de Monitoreo y Gestión Energética** para edificios públicos, institucionales y educativos.

![Status](https://img.shields.io/badge/Estado-Prototipo%20%2F%20MVP-blue)
![Hardware](https://img.shields.io/badge/IoT-ESP32%20%7C%20SCT--013-00979D?logo=espressif&logoColor=white)
![Backend](https://img.shields.io/badge/Backend-Node.js%20%7C%20MQTT-339933?logo=nodedotjs&logoColor=white)
![Frontend](https://img.shields.io/badge/Frontend-React%20%7C%20Vite-61DAFB?logo=react&logoColor=black)
![Database](https://img.shields.io/badge/Database-MySQL%208.0-4479A1?logo=mysql&logoColor=white)
![ODS](https://img.shields.io/badge/ODS-7%20%26%2011-green)

[📋 Índice](#tabla-de-contenidos) · [🚀 Instalación](#instalacion) · [🗄️ Base de datos](#base-de-datos) · [🎨 Prototipo](#prototipo) · [👥 Equipo](#equipo)

</div>

GridSense captura, centraliza y visualiza el consumo eléctrico con alta frecuencia mediante nodos IoT de bajo costo, transformando lecturas técnicas (kWh) en indicadores accionables de **costo monetario (MXN)**, **impacto ambiental ($\text{CO}_2\text{e}$)** e **Índice de Eficiencia Energética (IEE)** para combatir la gestión reactiva y los consumos hormiga fuera de horario.

---

<a id="tabla-de-contenidos"></a>

## 📋 Tabla de Contenidos

| # | Sección | Qué encontrarás |
| :-: | :--- | :--- |
| 1 | [🎯 Problemática y Propuesta de Valor](#problematica) | El problema energético institucional y cómo lo resuelve GridSense. |
| 2 | [🏗️ Arquitectura del Sistema](#arquitectura) | Capas Edge/IoT, comunicación, backend, analítica y persistencia. |
| 2.1 | ↳ [🔄 Flujo de Datos](#flujo-de-datos) | Recorrido de la telemetría desde el sensor hasta el dashboard. |
| 3 | [✨ Características Principales](#caracteristicas) | Monitoreo granular, indicadores ejecutivos, alertas y simulación. |
| 4 | [📁 Estructura del Repositorio](#estructura) | Organización real de carpetas y archivos del proyecto. |
| 5 | [🗄️ Modelo de Base de Datos (`bitwatt_db`)](#base-de-datos) | Esquema relacional en MySQL 8.0 y sus bloques. |
| 5.1 | ↳ [📊 Las 24 tablas del esquema](#tablas) | Listado completo de tablas agrupadas por función. |
| 6 | [🎨 Prototipo UI/UX](#prototipo) | Diseño en Figma y sus cuatro apartados. |
| 6.1 | ↳ [🧩 Mockups](#mockups) | Identidad visual y pantallas base. |
| 6.2 | ↳ [🖥️ Prototipo web](#prototipo-web) | Pantallas finales del dashboard. |
| 6.3 | ↳ [✏️ Bocetos (sketch)](#sketch) | Bocetos iniciales a mano. |
| 6.4 | ↳ [📐 Wireframes](#wireframes) | Estructura de baja fidelidad. |
| 7 | [🚀 Instalación y Despliegue](#instalacion) | Puesta en marcha del proyecto paso a paso. |
| 7.1 | ↳ [🧰 Requisitos](#requisitos) | Versiones y herramientas necesarias. |
| 7.2 | ↳ [⚙️ Pasos](#pasos) | Clonado, base de datos, frontend y hardware IoT. |
| 8 | [🌱 Alineación con Sustentabilidad (ODS)](#ods) | Vínculo con los Objetivos de Desarrollo Sostenible 7 y 11. |
| 9 | [👥 Equipo de Desarrollo](#equipo) | Integrantes, matrículas y roles del proyecto. |
| 9.1 | ↳ [🧭 Organigrama](#organigrama) | Estructura del equipo representada en Mermaid. |

### 🔗 Accesos directos al repositorio

| Recurso | Enlace |
| :--- | :--- |
| 🗄️ Esquema SQL vigente | [`database/bitwatt_db_1711.sql`](./database/bitwatt_db_1711.sql) |
| 🗂️ Todos los scripts de base de datos | [`database/`](./database/) |
| 💻 Aplicación frontend (React + Vite) | [`frontend/`](./frontend/) |
| ⚙️ Backend Node.js | [`backend/`](./backend/) |
| 🧩 Mockups | [`assets/figma/mockups/`](./assets/figma/mockups/) |
| 🖥️ Prototipo web | [`assets/figma/Prototipo-web/`](./assets/figma/Prototipo-web/) |
| ✏️ Bocetos | [`assets/figma/sketch/`](./assets/figma/sketch/) |
| 📐 Wireframes | [`assets/figma/wireframes/`](./assets/figma/wireframes/) |
| 🖼️ Logo del proyecto | [`assets/logo.png`](./assets/logo.png) |

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="problematica"></a>

## 🎯 Problemática y Propuesta de Valor

En la mayoría de inmuebles institucionales, el gasto energético se conoce de forma global y tardía a través del recibo mensual o bimestral, generando **ceguera operativa energética**. GridSense resuelve esto mediante:

- **Visibilidad continua:** Seguimiento granular por edificio, piso, zona y circuito eléctrico.
- **Detección de desperdicios:** Identificación de consumos fantasma y equipos encendidos en horarios no operativos.
- **Traducción ejecutiva:** Conversión automática de energía consumida a impacto económico (tarifas base, intermedia y punta) y huella de carbono ($\text{kg CO}_2\text{e}$).
- **Soberanía tecnológica:** Arquitectura basada en hardware abierto y desarrollo interno de bajo costo.

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="arquitectura"></a>

## 🏗️ Arquitectura del Sistema

El sistema está desacoplado en capas independientes para facilitar pruebas, escalabilidad y mantenimiento:

| Capa | Tecnologías | Responsabilidad |
| :--- | :--- | :--- |
| **Adquisición (Edge/IoT)** | ESP32 + Sensores no invasivos SCT-013 | Lectura de corriente RMS, calibración básica y empaquetado de telemetría. |
| **Comunicación** | Wi-Fi + Protocolo MQTT | Transporte ligero y de baja latencia desde los nodos físicos hacia el servidor. |
| **Procesamiento (Backend)** | Node.js | Ingesta de telemetría, validación de datos, motor de reglas, cálculo de tarifas/$\text{CO}_2$ y API REST. |
| **Analítica y Optimización** | Reglas Horarias + Algoritmo Genético | Ajuste dinámico de umbrales, detección de anomalías y simulación de ahorro energético. |
| **Persistencia** | MySQL 8.0 (`bitwatt_db`) | Almacenamiento relacional de telemetría cruda, agregaciones horarias/diarias y catálogos. |
| **Visualización (Frontend)** | React 18 + Vite + Prototipo UI/UX en Figma | Dashboard ejecutivo, gráficas históricas, gestión de alertas y reportes. |

<a id="flujo-de-datos"></a>

### 🔄 Flujo de Datos

```text
[Sensor SCT-013] ──► [Nodo ESP32] ──(MQTT / Wi-Fi)──► [Backend Node.js] ──► [MySQL: bitwatt_db]
                                                             │
                                                             ▼
                                                [Dashboard Web en React]
```

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="caracteristicas"></a>

## ✨ Características Principales

- **Monitoreo eléctrico granular:** Captura continua de telemetría mediante nodos ESP32 y sensores SCT-013 conectados por MQTT, segmentada por edificio, piso, zona y circuito.
- **Indicadores operativos y ejecutivos:** Traducción automática del consumo en `kWh` a costo estimado en **MXN**, impacto en **$\text{kg CO}_2\text{e}$** e **Índice de Eficiencia Energética (IEE)**.
- **Detección de consumo fuera de horario:** Identificación de cargas residuales ("consumo hormiga") y comportamientos atípicos mediante reglas horarias y umbrales.
- **Optimización y simulación:** Apoyo en analítica y algoritmo genético para refinar umbrales y proyectar escenarios de reducción de consumo.
- **Historial estructurado (`bitwatt_db`):** Almacenamiento relacional en MySQL 8.0 con catálogos, datos crudos y resúmenes temporales para consultas ágiles.
- **Interfaz web en React:** Panel de control con gráficas históricas, estado de nodos/circuitos, alertas y reportes orientados a toma de decisiones.

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="estructura"></a>

## 📁 Estructura del Repositorio

```text
BittWatt/
├── assets/                     # Identidad visual y material de diseño
│   ├── logo.png
│   └── figma/
│       ├── mockups/            # Paleta, tipografía, iconografía y mockups
│       ├── Prototipo-web/      # Pantallas finales del dashboard
│       ├── sketch/             # Bocetos iniciales
│       └── wireframes/         # Wireframes de baja fidelidad
├── backend/                    # API Node.js + capa de seguridad
│   ├── src/                    # Rutas, sesiones, hash SHA-256 + sal y bitácora
│   ├── scripts/                # Semilla de contraseñas demo con DEMO_PASSWORD
│   ├── tests/                  # pentest.mjs (caja negra) y revision_codigo.mjs (caja blanca)
│   ├── tools/                  # monitor.mjs (vigilancia y reportes)
│   ├── logs/                   # auditoria.log generado por el servidor
│   └── reportes/               # Reportes generados por el monitor
├── database/                   # Scripts SQL de bitwatt_db (MySQL 8.0)
│   └── bitwatt_db_1711.sql     # Esquema vigente
├── frontend/                   # Aplicación React + Vite
│   ├── src/
│   ├── index.html
│   └── package.json
└── README.md
```

> **Nota:** el backend ya incluye autenticación con token, bloqueo por fuerza bruta, auditoría en MySQL y archivo, límite de 10 KB por petición, monitor de seguridad y scripts de pentest.

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="base-de-datos"></a>

## 🗄️ Modelo de Base de Datos (`bitwatt_db`)

El esquema relacional en **MySQL 8.0** está en [`database/bitwatt_db_1711.sql`](./database/bitwatt_db_1711.sql) y organiza la información en los siguientes bloques:

- **Estructura física y zonas:** Catálogos de edificios, pisos, zonas y circuitos eléctricos para ubicar cada medición.
- **Nodos y sensores:** Registro de nodos ESP32 y sensores SCT-013 asociados a sus respectivos circuitos y estados operativos.
- **Telemetría y agregaciones:** Almacenamiento de lecturas eléctricas (`kWh` / corriente / potencia) y resúmenes temporales para consultas rápidas.
- **Tarifas, reglas y alertas:** Parámetros de tarifas (base, intermedia y punta), factores de emisión ($\text{kg CO}_2\text{e}$), umbrales horarios y registro de incidencias.

<a id="tablas"></a>

<details>
<summary><b>📊 Ver las 24 tablas del esquema</b></summary>

<br />

| Bloque | Tablas |
| :--- | :--- |
| **Catálogos y ubicación** | `edificios` · `pisos` · `zonas` · `circuitos_electricos` · `tipos_equipo` · `equipos_electricos` |
| **Nodos y sensores** | `nodos_esp32` · `sensores_corriente` · `mantenimiento_nodos` |
| **Telemetría** | `telemetria_lecturas` · `telemetria_agregada_horaria` · `telemetria_agregada_diaria` |
| **Costos y emisiones** | `tarifas_electricas` · `calculos_costos` · `factores_emision_co2` · `registro_emisiones_co2` · `indices_eficiencia` |
| **Reglas y alertas** | `reglas_anomalias` · `alertas_anomalias` · `acciones_mitigacion` |
| **Seguridad y auditoría** | `usuarios` · `roles` · `usuario_roles` · `auditoria_logs` |

</details>

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="seguridad-api"></a>

## 🔐 Seguridad de la API

La API implementa el flujo de seguridad del proyecto integrador:

| Control | Implementación |
| :--- | :--- |
| **Contraseñas** | Hash **SHA-256 + sal aleatoria por usuario** en `usuarios.password_hash` (formato `sha256$sal$hash`). Nunca se guarda la contraseña real. |
| **Sesión** | El servidor entrega un **token** al iniciar sesión. Las rutas internas (`/api/me`, `/api/overview`, `/api/alerts`, `/api/history`, `/api/settings`) lo exigen; sin token responden `401`. |
| **Roles y estado** | Se leen `roles`, `usuario_roles` y `usuarios.estado`. Cambiar tarifas/umbrales requiere rol **Administrador**. |
| **Borrado seguro** | Desactivar (`estado = 'inactivo'`) o borrar un usuario invalida sus sesiones abiertas de inmediato. Al borrar, `usuario_roles` se elimina en cascada y `auditoria_logs` conserva el historial con `id_usuario = NULL`. |
| **Fuerza bruta** | Tras **5 intentos fallidos en menos de 10 minutos** se bloquea la cuenta **15 minutos**, incluso con la contraseña correcta. Cada error indica cuántos intentos quedan. |
| **Mensajes genéricos** | El login responde “Correo o contraseña incorrectos” exista o no la cuenta, para no revelar qué correos están registrados. |
| **Bitácora** | Cada evento se guarda en `auditoria_logs` (usuario, acción, IP, fecha/hora) y en `backend/logs/auditoria.log`. |
| **Límite de petición** | `express.json({ limit: '10kb' })`; una petición mayor responde `413`. |
| **Salud** | `GET /api/salud` es público y devuelve tiempo encendido y cuentas bloqueadas. |
| **Secretos** | Las credenciales de MySQL y `DEMO_PASSWORD` viven en `backend/.env`; no hay contraseñas escritas en el código. |

### Endpoints de autenticación

| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `POST` | `/api/login` | Inicia sesión con correo y contraseña; devuelve `token`. |
| `POST` | `/api/register` | Crea una cuenta con contraseña de mínimo 8 caracteres. |
| `POST` | `/api/logout` | Cierra la sesión e invalida el token. |
| `GET` | `/api/sesion` | Valida el token y devuelve el usuario de la sesión. |
| `GET` | `/api/salud` | Estado del servidor, uptime y cuentas bloqueadas. |

### Comandos de seguridad

```bash
cd backend

npm run seed              # Aplica DEMO_PASSWORD con SHA-256 + sal a los usuarios demo
npm start                 # API en http://localhost:4000/api

npm run pentest           # Caja negra: SQLi, enumeración, datos mal formados, 50 KB y fuerza bruta
npm run revision          # Caja blanca: HTML sin escapar, código dinámico, SQL concatenado y secretos

npm run monitor           # Revisa /api/salud y la bitácora una vez
npm run monitor:watch     # Vigilancia continua cada 30 segundos (--vigilar 30)
npm run monitor:reporte   # Genera un reporte en backend/reportes/
```

📄 **Análisis de riesgos:** consulta [`docs/analisis-riesgos.md`](./docs/analisis-riesgos.md) para la tabla Riesgo = Probabilidad × Impacto, su evidencia en el código y los riesgos residuales.

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="prototipo"></a>

## 🎨 Prototipo UI/UX

El diseño de la interfaz se construyó en **Figma** y está organizado en cuatro apartados dentro de [`assets/figma/`](./assets/figma/): identidad visual y pantallas base, prototipo web, bocetos a mano y wireframes de baja fidelidad.

| Apartado | Carpeta | Contenido |
| :--- | :--- | :--- |
| 🧩 **Mockups** | [`mockups/`](./assets/figma/mockups/) | 14 piezas: paleta, tipografía, iconografía, imagotipo y pantallas base. |
| 🖥️ **Prototipo web** | [`Prototipo-web/`](./assets/figma/Prototipo-web/) | 10 pantallas finales del dashboard. |
| ✏️ **Bocetos** | [`sketch/`](./assets/figma/sketch/) | 6 bocetos iniciales dibujados a mano. |
| 📐 **Wireframes** | [`wireframes/`](./assets/figma/wireframes/) | 6 wireframes de baja fidelidad. |

<a id="mockups"></a>

### 🧩 Mockups

Identidad visual del sistema (paleta, tipografía, iconografía e imagotipo):

| Paleta de colores | Tipografía |
| :---: | :---: |
| <img src="./assets/figma/mockups/paletadecolores.png" alt="Paleta de colores" width="100%" /> | <img src="./assets/figma/mockups/tipografia.png" alt="Tipografía" width="100%" /> |
| **Iconografía** | **Imagotipo e isotipo** |
| <img src="./assets/figma/mockups/iconografia.png" alt="Iconografía" width="100%" /> | <img src="./assets/figma/mockups/imagotipo_e_isotipo.png" alt="Imagotipo e isotipo" width="100%" /> |

**Pantallas base (10):** [Inicio de sesión](./assets/figma/mockups/login.png) · [Registro](./assets/figma/mockups/registro.png) · [Resumen](./assets/figma/mockups/resumen.png) · [Histórico](./assets/figma/mockups/historico.png) · [Histórico por hora](./assets/figma/mockups/HistoricoHora.png) · [Histórico por semana](./assets/figma/mockups/HistoricoSemana.png) · [Histórico por mes](./assets/figma/mockups/HistoricoMes.png) · [Alertas](./assets/figma/mockups/alertas.png) · [Configuración](./assets/figma/mockups/configuracion.png) · [Tarjeta KPI](./assets/figma/mockups/tarjetakpi.png)

<a id="prototipo-web"></a>

### 🖥️ Prototipo web

Pantallas finales del dashboard navegable:

| Inicio de sesión | Resumen ejecutivo |
| :---: | :---: |
| <img src="./assets/figma/Prototipo-web/login.png" alt="Pantalla de inicio de sesión" width="100%" /> | <img src="./assets/figma/Prototipo-web/resumen.png" alt="Pantalla de resumen ejecutivo" width="100%" /> |
| **Histórico de consumo** | **Alertas y anomalías** |
| <img src="./assets/figma/Prototipo-web/historico.png" alt="Pantalla de histórico de consumo" width="100%" /> | <img src="./assets/figma/Prototipo-web/alertas.png" alt="Pantalla de alertas y anomalías" width="100%" /> |

**Pantallas adicionales (6):** [Registro](./assets/figma/Prototipo-web/registro.png) · [Configuración](./assets/figma/Prototipo-web/configuracion.png) · [Menú lateral](./assets/figma/Prototipo-web/menu-lateral.png) · [Histórico por hora](./assets/figma/Prototipo-web/historico-hora.png) · [Histórico por semana](./assets/figma/Prototipo-web/historico-semana.png) · [Histórico por mes](./assets/figma/Prototipo-web/historico-mes.png)

<a id="sketch"></a>

### ✏️ Bocetos (sketch)

Primeras ideas y exploración de la interfaz dibujadas a mano:

| Boceto 1 | Boceto 2 | Boceto 3 |
| :---: | :---: | :---: |
| <img src="./assets/figma/sketch/sketch1.png" alt="Boceto 1" width="100%" /> | <img src="./assets/figma/sketch/sketch2.png" alt="Boceto 2" width="100%" /> | <img src="./assets/figma/sketch/sketch3.png" alt="Boceto 3" width="100%" /> |
| **Boceto 1** | **Boceto 2** | **Boceto 3** |
| <img src="./assets/figma/sketch/sketch4.png" alt="Boceto 4" width="100%" /> | <img src="./assets/figma/sketch/sketch5.png" alt="Boceto 5" width="100%" /> | <img src="./assets/figma/sketch/sketch6.png" alt="Boceto 6" width="100%" /> |
| **Boceto 4** | **Boceto 5** | **Boceto 6** |

<a id="wireframes"></a>

### 📐 Wireframes

Estructura y jerarquía de baja fidelidad antes del diseño final:

| Wireframe 1 | Wireframe 2 | Wireframe 3 |
| :---: | :---: | :---: |
| <img src="./assets/figma/wireframes/wireframe1.png" alt="Wireframe 1" width="100%" /> | <img src="./assets/figma/wireframes/wireframe2.png" alt="Wireframe 2" width="100%" /> | <img src="./assets/figma/wireframes/wireframe3.png" alt="Wireframe 3" width="100%" /> |
| **Wireframe 1** | **Wireframe 2** | **Wireframe 3** |
| <img src="./assets/figma/wireframes/wireframe4.png" alt="Wireframe 4" width="100%" /> | <img src="./assets/figma/wireframes/wireframe5.png" alt="Wireframe 5" width="100%" /> | <img src="./assets/figma/wireframes/wireframe6.png" alt="Wireframe 6" width="100%" /> |
| **Wireframe 4** | **Wireframe 5** | **Wireframe 6** |

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="instalacion"></a>

## 🚀 Instalación y Despliegue

El proyecto se plantea de forma progresiva —iniciando con el prototipo de interfaz en Figma y pruebas controladas antes de escalar a piloto institucional y entorno VPS/cloud—.

<a id="requisitos"></a>

### 🧰 Requisitos

| Herramienta | Versión / Uso |
| :--- | :--- |
| **Node.js** | 18 o superior (frontend con Vite 6 y React 18) |
| **MySQL** | 8.0 (base de datos `bitwatt_db`) |
| **Broker MQTT** | Mosquitto u otro compatible (telemetría) |
| **Git** | Control de versiones |
| **Hardware** | Nodo ESP32 + sensores no invasivos SCT-013 |

<a id="pasos"></a>

### ⚙️ Pasos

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

   > La documentación de formulación también contempla PostgreSQL en su propuesta inicial; el esquema versionado está preparado para MySQL 8.0.

3. **Configurar y levantar el backend:**

   ```bash
   cd backend
   copy .env.example .env
   npm install
   npm run seed
   npm start
   ```

   Ajusta `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` y `DEMO_PASSWORD` en `backend/.env`. El servidor queda en `http://localhost:4000/api`.

4. **Configurar y levantar el frontend:**

   ```bash
   cd frontend
   copy .env.example .env
   npm install
   npm run dev
   ```

   El frontend usa `VITE_API_URL=http://localhost:4000/api`. Entra con el correo de `DEMO_EMAIL` y la contraseña de `DEMO_PASSWORD`.

5. **Hardware e integración IoT (fase física / piloto):**

   Calibra los sensores **SCT-013** y el nodo **ESP32** sobre red Wi-Fi local y valida la telemetría por MQTT en un circuito controlado antes de ampliar a más zonas.

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="ods"></a>

## 🌱 Alineación con Sustentabilidad (ODS)

GridSense se vincula con los Objetivos de Desarrollo Sostenible bajo un enfoque de transparencia de datos y toma de decisiones:

- **ODS 7 — Energía asequible y no contaminante:** Fomenta un uso más consciente y eficiente de la electricidad al hacer visibles consumos en espera ("consumo hormiga"), costos estimados y emisiones en $\text{kg CO}_2\text{e}$.
- **ODS 11 — Ciudades y comunidades sostenibles:** Apoya la gestión energética en edificios públicos, escolares e institucionales para reducir desperdicios operativos y promover hábitos responsables.

El monitoreo por sí solo no reduce el gasto automáticamente; su valor está en entregar evidencia clara para que el personal responsable ajuste horarios, mantenimiento y operación.

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<a id="equipo"></a>

## 👥 Equipo de Desarrollo

| Integrante | Matrícula | Rol en el Proyecto |
| :--- | :---: | :--- |
| **Ricardo Gadiel Bobadilla Gabriel** | `240349` | Líder del equipo, coordinación y desarrollo Frontend |
| **Margaret Isabela Rojas de Leon** | `240242` | Desarrollo Frontend y documentación técnica |
| **Mario Banda Sánchez** | `240597` | Desarrollo Backend y diseño de bases de datos |
| **Jhonatan Eliel Ibarra Gonzales** | `240080` | Desarrollo Backend y administración de bases de datos |
| **Vanessa Vergara Domínguez** | `240270` | Diseño UI/UX y prototipado en Figma |
| **Harold Alexis Ramírez Peralta** | `240497` | Diseño de experiencia de usuario (UX), navegación e interacciones en Figma |

<a id="organigrama"></a>

### 🧭 Organigrama

```mermaid
flowchart TD
    LIDER["👑 <b>Ricardo Gadiel Bobadilla Gabriel</b><br/><i>240349 • Líder del Proyecto, Coordinación y Frontend</i>"]

    LIDER --> FE["💻 <b>Margaret Isabela Rojas de Leon</b><br/><i>240242 • Desarrollo Frontend y Documentación Técnica</i>"]
    LIDER --> BE1["⚙️ <b>Mario Banda Sánchez</b><br/><i>240597 • Desarrollo Backend y Diseño de BD</i>"]
    LIDER --> BE2["🗄️ <b>Jhonatan Eliel Ibarra Gonzales</b><br/><i>240080 • Desarrollo Backend y Administración de BD</i>"]
    LIDER --> UX1["🎨 <b>Vanessa Vergara Domínguez</b><br/><i>240270 • Diseño UI/UX y Prototipado en Figma</i>"]
    LIDER --> UX2["🧭 <b>Harold Alexis Ramírez Peralta</b><br/><i>240497 • Experiencia de Usuario (UX) e Interacciones</i>"]

    classDef leader fill:#163020,stroke:#84CC16,stroke-width:2px,color:#FFFFFF
    classDef member fill:#0F172A,stroke:#38BDF8,stroke-width:1.5px,color:#F8FAFC

    class LIDER leader
    class FE,BE1,BE2,UX1,UX2 member
```

<p align="right"><a href="#inicio">⬆ Volver al inicio</a></p>

---

<div align="center">

**BitWatt — GridSense** · Proyecto académico de monitoreo y gestión energética

[⬆ Volver al inicio](#inicio) · [📋 Índice](#tabla-de-contenidos) · [🐙 Repositorio](https://github.com/gJhony/BittWatt)

</div>
