-- Prueba los PREPARE reales en la misma sesión, sin conservar filas de prueba.
\ir 003_crud.sql
BEGIN;
EXECUTE crear_usuario('aaaaaaaa-1111-4111-8111-111111111111', 'CRUD demo', NULL);
EXECUTE consultar_usuario('aaaaaaaa-1111-4111-8111-111111111111');
EXECUTE actualizar_usuario('aaaaaaaa-1111-4111-8111-111111111111', 'CRUD editado');
EXECUTE crear_sesion('bbbbbbbb-2222-4222-8222-222222222222', 'aaaaaaaa-1111-4111-8111-111111111111', 'S001', '2026-11-18T12:00:00Z');
EXECUTE consultar_sesion('bbbbbbbb-2222-4222-8222-222222222222');
EXECUTE actualizar_fecha_sesion('bbbbbbbb-2222-4222-8222-222222222222', '2026-11-19T12:00:00Z');
EXECUTE anular_sesion('bbbbbbbb-2222-4222-8222-222222222222');
EXECUTE desactivar_usuario('aaaaaaaa-1111-4111-8111-111111111111');
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM usuarios WHERE id='aaaaaaaa-1111-4111-8111-111111111111' AND alias='CRUD editado' AND activo=false) THEN RAISE EXCEPTION 'CRUD usuario inválido'; END IF;
  IF NOT EXISTS (SELECT 1 FROM sesiones_realizadas WHERE id='bbbbbbbb-2222-4222-8222-222222222222' AND estado='anulada' AND realizada_en='2026-11-19T12:00:00Z') THEN RAISE EXCEPTION 'CRUD sesión inválido'; END IF;
END; $$;
ROLLBACK;
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM usuarios WHERE id='aaaaaaaa-1111-4111-8111-111111111111') THEN RAISE EXCEPTION 'Rollback no eliminó fila de prueba'; END IF;
  RAISE NOTICE 'CRUD parametrizado y rollback OK';
END; $$;
