-- =====================================
-- DEMOSTRACIÓN DE BÁSQUETBOL
-- =====================================
-- Requisito: migración 1763450400000_multideporte y seeds 01..03 (02 crea el árbitro y el estadígrafo).
-- Liga de Básquetbol Apertura (reglamento FIBA) con fechas relativas a hoy:
--   · 6 equipos con 10 jugadores (Base, Escolta, Alero, Ala-pívot, Pívot) y números 0-99.
--   · Todos contra todos (5 jornadas): jornadas 1-3 jugadas con canastas de 1, 2 y 3 puntos por cuarto,
--     cambios, faltas y tiempos muertos; jornada 4 hoy (lista para abrir el acta con el reloj); jornada 5 por jugar.
-- Se puede ejecutar varias veces: si la liga ya existe, no hace nada.

DO $$
DECLARE
    v_torneo      INT;
    v_categoria   INT;
    v_arbitro     UUID;
    v_estadigrafo UUID;
    v_inicio      DATE := CURRENT_DATE - 21;          -- jornada 1 = hace 3 semanas
    v_equipos     INT[] := '{}';
    v_nombres_eq  TEXT[] := ARRAY['Toros de Puente Alto','Halcones de La Florida','Cóndores del Maipo',
                                  'Lobos del Sur','Titanes de San Bernardo','Águilas de la Cordillera'];
    v_entrenador  TEXT[] := ARRAY['Rodrigo Saavedra','Claudia Ibáñez','Mauricio Pérez','Andrea Lagos','Felipe Rivas','Carolina Mena'];
    v_nombres     TEXT[] := ARRAY['Matías','Benjamín','Vicente','Martín','Joaquín','Agustín','Tomás','Cristóbal',
                                  'Sebastián','Diego','Nicolás','Felipe','Ignacio','Lucas','Maximiliano','Gaspar',
                                  'Bastián','Fernando','Rodrigo','Claudio','Javier','Gonzalo','Andrés','Pablo'];
    v_apellidos   TEXT[] := ARRAY['Sandoval','Navarro','Vergara','Cáceres','Bustos','Riquelme','Orellana','Salinas',
                                  'Carrasco','Figueroa','Jara','Molina','Vidal','Pizarro','Miranda','Saavedra',
                                  'Aguilera','Gallardo','Leiva','Bravo','Cortés','Moya','Paredes','Toledo'];
    v_numeros     INT[] := ARRAY[0, 4, 5, 7, 8, 10, 11, 13, 15, 23];
    v_posiciones  TEXT[] := ARRAY['Base','Base','Escolta','Escolta','Alero','Alero','Ala-pívot','Ala-pívot','Pívot','Pívot'];
    -- Todos contra todos (índices sobre v_equipos), 3 partidos por jornada.
    v_fixture     INT[][] := ARRAY[
        [1,2],[3,4],[5,6],   [1,3],[2,5],[4,6],   [1,4],[2,6],[3,5],   [1,5],[2,4],[3,6],   [1,6],[2,3],[4,5]];
    v_horas       TIME[] := ARRAY['18:00','19:30','21:00'];
    v_canchas     TEXT[] := ARRAY['Gimnasio Municipal','Polideportivo Sur','Gimnasio Municipal'];
    v_i INT; v_k INT; v_j INT; v_q INT; v_side INT;
    v_eq INT; v_jug INT; v_partido INT; v_estado TEXT; v_fecha TIMESTAMP;
    v_local INT; v_visita INT;
    v_roster INT[]; v_cancha INT[];
    v_alineacion JSONB;
    v_pts INT[]; v_meta INT; v_val INT; v_seed BIGINT; v_n INT;
    v_fouls JSONB;
    v_entra INT; v_sale INT;
