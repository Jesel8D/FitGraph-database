-- Catálogo parametrizado con PREPARE: ejecutar en una sesión psql; no ejecuta operaciones por sí solo.
PREPARE crear_usuario (uuid, text, text) AS
  INSERT INTO usuarios (id, alias, id_usuario_grafo) VALUES ($1, $2, $3) RETURNING *;
PREPARE consultar_usuario (uuid) AS SELECT * FROM usuarios WHERE id = $1;
PREPARE actualizar_usuario (uuid, text) AS UPDATE usuarios SET alias = $2 WHERE id = $1 AND activo RETURNING *;
PREPARE desactivar_usuario (uuid) AS UPDATE usuarios SET activo = false WHERE id = $1 RETURNING *;
PREPARE crear_sesion (uuid, uuid, text, timestamptz) AS
  INSERT INTO sesiones_realizadas (id, usuario_id, id_sesion_planificada_grafo, realizada_en)
  VALUES ($1, $2, $3, $4) RETURNING *;
PREPARE consultar_sesion (uuid) AS SELECT * FROM sesiones_realizadas WHERE id = $1;
PREPARE actualizar_fecha_sesion (uuid, timestamptz) AS
  UPDATE sesiones_realizadas SET realizada_en = $2, actualizado_en = now()
  WHERE id = $1 AND estado <> 'anulada' RETURNING *;
PREPARE anular_sesion (uuid) AS
  UPDATE sesiones_realizadas SET estado = 'anulada', actualizado_en = now()
  WHERE id = $1 AND estado <> 'anulada' RETURNING *;
-- Estas operaciones son primitivas: la futura API debe coordinar Mongo y verificar identidad en Neo4j.
