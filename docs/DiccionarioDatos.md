# Diccionario de datos

Generado desde el esquema real (todas las migraciones de `migrations/` aplicadas).
Para regenerarlo tras una migración nueva, aplica las migraciones en una base y vuelve a consultar
el catálogo de PostgreSQL (`information_schema` y `pg_constraint`).

Convenciones: **PK** clave primaria · **FK** clave foránea (tabla referenciada) · **UQ** valor único ·
**Obligatorio** = `NOT NULL`.

## Esquema `seguridad`

### `seguridad.password_resets`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | bigint | Sí | PK | autoincremental |
| `usuario_id` | uuid | Sí | FK → `seguridad.usuarios` |  |
| `token_hash` | character | Sí | UQ |  |
| `expira_en` | timestamp with time zone | Sí |  |  |
| `usado_en` | timestamp with time zone | No |  |  |
| `creado_en` | timestamp with time zone | Sí |  | now() |

### `seguridad.roles`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `nombre` | varchar(50) | Sí | UQ |  |
| `descripcion` | text | No |  |  |

### `seguridad.usuarios`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | uuid | Sí | PK | gen_random_uuid() |
| `nombre` | varchar(100) | Sí |  |  |
| `apellido` | varchar(100) | Sí |  |  |
| `correo` | varchar(255) | Sí | UQ |  |
| `password_hash` | text | Sí |  |  |
| `telefono` | varchar(20) | No |  |  |
| `activo` | boolean | Sí |  | true |
| `fecha_creacion` | timestamp without time zone | Sí |  | CURRENT_TIMESTAMP |
| `rol_id` | integer | Sí | FK → `seguridad.roles` |  |
| `token_version` | integer | Sí |  | 0 |
| `acepta_privacidad_en` | timestamp with time zone | No |  |  |
| `recibe_notificaciones` | boolean | Sí |  | true |
| `notificaciones_leidas_hasta` | timestamp with time zone | No |  |  |
| `tarifa_partido` | numeric(10,0) | No |  |  |

## Esquema `deportivo`

### `deportivo.categorias`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `nombre` | varchar(100) | Sí | UQ |  |
| `edad_min` | smallint | No |  |  |
| `edad_max` | smallint | No |  |  |

### `deportivo.equipo_jugador`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `equipo_id` | integer | Sí | FK → `deportivo.equipos` |  |
| `jugador_id` | integer | Sí | FK → `deportivo.jugadores` |  |
| `fecha_desde` | date | Sí |  |  |
| `fecha_hasta` | date | No |  |  |
| `activo` | boolean | Sí |  | true |

### `deportivo.equipos`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `nombre` | varchar(150) | Sí | UQ |  |
| `escudo_url` | text | No |  |  |
| `fecha_creacion` | timestamp without time zone | No |  | CURRENT_TIMESTAMP |
| `entrenador` | varchar(150) | No |  |  |
| `entrenador_id` | uuid | No | FK → `seguridad.usuarios` |  |

### `deportivo.estadisticas_jugador`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `jugador_id` | integer | Sí | PK, FK → `deportivo.jugadores` |  |
| `partidos` | integer | No |  | 0 |
| `goles` | integer | No |  | 0 |
| `asistencias` | integer | No |  | 0 |
| `amarillas` | integer | No |  | 0 |
| `rojas` | integer | No |  | 0 |

### `deportivo.eventos_partido`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `partido_id` | integer | Sí | FK → `deportivo.partidos` |  |
| `jugador_id` | integer | No | FK → `deportivo.jugadores` |  |
| `tipo_evento` | varchar(50) | Sí |  |  |
| `minuto` | integer | Sí |  |  |
| `descripcion` | text | No |  |  |
| `lado` | varchar(10) | No |  |  |
| `asistencia_jugador_id` | integer | No | FK → `deportivo.jugadores` |  |
| `relacionado_jugador_id` | integer | No | FK → `deportivo.jugadores` |  |
| `registrado_por` | uuid | No | FK → `seguridad.usuarios` |  |
| `creado_en` | timestamp with time zone | Sí |  | now() |
| `periodo` | smallint | No |  |  |
| `valor` | smallint | No |  |  |

### `deportivo.jugadores`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `usuario_id` | uuid | No | FK → `seguridad.usuarios`, UQ |  |
| `rut` | varchar(20) | No | UQ |  |
| `fecha_nacimiento` | date | No |  |  |
| `posicion` | varchar(50) | No |  |  |
| `nombre` | varchar(150) | Sí |  |  |
| `numero` | smallint | No |  |  |

