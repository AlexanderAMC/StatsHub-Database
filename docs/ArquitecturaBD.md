# Arquitectura de la base de datos

StatsHub Deportivo usa **PostgreSQL 17**. El esquema se crea y evoluciona solo con las migraciones de
`migrations/` (node-pg-migrate). El detalle de cada columna está en el [diccionario de datos](DiccionarioDatos.md).

## Ubicación en el sistema

```mermaid
flowchart LR
    FE["Frontend<br/>React + Vite"] -->|"HTTPS / JSON<br/>SSE (tiempo real)"| API["Backend<br/>Node.js + Express"]
    API -->|"pg (pool de conexiones)"| DB[("PostgreSQL 17")]
    API -->|"HTTP (opcional)"| ML["Servicio de ML<br/>Python"]
    API --> FLOW["Flow<br/>(pagos)"]
    WH["warehouse/*.sql<br/>(carga manual)"] -.-> DB
```

Solo el backend se conecta a la base. El frontend nunca accede a ella directamente.

## Esquemas

| Esquema | Tablas | Contenido |
|---|---|---|
| `seguridad` | `roles`, `usuarios`, `password_resets` | Cuentas, roles y recuperación de contraseña. Las contraseñas se guardan como hash bcrypt; `token_version` permite invalidar sesiones. |
| `deportivo` | `liga`, `categorias`, `torneos`, `equipos`, `jugadores`, `equipo_jugador`, `torneo_equipos`, `torneo_oficiales`, `transferencias`, `partidos`, `resultados`, `eventos_partido`, `estadisticas_jugador`, `notificaciones` | Gestión deportiva y actas digitales. Vistas: `vw_partidos`, `vw_tabla_posiciones`, `vw_goleadores`. |
| `pagos` | `planes`, `suscripciones`, `cobros`, `transacciones`, `liquidaciones`, `liquidacion_partidos`, `partidos_liquidados` | Planes Básico/Pro/Ultra, cobros a equipos, pagos con Flow y liquidaciones a árbitros y estadígrafos. |
| `auditoria` | `logs` | Bitácora de acciones relevantes (inicio de sesión, cambios de rol, cierre de actas, pagos, etc.). |
| `analytics` | `dim_tiempo`, `dim_equipo`, `dim_torneo`, `dim_jugador`, `fact_partidos`, `fact_estadisticas_jugador` | Modelo estrella para análisis. **La aplicación no lo usa**: se carga manualmente con `warehouse/cargar_warehouse.sql` (psql). |

## Modelo deportivo

Un torneo es de **básquetbol** (valor por defecto) o de **fútbol** (`torneos.deporte`). Los equipos se
inscriben en torneos (`torneo_equipos`) y los jugadores pertenecen a un equipo a través de
`equipo_jugador` (con historial en `transferencias`). Cada partido guarda su reloj (`periodo`,
`reloj_segundos`, `reloj_inicio`), su resultado (`resultados`) y los eventos del acta (`eventos_partido`).

```mermaid
erDiagram
    seguridad_usuarios ||--o{ deportivo_torneos : "organizador_id"
    deportivo_categorias ||--o{ deportivo_torneos : "categoria_id"
    deportivo_torneos ||--o{ deportivo_torneo_equipos : "torneo_id"
    deportivo_equipos ||--o{ deportivo_torneo_equipos : "equipo_id"
    deportivo_torneos ||--o{ deportivo_torneo_oficiales : "torneo_id"
    seguridad_usuarios ||--o{ deportivo_torneo_oficiales : "usuario_id"
    seguridad_usuarios ||--o{ deportivo_equipos : "entrenador_id"
    deportivo_equipos ||--o{ deportivo_equipo_jugador : "equipo_id"
    deportivo_jugadores ||--o{ deportivo_equipo_jugador : "jugador_id"
    seguridad_usuarios ||--o{ deportivo_jugadores : "usuario_id"
    deportivo_jugadores ||--o{ deportivo_transferencias : "jugador_id"
    deportivo_equipos ||--o{ deportivo_transferencias : "desde / hacia"
    deportivo_torneos ||--o{ deportivo_partidos : "torneo_id"
    deportivo_equipos ||--o{ deportivo_partidos : "local / visita"
    seguridad_usuarios ||--o{ deportivo_partidos : "arbitro / estadigrafo"
    deportivo_partidos ||--o| deportivo_resultados : "partido_id"
    deportivo_partidos ||--o{ deportivo_eventos_partido : "partido_id"
    deportivo_jugadores ||--o{ deportivo_eventos_partido : "jugador / asistencia / relacionado"
    deportivo_jugadores ||--o{ deportivo_estadisticas_jugador : "jugador_id"
    seguridad_usuarios ||--o{ deportivo_notificaciones : "usuario_id"
    deportivo_partidos ||--o{ deportivo_notificaciones : "partido_id"
    seguridad_roles ||--o{ seguridad_usuarios : "rol_id"
```

