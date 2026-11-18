-- Pruebas autocontenidas y reversibles. psql -v ON_ERROR_STOP=1 -f ...
BEGIN;
DO $$
DECLARE u uuid := 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
        s uuid := 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
BEGIN
  INSERT INTO usuarios(id, alias, id_usuario_grafo) VALUES (u, 'Prueba ficticia', 'TEST-USER-ISOLATED');
  INSERT INTO sesiones_realizadas(id, usuario_id, realizada_en) VALUES (s, u, now());
  INSERT INTO operaciones_persistencia(id, sesion_id, clave_idempotencia, tipo, hash_solicitud, payload)
    VALUES ('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee', s, 'TEST-CLAVE-ISOLATED', 'crear_bitacora', repeat('a',64), '{}');
  IF (SELECT count(*) FROM sesiones_realizadas WHERE id=s AND estado='pendiente') <> 1 THEN RAISE EXCEPTION 'sesion ausente'; END IF;
  UPDATE usuarios SET alias='Prueba modificada' WHERE id=u;
  IF (SELECT alias FROM usuarios WHERE id=u) <> 'Prueba modificada' THEN RAISE EXCEPTION 'actualizacion fallida'; END IF;
  BEGIN
    INSERT INTO usuarios(id, alias) VALUES (u, 'Duplicado');
    RAISE EXCEPTION 'se admitio PK duplicada';
  EXCEPTION WHEN unique_violation THEN NULL; END;
  BEGIN
    INSERT INTO operaciones_persistencia(id, sesion_id, clave_idempotencia, tipo, hash_solicitud, payload)
      VALUES ('ffffffff-ffff-4fff-8fff-ffffffffffff', s, 'TEST-CLAVE-ISOLATED', 'crear_bitacora', repeat('a',64), '{}');
    RAISE EXCEPTION 'se admitio clave idempotente duplicada';
  EXCEPTION WHEN unique_violation THEN NULL; END;
  BEGIN
    INSERT INTO sesiones_realizadas(id, usuario_id, realizada_en) VALUES ('cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'dddddddd-dddd-4ddd-8ddd-dddddddddddd', now());
    RAISE EXCEPTION 'se admitio FK inexistente';
  EXCEPTION WHEN foreign_key_violation THEN NULL; END;
  BEGIN
    UPDATE sesiones_realizadas SET estado='incorrecto' WHERE id=s;
    RAISE EXCEPTION 'se admitio estado invalido';
  EXCEPTION WHEN check_violation THEN NULL; END;
  BEGIN
    DELETE FROM usuarios WHERE id=u;
    RAISE EXCEPTION 'se permitio borrar usuario referenciado';
  EXCEPTION WHEN foreign_key_violation THEN NULL; END;
  UPDATE sesiones_realizadas SET estado='anulada' WHERE id=s;
  IF (SELECT estado FROM sesiones_realizadas WHERE id=s) <> 'anulada' THEN RAISE EXCEPTION 'anulacion fallida'; END IF;
  RAISE NOTICE 'Pruebas SQL OK; la transaccion se revierte';
END; $$;
ROLLBACK;
