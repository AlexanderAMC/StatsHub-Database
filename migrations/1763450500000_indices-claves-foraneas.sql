-- Up Migration
-- Índices para las claves foráneas que no tenían uno. PostgreSQL no los crea solo: sin ellos, los JOIN y
-- los borrados en cascada (o las comprobaciones RESTRICT) recorren la tabla completa. Hoy los datos son
-- pocos, pero estas consultas crecen con cada partido, evento y pago registrado.
-- Solo agrega índices: no cambia datos ni reglas. IF NOT EXISTS permite aplicarla sobre bases que ya
-- tengan alguno creado a mano.

CREATE INDEX IF NOT EXISTS idx_partidos_acta_validada_por ON deportivo.partidos (acta_validada_por);
CREATE INDEX IF NOT EXISTS idx_partidos_acta_cerrada_por ON deportivo.partidos (acta_cerrada_por);
CREATE INDEX IF NOT EXISTS idx_eventos_registrado_por ON deportivo.eventos_partido (registrado_por);
CREATE INDEX IF NOT EXISTS idx_eventos_asistencia_jugador ON deportivo.eventos_partido (asistencia_jugador_id);
CREATE INDEX IF NOT EXISTS idx_eventos_relacionado_jugador ON deportivo.eventos_partido (relacionado_jugador_id);
CREATE INDEX IF NOT EXISTS idx_notificaciones_partido ON deportivo.notificaciones (partido_id);
CREATE INDEX IF NOT EXISTS idx_transferencias_desde_equipo ON deportivo.transferencias (desde_equipo_id);
CREATE INDEX IF NOT EXISTS idx_transferencias_hacia_equipo ON deportivo.transferencias (hacia_equipo_id);
CREATE INDEX IF NOT EXISTS idx_transferencias_registrado_por ON deportivo.transferencias (registrado_por);
CREATE INDEX IF NOT EXISTS idx_torneo_oficiales_usuario ON deportivo.torneo_oficiales (usuario_id);
CREATE INDEX IF NOT EXISTS idx_transacciones_cobro ON pagos.transacciones (cobro_id);
CREATE INDEX IF NOT EXISTS idx_transacciones_torneo ON pagos.transacciones (torneo_id);
CREATE INDEX IF NOT EXISTS idx_transacciones_suscripcion ON pagos.transacciones (suscripcion_id);
CREATE INDEX IF NOT EXISTS idx_suscripciones_plan ON pagos.suscripciones (plan_codigo);
CREATE INDEX IF NOT EXISTS idx_cobros_partido ON pagos.cobros (partido_id);
CREATE INDEX IF NOT EXISTS idx_cobros_creado_por ON pagos.cobros (creado_por);
CREATE INDEX IF NOT EXISTS idx_liquidaciones_creada_por ON pagos.liquidaciones (creada_por);
CREATE INDEX IF NOT EXISTS idx_liquidaciones_torneo ON pagos.liquidaciones (torneo_id);
CREATE INDEX IF NOT EXISTS idx_liquidacion_partidos_partido ON pagos.liquidacion_partidos (partido_id);
CREATE INDEX IF NOT EXISTS idx_partidos_liquidados_liquidacion ON pagos.partidos_liquidados (liquidacion_id);

-- Down Migration
DROP INDEX IF EXISTS pagos.idx_partidos_liquidados_liquidacion;
DROP INDEX IF EXISTS pagos.idx_liquidacion_partidos_partido;
DROP INDEX IF EXISTS pagos.idx_liquidaciones_torneo;
DROP INDEX IF EXISTS pagos.idx_liquidaciones_creada_por;
DROP INDEX IF EXISTS pagos.idx_cobros_creado_por;
DROP INDEX IF EXISTS pagos.idx_cobros_partido;
DROP INDEX IF EXISTS pagos.idx_suscripciones_plan;
DROP INDEX IF EXISTS pagos.idx_transacciones_suscripcion;
DROP INDEX IF EXISTS pagos.idx_transacciones_torneo;
DROP INDEX IF EXISTS pagos.idx_transacciones_cobro;
DROP INDEX IF EXISTS deportivo.idx_torneo_oficiales_usuario;
DROP INDEX IF EXISTS deportivo.idx_transferencias_registrado_por;
DROP INDEX IF EXISTS deportivo.idx_transferencias_hacia_equipo;
DROP INDEX IF EXISTS deportivo.idx_transferencias_desde_equipo;
DROP INDEX IF EXISTS deportivo.idx_notificaciones_partido;
DROP INDEX IF EXISTS deportivo.idx_eventos_relacionado_jugador;
DROP INDEX IF EXISTS deportivo.idx_eventos_asistencia_jugador;
DROP INDEX IF EXISTS deportivo.idx_eventos_registrado_por;
DROP INDEX IF EXISTS deportivo.idx_partidos_acta_cerrada_por;
DROP INDEX IF EXISTS deportivo.idx_partidos_acta_validada_por;