BEGIN
    IF EXISTS (SELECT 1 FROM deportivo.torneos WHERE nombre = 'Liga de Básquetbol Apertura') THEN
        RAISE NOTICE '06_demo_basquet: la liga ya estaba cargada';
        RETURN;
    END IF;

    SELECT id INTO v_categoria FROM deportivo.categorias WHERE nombre = 'Adulto';
    SELECT id INTO v_arbitro FROM seguridad.usuarios WHERE correo = 'arbitro@statshub.cl';
    SELECT id INTO v_estadigrafo FROM seguridad.usuarios WHERE correo = 'estadigrafo@statshub.cl';

    INSERT INTO deportivo.torneos (nombre, categoria_id, fecha_inicio, fecha_fin, estado, cupos, formato, costo_inscripcion, deporte)
    VALUES ('Liga de Básquetbol Apertura', v_categoria, v_inicio, v_inicio + 7 * 4 + 7, 'ACTIVO', 8, 'LIGA', 40000, 'BASQUETBOL')
    RETURNING id INTO v_torneo;

    IF v_arbitro IS NOT NULL AND v_estadigrafo IS NOT NULL THEN
        INSERT INTO deportivo.torneo_oficiales (torneo_id, usuario_id, tarifa)
        VALUES (v_torneo, v_arbitro, 20000), (v_torneo, v_estadigrafo, 12000)
        ON CONFLICT DO NOTHING;
    END IF;

    -- ---------- Equipos y planteles ----------
    FOR v_i IN 1..6 LOOP
        INSERT INTO deportivo.equipos (nombre, entrenador) VALUES (v_nombres_eq[v_i], v_entrenador[v_i])
        ON CONFLICT (nombre) DO UPDATE SET entrenador = EXCLUDED.entrenador
        RETURNING id INTO v_eq;
        v_equipos := v_equipos || v_eq;
        INSERT INTO deportivo.torneo_equipos (torneo_id, equipo_id, estado_inscripcion) VALUES (v_torneo, v_eq, 'INSCRITO')
        ON CONFLICT (torneo_id, equipo_id) DO NOTHING;

        FOR v_k IN 1..10 LOOP
            INSERT INTO deportivo.jugadores (nombre, fecha_nacimiento, posicion, numero)
            VALUES (v_nombres[1 + ((v_i * 5 + v_k * 7) % 24)] || ' ' || v_apellidos[1 + ((v_i * 11 + v_k * 3) % 24)],
                    DATE '1992-01-01' + ((v_i * 613 + v_k * 389) % 4300),
                    v_posiciones[v_k], v_numeros[v_k])
            RETURNING id INTO v_jug;
            INSERT INTO deportivo.equipo_jugador (equipo_id, jugador_id, fecha_desde) VALUES (v_eq, v_jug, v_inicio - 30);
            INSERT INTO deportivo.estadisticas_jugador (jugador_id) VALUES (v_jug);
        END LOOP;
    END LOOP;

    CREATE TEMP TABLE tmp_ev (
        periodo SMALLINT, minuto SMALLINT, orden INT, lado TEXT, tipo TEXT, jugador INT, valor SMALLINT,
        asistencia INT, relacionado INT, descripcion TEXT
    ) ON COMMIT DROP;

    -- ---------- Partidos ----------
    FOR v_j IN 1..5 LOOP
        FOR v_k IN 1..3 LOOP
            v_local := v_equipos[v_fixture[(v_j - 1) * 3 + v_k][1]];
            v_visita := v_equipos[v_fixture[(v_j - 1) * 3 + v_k][2]];
            v_fecha := (v_inicio + 7 * (v_j - 1)) + v_horas[v_k];
            v_estado := CASE WHEN v_j <= 3 THEN 'FINALIZADO' ELSE 'PROGRAMADO' END;

            INSERT INTO deportivo.partidos (torneo_id, jornada, equipo_local, equipo_visita, fecha_partido, cancha, estado, arbitro_id, estadigrafo_id)
            VALUES (v_torneo, v_j, v_local, v_visita, v_fecha, v_canchas[v_k], v_estado, v_arbitro, v_estadigrafo)
            RETURNING id INTO v_partido;
            CONTINUE WHEN v_estado <> 'FINALIZADO';

            DELETE FROM tmp_ev;
            v_pts := ARRAY[0, 0];
            v_alineacion := '{}'::jsonb;

            FOR v_side IN 1..2 LOOP
                v_eq := CASE WHEN v_side = 1 THEN v_local ELSE v_visita END;
                SELECT array_agg(ej.jugador_id ORDER BY j.numero) INTO v_roster
                FROM deportivo.equipo_jugador ej JOIN deportivo.jugadores j ON j.id = ej.jugador_id
                WHERE ej.equipo_id = v_eq AND ej.activo;
                -- Quinteto inicial: los 5 primeros números; en el 3.º cuarto entran dos del banco.
                v_cancha := v_roster[1:5];
                v_alineacion := v_alineacion || jsonb_build_object(CASE WHEN v_side = 1 THEN 'home' ELSE 'away' END, to_jsonb(v_cancha));
                v_fouls := '{}'::jsonb;

                FOR v_q IN 1..4 LOOP
                    IF v_q = 3 THEN
                        FOR v_n IN 1..2 LOOP
                            v_sale := v_cancha[6 - v_n];
                            v_entra := v_roster[5 + v_n];
                            v_cancha[6 - v_n] := v_entra;
                            INSERT INTO tmp_ev VALUES (3, 0, v_n, CASE WHEN v_side = 1 THEN 'LOCAL' ELSE 'VISITA' END,
                                                       'SUSTITUCION', v_sale, NULL, NULL, v_entra, NULL);
                        END LOOP;
                    END IF;

                    -- Puntos del cuarto: entre 13 y 24 (los locales un poco más).
                    v_meta := 13 + (abs(hashtext('q' || v_partido || '-' || v_side || '-' || v_q)::bigint) % 10) + CASE WHEN v_side = 1 THEN 2 ELSE 0 END;
                    v_n := 0;
                    WHILE v_n < v_meta LOOP
                        v_seed := abs(hashtext('c' || v_partido || '-' || v_side || '-' || v_q || '-' || v_n)::bigint);
                        v_val := CASE WHEN v_seed % 20 < 3 THEN 1 WHEN v_seed % 20 < 8 THEN 3 ELSE 2 END;
                        -- Anotan más los aleros, escoltas y pívots que el base.
                        v_jug := v_cancha[1 + (v_seed / 7) % 5];
                        INSERT INTO tmp_ev VALUES (v_q, (v_seed / 11) % 10, 100 + v_n, CASE WHEN v_side = 1 THEN 'LOCAL' ELSE 'VISITA' END,
                            'CANASTA', v_jug, v_val,
                            CASE WHEN v_val > 1 AND v_seed % 3 = 0 THEN v_cancha[1 + ((v_seed / 7) + 1) % 5] END, NULL, NULL);
                        v_n := v_n + v_val;
                    END LOOP;
                    v_pts[v_side] := v_pts[v_side] + v_n;

                    -- Faltas del cuarto (2 a 5 por equipo), sin pasar de 4 por jugador.
                    FOR v_n IN 1..(2 + abs(hashtext('f' || v_partido || '-' || v_side || '-' || v_q)::bigint) % 4) LOOP
                        v_seed := abs(hashtext('fj' || v_partido || '-' || v_side || '-' || v_q || '-' || v_n)::bigint);
                        v_jug := v_cancha[1 + v_seed % 5];
                        CONTINUE WHEN COALESCE((v_fouls ->> v_jug::text)::int, 0) >= 4;
                        v_fouls := jsonb_set(v_fouls, ARRAY[v_jug::text], to_jsonb(COALESCE((v_fouls ->> v_jug::text)::int, 0) + 1));
                        INSERT INTO tmp_ev VALUES (v_q, (v_seed / 13) % 10, 200 + v_n, CASE WHEN v_side = 1 THEN 'LOCAL' ELSE 'VISITA' END,
                            'FALTA', v_jug, NULL, NULL, NULL, NULL);
                    END LOOP;

                    -- Un tiempo muerto en los cuartos pares.
                    IF v_q % 2 = 0 THEN
                        INSERT INTO tmp_ev VALUES (v_q, 6 + v_side, 300, CASE WHEN v_side = 1 THEN 'LOCAL' ELSE 'VISITA' END,
                            'TIEMPO_MUERTO', NULL, NULL, NULL, NULL, NULL);
                    END IF;
                END LOOP;
            END LOOP;

            -- En básquetbol no hay empates: si quedaron iguales, un tiro libre final del local.
            IF v_pts[1] = v_pts[2] THEN
                INSERT INTO tmp_ev VALUES (4, 9, 999, 'LOCAL', 'CANASTA', (v_alineacion -> 'home' ->> 0)::int, 1, NULL, NULL, NULL);
                v_pts[1] := v_pts[1] + 1;
            END IF;

            INSERT INTO deportivo.eventos_partido
                (partido_id, jugador_id, asistencia_jugador_id, relacionado_jugador_id, tipo_evento, lado, minuto, periodo, valor,
                 descripcion, registrado_por, creado_en)
            SELECT v_partido, jugador, asistencia, relacionado, tipo, lado, minuto, periodo, valor, descripcion, v_estadigrafo,
                   v_fecha + make_interval(mins => (periodo - 1) * 12 + minuto)
            FROM tmp_ev
            ORDER BY periodo, minuto, orden;

            INSERT INTO deportivo.resultados (partido_id, goles_local, goles_visita, registrado_por, fecha_registro)
            VALUES (v_partido, v_pts[1], v_pts[2], v_estadigrafo, v_fecha + INTERVAL '2 hours');

            UPDATE deportivo.partidos
               SET alineacion = v_alineacion, periodo = 4, reloj_segundos = 600, minuto = 10, iniciado_en = v_fecha,
                   acta_cerrada_en = v_fecha + INTERVAL '2 hours', acta_cerrada_por = v_estadigrafo,
                   acta_validada_en = CASE WHEN v_j <= 2 THEN v_fecha + INTERVAL '1 day' END,
                   acta_validada_por = CASE WHEN v_j <= 2 THEN v_arbitro END,
                   informe_arbitral = CASE WHEN v_j <= 2 THEN 'Partido disputado con normalidad. Sin incidentes que informar.' END
             WHERE id = v_partido;
        END LOOP;
    END LOOP;

    -- Estadísticas acumuladas (puntos en la columna goles) de los jugadores de la liga.
    UPDATE deportivo.estadisticas_jugador s
       SET goles = COALESCE((SELECT SUM(valor) FROM deportivo.eventos_partido e WHERE e.jugador_id = s.jugador_id AND e.tipo_evento = 'CANASTA'), 0),
           asistencias = (SELECT count(*) FROM deportivo.eventos_partido e WHERE e.asistencia_jugador_id = s.jugador_id AND e.tipo_evento = 'CANASTA'),
           partidos = (SELECT count(*) FROM deportivo.partidos p
                       JOIN deportivo.equipo_jugador ej ON ej.jugador_id = s.jugador_id AND ej.equipo_id IN (p.equipo_local, p.equipo_visita)
                       WHERE p.torneo_id = v_torneo AND p.estado = 'FINALIZADO')
     WHERE s.jugador_id IN (SELECT ej.jugador_id FROM deportivo.equipo_jugador ej WHERE ej.equipo_id = ANY(v_equipos));

    -- Notificaciones de resultados de la última jornada jugada y aviso de la jornada de hoy.
    INSERT INTO deportivo.notificaciones (usuario_id, titulo, mensaje, tipo, partido_id, fecha)
    SELECT NULL, 'Resultado final', el.nombre || ' ' || r.goles_local || ' - ' || r.goles_visita || ' ' || ev.nombre,
           'resultado', p.id, p.fecha_partido + INTERVAL '2 hours'
    FROM deportivo.partidos p
    JOIN deportivo.resultados r ON r.partido_id = p.id
    JOIN deportivo.equipos el ON el.id = p.equipo_local
    JOIN deportivo.equipos ev ON ev.id = p.equipo_visita
    WHERE p.torneo_id = v_torneo AND p.jornada = 3;

    INSERT INTO deportivo.notificaciones (usuario_id, titulo, mensaje, tipo, fecha)
    VALUES (NULL, 'Básquetbol: jornada 4 hoy', 'Hoy se juega la jornada 4 de la Liga de Básquetbol Apertura.', 'recordatorio', now() - INTERVAL '1 hour');
END $$;
