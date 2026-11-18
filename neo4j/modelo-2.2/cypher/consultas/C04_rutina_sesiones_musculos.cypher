// C-04: detalle de la rutina R001 ordenado por sesión y ejercicio programado
MATCH (r:Rutina {id_rutina:'R001'})-[:CONTIENE_SESION]->(s:Sesion)
MATCH (s)-[:PROGRAMA]->(ep:EjercicioProgramado)-[:REFERENCIA]->(e:Ejercicio)
MATCH (e)-[t:TRABAJA]->(m:GrupoMuscular)
RETURN r.nombre AS rutina,s.orden AS sesion_orden,s.nombre AS sesion,
       ep.orden AS ejercicio_orden,e.nombre AS ejercicio,
       ep.series AS series,ep.repeticiones_objetivo AS repeticiones,
       m.nombre AS musculo,t.participacion AS rol
ORDER BY sesion_orden,ejercicio_orden,rol,musculo;