### `deportivo.liga`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | smallint | Sí | PK | 1 |
| `nombre` | varchar(200) | Sí |  | Liga Deportiva Comunal de Puente Alto |
| `descripcion` | text | No |  |  |
| `correo_contacto` | varchar(255) | No |  |  |
| `telefono` | varchar(30) | No |  |  |
| `recintos` | ARRAY | Sí |  | ARRAY['Cancha 1', 'Cancha 2', 'Estadio Municipal'] |
| `costo_inscripcion` | numeric(10,0) | Sí |  | 50000 |
| `actualizado_en` | timestamp with time zone | Sí |  | now() |

### `deportivo.notificaciones`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `usuario_id` | uuid | No | FK → `seguridad.usuarios` |  |
| `titulo` | varchar(200) | Sí |  |  |
| `mensaje` | text | Sí |  |  |
| `leida` | boolean | No |  | false |
| `fecha` | timestamp without time zone | No |  | CURRENT_TIMESTAMP |
| `tipo` | varchar(30) | Sí |  | resultado |
| `partido_id` | integer | No | FK → `deportivo.partidos` |  |

### `deportivo.partidos`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `torneo_id` | integer | Sí | FK → `deportivo.torneos` |  |
| `equipo_local` | integer | Sí | FK → `deportivo.equipos` |  |
| `equipo_visita` | integer | Sí | FK → `deportivo.equipos` |  |
| `fecha_partido` | timestamp without time zone | No |  |  |
| `cancha` | varchar(200) | No |  |  |
| `estado` | varchar(30) | Sí |  | PROGRAMADO |
| `jornada` | smallint | Sí |  | 1 |
| `arbitro_id` | uuid | No | FK → `seguridad.usuarios` |  |
| `estadigrafo_id` | uuid | No | FK → `seguridad.usuarios` |  |
| `minuto` | smallint | Sí |  | 0 |
| `alineacion` | jsonb | No |  |  |
| `iniciado_en` | timestamp with time zone | No |  |  |
| `acta_cerrada_en` | timestamp with time zone | No |  |  |
| `acta_cerrada_por` | uuid | No | FK → `seguridad.usuarios` |  |
| `actualizado_en` | timestamp with time zone | Sí |  | now() |
| `doble_funcion` | boolean | Sí |  | false |
| `informe_arbitral` | text | No |  |  |
| `acta_validada_en` | timestamp with time zone | No |  |  |
| `acta_validada_por` | uuid | No | FK → `seguridad.usuarios` |  |
| `periodo` | smallint | Sí |  | 1 |
| `reloj_segundos` | integer | Sí |  | 0 |
| `reloj_inicio` | timestamp with time zone | No |  |  |

### `deportivo.resultados`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `partido_id` | integer | Sí | PK, FK → `deportivo.partidos` |  |
| `goles_local` | integer | No |  | 0 |
| `goles_visita` | integer | No |  | 0 |
| `registrado_por` | uuid | No | FK → `seguridad.usuarios` |  |
| `fecha_registro` | timestamp without time zone | No |  | CURRENT_TIMESTAMP |

### `deportivo.torneo_equipos`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `torneo_id` | integer | Sí | FK → `deportivo.torneos` |  |
| `equipo_id` | integer | Sí | FK → `deportivo.equipos` |  |
| `estado_inscripcion` | varchar(20) | Sí |  | PENDIENTE |
| `fecha_inscripcion` | timestamp with time zone | Sí |  | now() |

### `deportivo.torneo_oficiales`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `torneo_id` | integer | Sí | PK, FK → `deportivo.torneos` |  |
| `usuario_id` | uuid | Sí | PK, FK → `seguridad.usuarios` |  |
| `tarifa` | numeric(10,0) | Sí |  |  |

### `deportivo.torneos`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `nombre` | varchar(200) | Sí |  |  |
| `categoria_id` | integer | Sí | FK → `deportivo.categorias` |  |
| `fecha_inicio` | date | Sí |  |  |
| `fecha_fin` | date | No |  |  |
| `estado` | varchar(30) | Sí |  |  |
| `cupos` | smallint | Sí |  | 10 |
| `formato` | varchar(30) | Sí |  | LIGA |
| `costo_inscripcion` | numeric(10,0) | No |  |  |
| `organizador_id` | uuid | No | FK → `seguridad.usuarios` |  |
| `deporte` | varchar(12) | Sí |  | BASQUETBOL |

