// C-05: S003 tiene equipamiento faltante, S002 no tiene entorno (NO_EVALUABLE).
// Devuelve UNA fila por ejercicio programado con faltantes como lista.
MATCH (u:Usuario)-[:POSEE_RUTINA]->(r:Rutina)-[:CONTIENE_SESION]->(s:Sesion)
WHERE s.id_sesion IN ['S002','S003']
MATCH (s)-[:PROGRAMA]->(ep:EjercicioProgramado)-[:REFERENCIA]->(e:Ejercicio)
OPTIONAL MATCH (s)-[:SE_REALIZA_EN]->(t:EntornoEntrenamiento)
OPTIONAL MATCH (e)-[:REQUIERE]->(q:Equipamiento)
WITH u, s, ep, e, t, collect(DISTINCT q) AS requeridos
WITH s, ep, e, t, u,
     [q IN requeridos WHERE q IS NOT NULL AND NOT EXISTS {
       MATCH (t)-[:DISPONE_DE]->(q)
     } | q.nombre] AS faltantes
RETURN s.id_sesion AS sesion,ep.id_programacion AS programacion,e.nombre AS ejercicio,
       CASE
         WHEN t IS NULL THEN 'NO_EVALUABLE'
         WHEN t.activo <> true THEN 'ENTORNO_INVALIDO'
         WHEN NOT EXISTS { MATCH (u)-[:TIENE_ENTORNO]->(t) } THEN 'ENTORNO_AJENO'
         WHEN size(faltantes) > 0 THEN 'INCOMPATIBLE'
         ELSE 'COMPATIBLE'
       END AS resultado,
       CASE WHEN t IS NULL THEN [] ELSE faltantes END AS equipos_faltantes
ORDER BY sesion,programacion;
