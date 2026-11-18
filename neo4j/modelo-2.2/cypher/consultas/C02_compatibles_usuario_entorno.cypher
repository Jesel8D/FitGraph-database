// C-02: ejercicios para Ana en CASA; todos los equipos requeridos deben estar presentes.
// Nivel ordinal 1-3; ejercicios sin equipos superan el filtro vacio.
MATCH (u:Usuario {id_usuario:'U001'})-[:TIENE_ENTORNO]->(t:EntornoEntrenamiento {id_entorno:'ENT-ANA-C'})
MATCH (u)-[:TIENE_OBJETIVO]->(o:Objetivo)<-[:CONTRIBUYE_A]-(e:Ejercicio)
WHERE t.activo = true AND e.estado = 'activo'
  AND CASE u.nivel_experiencia WHEN 'principiante' THEN 1 WHEN 'intermedio' THEN 2 WHEN 'avanzado' THEN 3 ELSE 0 END
      >= CASE e.nivel_minimo WHEN 'principiante' THEN 1 WHEN 'intermedio' THEN 2 WHEN 'avanzado' THEN 3 ELSE 99 END
  AND NOT EXISTS {
    MATCH (e)-[:REQUIERE]->(q:Equipamiento)
    WHERE NOT EXISTS { MATCH (t)-[:DISPONE_DE]->(q) }
  }
RETURN DISTINCT e.id_ejercicio AS id, e.nombre AS ejercicio, e.nivel_minimo AS nivel_minimo,
       collect(DISTINCT o.nombre) AS objetivos_coincidentes
ORDER BY ejercicio;
