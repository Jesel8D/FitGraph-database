// Copia de auditor?a hist?rica con agrupaci?n RI-04 corregida; original en fuentes-locales.
// Ejecuta consultas de auditoría. En revisiones de incumplimiento, el resultado correcto es cero filas.
// 1. Inventario de los diez tipos de nodos
MATCH (n) UNWIND labels(n) AS etiqueta RETURN etiqueta, count(*) AS nodos ORDER BY etiqueta;
// 2. Inventario de los doce tipos de relaciones
MATCH ()-[r]->() RETURN type(r) AS relacion, count(*) AS cantidad ORDER BY relacion;
// 3. Unicidad protegida por restricciones (RI-01 y RI-03)
SHOW CONSTRAINTS YIELD name, type RETURN name, type ORDER BY name;
// 4. RI-04: valores de dominio incorrectos
MATCH (n)
WHERE (n:Usuario AND (n.nivel_experiencia IS NULL OR NOT (n.nivel_experiencia IN ['principiante','intermedio','avanzado'])))
   OR (n:Ejercicio AND (n.nivel_minimo IS NULL OR NOT (n.nivel_minimo IN ['principiante','intermedio','avanzado'])
       OR n.estado IS NULL OR NOT (n.estado IN ['borrador','activo','inactivo'])
       OR n.modalidad_equipo IS NULL OR NOT (n.modalidad_equipo IN ['sin_equipo','requiere_equipo'])))
   OR (n:Rutina AND (n.estado IS NULL OR NOT (n.estado IN ['borrador','publicada'])))
RETURN labels(n) AS etiquetas, properties(n) AS datos;
// 5. RI-06: todo entorno debe tener exactamente un usuario
MATCH (t:EntornoEntrenamiento)
WHERE COUNT { MATCH (:Usuario)-[:TIENE_ENTORNO]->(t) } <> 1
RETURN 'RI-06' AS regla,t.id_entorno AS id;
// 6. RI-07: pertenencia de rutinas
MATCH (r:Rutina)
WHERE COUNT { MATCH (:Usuario)-[:POSEE_RUTINA]->(r) } <> 1
RETURN 'RI-07 Rutina' AS regla,r.id_rutina AS id;
// 7. RI-07: pertenencia de sesiones
MATCH (s:Sesion)
WHERE COUNT { MATCH (:Rutina)-[:CONTIENE_SESION]->(s) } <> 1
RETURN 'RI-07 Sesion' AS regla,s.id_sesion AS id;
// 8. RI-07: pertenencia y referencia de ejercicios programados
MATCH (ep:EjercicioProgramado)
WHERE COUNT { MATCH (:Sesion)-[:PROGRAMA]->(ep) } <> 1
   OR COUNT { MATCH (ep)-[:REFERENCIA]->(:Ejercicio) } <> 1
RETURN 'RI-07 EjercicioProgramado' AS regla,ep.id_programacion AS id;
// 9. RI-08: los entornos asignados deben pertenecer al propietario de la rutina
MATCH (u:Usuario)-[:POSEE_RUTINA]->(r:Rutina)-[:CONTIENE_SESION]->(s:Sesion)-[:SE_REALIZA_EN]->(t:EntornoEntrenamiento)
WHERE NOT EXISTS { MATCH (u)-[:TIENE_ENTORNO]->(t) }
RETURN 'RI-08' AS regla,s.id_sesion AS sesion,t.id_entorno AS entorno;
// 10. RI-09: ejercicios activos deben tener músculo principal y exactamente un patrón
MATCH (e:Ejercicio {estado:'activo'})
WHERE NOT EXISTS { MATCH (e)-[:TRABAJA {participacion:'principal'}]->(:GrupoMuscular) }
   OR COUNT { MATCH (e)-[:SIGUE_PATRON]->(:PatronMovimiento) } <> 1
RETURN 'RI-09' AS regla,e.id_ejercicio AS id;
// 11. RI-10: equipo de un ejercicio según modalidad
MATCH (e:Ejercicio)
WHERE (e.modalidad_equipo = 'sin_equipo' AND COUNT { MATCH (e)-[:REQUIERE]->(:Equipamiento) } <> 0)
   OR (e.modalidad_equipo = 'requiere_equipo' AND COUNT { MATCH (e)-[:REQUIERE]->(:Equipamiento) } = 0)
