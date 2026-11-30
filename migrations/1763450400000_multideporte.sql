-- Up Migration
-- Multideporte: cada torneo es de básquetbol (prioridad, valor por defecto) o de fútbol.
--   · torneos.deporte: los torneos existentes quedan como FÚTBOL (sus datos son de fútbol).
--   · Reloj del acta en el servidor: segundos acumulados del periodo + instante en que se puso en marcha
--     (NULL = detenido). Así todos ven el mismo tiempo y el reloj no se avanza a mano minuto a minuto.
--   · periodo: cuarto en básquetbol (1-4, 5+ = prórrogas, reglamento FIBA); en fútbol queda en 1.
--   · Eventos de básquetbol: CANASTA (valor 1, 2 o 3 puntos), FALTA personal, FALTA_TECNICA y
--     TIEMPO_MUERTO (del equipo, sin jugador). El marcador se guarda en resultados (goles_* = puntos).
--   · Números de camiseta 0-99 (en básquetbol existe el 0).

ALTER TABLE deportivo.torneos
    ADD COLUMN deporte VARCHAR(12) NOT NULL DEFAULT 'FUTBOL'
        CONSTRAINT torneos_deporte_check CHECK (deporte IN ('BASQUETBOL', 'FUTBOL'));
ALTER TABLE deportivo.torneos ALTER COLUMN deporte SET DEFAULT 'BASQUETBOL';

ALTER TABLE deportivo.partidos
    ADD COLUMN periodo SMALLINT NOT NULL DEFAULT 1 CONSTRAINT partidos_periodo_check CHECK (periodo BETWEEN 1 AND 20),
    ADD COLUMN reloj_segundos INTEGER NOT NULL DEFAULT 0 CONSTRAINT partidos_reloj_segundos_check CHECK (reloj_segundos BETWEEN 0 AND 36000),
    ADD COLUMN reloj_inicio TIMESTAMPTZ;

ALTER TABLE deportivo.eventos_partido
    ADD COLUMN periodo SMALLINT CONSTRAINT eventos_partido_periodo_check CHECK (periodo BETWEEN 1 AND 20),
    ADD COLUMN valor SMALLINT CONSTRAINT eventos_partido_valor_check CHECK (valor IN (1, 2, 3));

ALTER TABLE deportivo.eventos_partido DROP CONSTRAINT IF EXISTS eventos_partido_tipo_evento_check;
ALTER TABLE deportivo.eventos_partido ADD CONSTRAINT eventos_partido_tipo_evento_check
    CHECK (tipo_evento IN ('GOL', 'ASISTENCIA', 'AMARILLA', 'ROJA', 'LESION', 'SUSTITUCION',
                           'CANASTA', 'FALTA', 'FALTA_TECNICA', 'TIEMPO_MUERTO'));
-- Una canasta siempre tiene valor; los demás eventos no.
ALTER TABLE deportivo.eventos_partido ADD CONSTRAINT eventos_partido_canasta_valor_check
    CHECK ((tipo_evento = 'CANASTA') = (valor IS NOT NULL));

ALTER TABLE deportivo.jugadores DROP CONSTRAINT IF EXISTS jugadores_numero_check;
ALTER TABLE deportivo.jugadores ADD CONSTRAINT jugadores_numero_check CHECK (numero BETWEEN 0 AND 99);

CREATE INDEX IF NOT EXISTS idx_torneos_deporte ON deportivo.torneos (deporte);

-- Down Migration
DROP INDEX IF EXISTS deportivo.idx_torneos_deporte;

DELETE FROM deportivo.eventos_partido WHERE tipo_evento IN ('CANASTA', 'FALTA', 'FALTA_TECNICA', 'TIEMPO_MUERTO');
ALTER TABLE deportivo.eventos_partido DROP CONSTRAINT IF EXISTS eventos_partido_canasta_valor_check;
ALTER TABLE deportivo.eventos_partido DROP CONSTRAINT IF EXISTS eventos_partido_tipo_evento_check;
ALTER TABLE deportivo.eventos_partido ADD CONSTRAINT eventos_partido_tipo_evento_check
    CHECK (tipo_evento IN ('GOL', 'ASISTENCIA', 'AMARILLA', 'ROJA', 'LESION', 'SUSTITUCION'));
ALTER TABLE deportivo.eventos_partido DROP COLUMN IF EXISTS valor;
ALTER TABLE deportivo.eventos_partido DROP COLUMN IF EXISTS periodo;

ALTER TABLE deportivo.partidos DROP COLUMN IF EXISTS reloj_inicio;
ALTER TABLE deportivo.partidos DROP COLUMN IF EXISTS reloj_segundos;
ALTER TABLE deportivo.partidos DROP COLUMN IF EXISTS periodo;

UPDATE deportivo.jugadores SET numero = NULL WHERE numero = 0;
ALTER TABLE deportivo.jugadores DROP CONSTRAINT IF EXISTS jugadores_numero_check;
ALTER TABLE deportivo.jugadores ADD CONSTRAINT jugadores_numero_check CHECK (numero BETWEEN 1 AND 99);

ALTER TABLE deportivo.torneos DROP COLUMN IF EXISTS deporte;