## Pagos, planes y liquidaciones

```mermaid
erDiagram
    pagos_planes ||--o{ pagos_suscripciones : "plan_codigo"
    seguridad_usuarios ||--o{ pagos_suscripciones : "usuario_id"
    deportivo_torneos ||--o{ pagos_cobros : "torneo_id"
    deportivo_equipos ||--o{ pagos_cobros : "equipo_id"
    deportivo_partidos ||--o{ pagos_cobros : "partido_id"
    seguridad_usuarios ||--o{ pagos_transacciones : "usuario_id"
    pagos_cobros ||--o{ pagos_transacciones : "cobro_id"
    pagos_suscripciones ||--o{ pagos_transacciones : "suscripcion_id"
    deportivo_torneos ||--o{ pagos_transacciones : "torneo_id"
    seguridad_usuarios ||--o{ pagos_liquidaciones : "oficial_id"
    deportivo_torneos ||--o{ pagos_liquidaciones : "torneo_id"
    pagos_liquidaciones ||--o{ pagos_liquidacion_partidos : "liquidacion_id"
    deportivo_partidos ||--o{ pagos_liquidacion_partidos : "partido_id"
    pagos_liquidaciones ||--o{ pagos_partidos_liquidados : "liquidacion_id"
    deportivo_partidos ||--o{ pagos_partidos_liquidados : "partido_id"
    seguridad_usuarios ||--o{ auditoria_logs : "usuario_id"
```

Una **transacción** es un intento de pago con Flow; puede corresponder a un cobro (inscripción o
planilla de un equipo) o a una suscripción a un plan. Las **liquidaciones** agrupan los partidos que se
pagan a un árbitro o estadígrafo; `partidos_liquidados` impide liquidar dos veces el mismo partido en la misma función (árbitro o estadígrafo).

## Migraciones

| Migración | Contenido |
|---|---|
| `1763450000000_linea-base` | Esquema original (cinco esquemas, tablas base y vistas). |
| `1763450100000_integridad` | Restricciones de integridad referencial y de datos. |
| `1763450200000_gestion-deportiva` | Gestión deportiva, actas digitales, seguridad de cuentas, notificaciones y pagos con Flow. |
| `1763450300000_planes-y-oficiales` | Planes Básico/Pro/Ultra, cobros y liquidaciones a oficiales. |
| `1763450400000_multideporte` | Básquetbol y fútbol: deporte del torneo, reloj del partido y eventos de básquetbol. |
| `1763450500000_indices-claves-foraneas` | Índices para las claves foráneas que no tenían uno. |

## Datos iniciales (`seeds/`)

| Archivo | Contenido | Cuándo |
|---|---|---|
| `01_roles.sql` | Los siete roles del sistema | Siempre (`npm run seed`) |
| `02_usuarios.sql` | Usuarios de prueba **sin acceso** (no tienen contraseña válida) | Siempre |
| `03_categorias.sql` | Categorías (Adulto, Juvenil, Senior, Damas) | Siempre |
| `04_datos_prueba.sql` | Equipos y torneos de fútbol (ids fijos: solo en una base recién creada) | Solo con `--demo` |
| `05_demo_completo.sql` | Copa Apertura completa: planteles, partidos, actas, cobros, liquidaciones y notificaciones | Solo con `--demo` |
| `06_demo_basquet.sql` | Liga de Básquetbol Apertura (FIBA) con fechas relativas a hoy | Solo con `--demo` |

El administrador y las cuentas de demostración se crean desde el backend (`npm run create-admin` y
`npm run create-demo-accounts`), nunca desde un seed: las contraseñas no se guardan en este repositorio.
