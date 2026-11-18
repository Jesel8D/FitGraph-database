-- Solo datos ficticios. No actualiza ni sobrescribe filas existentes.
BEGIN;
INSERT INTO usuarios (id, alias, id_usuario_grafo) VALUES
 ('11111111-1111-4111-8111-111111111111', 'Ana demo', 'U001')
ON CONFLICT DO NOTHING;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM usuarios WHERE id='11111111-1111-4111-8111-111111111111' AND alias='Ana demo' AND id_usuario_grafo='U001') THEN
    RAISE EXCEPTION 'Conflicto con usuario de demostración; no se modificarán datos existentes';
  END IF;
END; $$;
-- El estado no afirma que Mongo haya sido escrito o verificado.
INSERT INTO sesiones_realizadas (id, usuario_id, id_sesion_planificada_grafo, realizada_en, estado)
SELECT '22222222-2222-4222-8222-222222222222', id, 'S001', '2026-11-18T12:00:00Z', 'pendiente'
FROM usuarios WHERE id = '11111111-1111-4111-8111-111111111111'
ON CONFLICT DO NOTHING;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM sesiones_realizadas WHERE id='22222222-2222-4222-8222-222222222222'
      AND usuario_id='11111111-1111-4111-8111-111111111111' AND id_sesion_planificada_grafo='S001'
      AND realizada_en='2026-11-18T12:00:00Z'::timestamptz) THEN
    RAISE EXCEPTION 'Conflicto con sesión de demostración; no se modificarán datos existentes';
  END IF;
END; $$;
COMMIT;