### `deportivo.transferencias`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `jugador_id` | integer | Sí | FK → `deportivo.jugadores` |  |
| `desde_equipo_id` | integer | No | FK → `deportivo.equipos` |  |
| `hacia_equipo_id` | integer | No | FK → `deportivo.equipos` |  |
| `fecha` | timestamp with time zone | Sí |  | now() |
| `registrado_por` | uuid | No | FK → `seguridad.usuarios` |  |

### `deportivo.vw_goleadores` (vista)

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `nombre` | varchar(100) | — |  |  |
| `apellido` | varchar(100) | — |  |  |
| `goles` | integer | — |  |  |

### `deportivo.vw_partidos` (vista)

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | — |  |  |
| `equipo_local` | varchar(150) | — |  |  |
| `equipo_visita` | varchar(150) | — |  |  |
| `fecha_partido` | timestamp without time zone | — |  |  |
| `estado` | varchar(30) | — |  |  |

### `deportivo.vw_tabla_posiciones` (vista)

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | — |  |  |
| `nombre` | varchar(150) | — |  |  |

## Esquema `pagos`

### `pagos.cobros`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `torneo_id` | integer | Sí | FK → `deportivo.torneos` |  |
| `equipo_id` | integer | Sí | FK → `deportivo.equipos` |  |
| `partido_id` | integer | No | FK → `deportivo.partidos` |  |
| `tipo` | varchar(12) | Sí |  |  |
| `concepto` | varchar(200) | Sí |  |  |
| `monto` | numeric(10,0) | Sí |  |  |
| `estado` | varchar(10) | Sí |  | PENDIENTE |
| `creado_por` | uuid | No | FK → `seguridad.usuarios` |  |
| `creado_en` | timestamp with time zone | Sí |  | now() |
| `pagado_en` | timestamp with time zone | No |  |  |

### `pagos.liquidacion_partidos`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `liquidacion_id` | integer | Sí | PK, FK → `pagos.liquidaciones` |  |
| `partido_id` | integer | Sí | PK, FK → `deportivo.partidos` |  |
| `funcion` | varchar(12) | Sí | PK |  |
| `tarifa` | numeric(10,0) | Sí |  |  |

### `pagos.liquidaciones`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `oficial_id` | uuid | Sí | FK → `seguridad.usuarios` |  |
| `creada_por` | uuid | No | FK → `seguridad.usuarios` |  |
| `torneo_id` | integer | No | FK → `deportivo.torneos` |  |
| `cantidad_partidos` | integer | Sí |  |  |
| `monto_total` | numeric(12,0) | Sí |  |  |
| `estado` | varchar(10) | Sí |  | PENDIENTE |
| `medio_pago` | varchar(40) | No |  |  |
| `referencia` | varchar(100) | No |  |  |
| `pagada_en` | timestamp with time zone | No |  |  |
| `observacion` | text | No |  |  |
| `creada_en` | timestamp with time zone | Sí |  | now() |

### `pagos.partidos_liquidados`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `partido_id` | integer | Sí | PK, FK → `deportivo.partidos` |  |
| `funcion` | varchar(12) | Sí | PK |  |
| `liquidacion_id` | integer | Sí | FK → `pagos.liquidaciones` |  |

### `pagos.planes`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `codigo` | varchar(20) | Sí | PK |  |
| `nombre` | varchar(60) | Sí |  |  |
| `descripcion` | text | No |  |  |
| `nivel` | smallint | Sí | UQ |  |
| `precio_semana` | numeric(10,0) | Sí |  |  |
| `precio_mes` | numeric(10,0) | Sí |  |  |
| `precio_anio` | numeric(10,0) | Sí |  |  |
| `activo` | boolean | Sí |  | true |
| `actualizado_en` | timestamp with time zone | Sí |  | now() |

### `pagos.suscripciones`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `usuario_id` | uuid | Sí | FK → `seguridad.usuarios` |  |
| `plan_codigo` | varchar(20) | Sí | FK → `pagos.planes` |  |
| `periodo` | varchar(10) | Sí |  |  |
| `monto` | numeric(10,0) | Sí |  |  |
| `estado` | varchar(12) | Sí |  | PENDIENTE |
| `inicio` | timestamp with time zone | No |  |  |
| `fin` | timestamp with time zone | No |  |  |
| `aviso_vencimiento_en` | timestamp with time zone | No |  |  |
| `creada_en` | timestamp with time zone | Sí |  | now() |