RETURN 'RI-10' AS regla,e.id_ejercicio AS id,e.modalidad_equipo AS modalidad;
// 12. RI-11: números inválidos
MATCH (ep:EjercicioProgramado)
WHERE ep.series IS NULL OR ep.series <= 0 OR ep.orden IS NULL OR ep.orden <= 0
   OR ep.repeticiones_objetivo IS NULL OR ep.repeticiones_objetivo <= 0
   OR ep.descanso_segundos IS NULL OR ep.descanso_segundos < 0
RETURN 'RI-11' AS regla,ep.id_programacion AS id;
// 13. RI-11: orden duplicado dentro de una sesión
MATCH (s:Sesion)-[:PROGRAMA]->(ep:EjercicioProgramado)
WITH s,ep.orden AS orden,count(*) AS repeticiones
WHERE repeticiones > 1
RETURN 'RI-11 OrdenEjercicio' AS regla,s.id_sesion AS sesion,orden,repeticiones;
// 14. RI-11: orden duplicado entre sesiones de una misma rutina
MATCH (r:Rutina)-[:CONTIENE_SESION]->(s:Sesion)
WITH r,s.orden AS orden,count(*) AS repeticiones
WHERE repeticiones > 1
RETURN 'RI-11 OrdenSesion' AS regla,r.id_rutina AS rutina,orden,repeticiones;
// 15. RI-12: rutinas publicadas sin sesiones
MATCH (r:Rutina {estado:'publicada'})
WHERE NOT EXISTS { MATCH (r)-[:CONTIENE_SESION]->(:Sesion) }
RETURN 'RI-12 RutinaVacia' AS regla,r.id_rutina AS rutina;
// 16. RI-12: sesión publicada sin programación o sin entorno único
MATCH (r:Rutina {estado:'publicada'})-[:CONTIENE_SESION]->(s:Sesion)
WHERE NOT EXISTS { MATCH (s)-[:PROGRAMA]->(:EjercicioProgramado) }
   OR COUNT { MATCH (s)-[:SE_REALIZA_EN]->(:EntornoEntrenamiento) } <> 1
RETURN 'RI-12 SesionIncompleta' AS regla,s.id_sesion AS sesion;
// 17. D-04: duplicados de relación entre mismos nodos (sin APOC)
MATCH (a)-[r]->(b)
WITH a,b,type(r) AS tipo,count(r) AS cantidad
WHERE cantidad > 1
RETURN 'Duplicado' AS problema,elementId(a) AS origen,elementId(b) AS destino,tipo,cantidad;
// 18. RI-05: relaciones con extremos de tipo incorrecto
MATCH (a)-[r]->(b)
WHERE NOT (
 (type(r)='TIENE_OBJETIVO' AND a:Usuario AND b:Objetivo) OR
 (type(r)='TIENE_ENTORNO' AND a:Usuario AND b:EntornoEntrenamiento) OR
 (type(r)='DISPONE_DE' AND a:EntornoEntrenamiento AND b:Equipamiento) OR
 (type(r)='POSEE_RUTINA' AND a:Usuario AND b:Rutina) OR
 (type(r)='CONTIENE_SESION' AND a:Rutina AND b:Sesion) OR
 (type(r)='SE_REALIZA_EN' AND a:Sesion AND b:EntornoEntrenamiento) OR
 (type(r)='PROGRAMA' AND a:Sesion AND b:EjercicioProgramado) OR
 (type(r)='REFERENCIA' AND a:EjercicioProgramado AND b:Ejercicio) OR
 (type(r)='TRABAJA' AND a:Ejercicio AND b:GrupoMuscular) OR
 (type(r)='SIGUE_PATRON' AND a:Ejercicio AND b:PatronMovimiento) OR
 (type(r)='REQUIERE' AND a:Ejercicio AND b:Equipamiento) OR
 (type(r)='CONTRIBUYE_A' AND a:Ejercicio AND b:Objetivo))
RETURN 'RI-05' AS regla,type(r) AS tipo,labels(a) AS origen,labels(b) AS destino;
// RI-13/14/15 son reglas de las consultas C02/C03/C05. RI-16 es política de eliminación,
// no una restricción nativa: NO considerarlas cubiertas por auditorías de lectura.