### `pagos.transacciones`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `usuario_id` | uuid | No | FK → `seguridad.usuarios` |  |
| `monto` | numeric(10,2) | No |  |  |
| `estado` | varchar(20) | Sí |  | PENDIENTE |
| `flow_id` | varchar(255) | No |  |  |
| `fecha` | timestamp without time zone | No |  | CURRENT_TIMESTAMP |
| `equipo_id` | integer | No | FK → `deportivo.equipos` |  |
| `torneo_id` | integer | No | FK → `deportivo.torneos` |  |
| `orden_comercio` | varchar(60) | No | UQ |  |
| `flow_token` | varchar(255) | No |  |  |
| `correo_pagador` | varchar(255) | No |  |  |
| `medio_pago` | varchar(60) | No |  |  |
| `fecha_pago` | timestamp with time zone | No |  |  |
| `actualizado_en` | timestamp with time zone | Sí |  | now() |
| `tipo` | varchar(12) | Sí |  | INSCRIPCION |
| `cobro_id` | integer | No | FK → `pagos.cobros` |  |
| `suscripcion_id` | integer | No | FK → `pagos.suscripciones` |  |
| `concepto` | varchar(200) | No |  |  |

## Esquema `auditoria`

### `auditoria.logs`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | bigint | Sí | PK | autoincremental |
| `usuario_id` | uuid | No | FK → `seguridad.usuarios` |  |
| `accion` | varchar(200) | No |  |  |
| `tabla_afectada` | varchar(100) | No |  |  |
| `fecha` | timestamp without time zone | No |  | CURRENT_TIMESTAMP |
| `registro_id` | varchar(100) | No |  |  |
| `detalle` | jsonb | No |  |  |
| `ip` | varchar(64) | No |  |  |

## Esquema `analytics`

### `analytics.dim_equipo`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `equipo_id` | integer | Sí | UQ |  |
| `nombre` | varchar(150) | Sí |  |  |

### `analytics.dim_jugador`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `jugador_id` | integer | Sí | UQ |  |
| `nombre_completo` | varchar(200) | No |  |  |
| `posicion` | varchar(50) | No |  |  |

### `analytics.dim_tiempo`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `fecha` | date | Sí | UQ |  |
| `anio` | integer | Sí |  |  |
| `trimestre` | integer | Sí |  |  |
| `mes` | integer | Sí |  |  |
| `nombre_mes` | varchar(20) | Sí |  |  |
| `semana` | integer | Sí |  |  |
| `dia` | integer | Sí |  |  |
| `dia_semana` | integer | Sí |  |  |
| `nombre_dia` | varchar(20) | Sí |  |  |

### `analytics.dim_torneo`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | integer | Sí | PK | autoincremental |
| `torneo_id` | integer | Sí | UQ |  |
| `nombre` | varchar(200) | Sí |  |  |
| `categoria` | varchar(100) | No |  |  |

### `analytics.fact_estadisticas_jugador`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | bigint | Sí | PK | autoincremental |
| `tiempo_id` | integer | Sí | FK → `analytics.dim_tiempo` |  |
| `jugador_id` | integer | Sí | FK → `analytics.dim_jugador` |  |
| `partidos` | integer | No |  | 0 |
| `goles` | integer | No |  | 0 |
| `asistencias` | integer | No |  | 0 |
| `amarillas` | integer | No |  | 0 |
| `rojas` | integer | No |  | 0 |

### `analytics.fact_partidos`

| Columna | Tipo | Obligatorio | Clave | Por defecto |
|---|---|---|---|---|
| `id` | bigint | Sí | PK | autoincremental |
| `tiempo_id` | integer | Sí | FK → `analytics.dim_tiempo` |  |
| `torneo_id` | integer | Sí | FK → `analytics.dim_torneo` |  |
| `equipo_local_id` | integer | Sí | FK → `analytics.dim_equipo` |  |
| `equipo_visita_id` | integer | Sí | FK → `analytics.dim_equipo` |  |
| `goles_local` | integer | No |  | 0 |
| `goles_visita` | integer | No |  | 0 |

