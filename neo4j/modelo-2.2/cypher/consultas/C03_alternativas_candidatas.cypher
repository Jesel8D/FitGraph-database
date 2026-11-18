// C-03: candidatos para sustituir EX-01 en Casa de Ana por patrón y músculo principal.
// NO valida experiencia personal ni seguridad clínica; solo candidatos de catálogo.
MATCH (base:Ejercicio {id_ejercicio:'EX-01'})-[:SIGUE_PATRON]->(p:PatronMovimiento)
MATCH (base)-[:TRABAJA {participacion:'principal'}]->(m:GrupoMuscular)
MATCH (candidato:Ejercicio)-[:SIGUE_PATRON]->(p)
MATCH (candidato)-[:TRABAJA {participacion:'principal'}]->(m)
MATCH (t:EntornoEntrenamiento {id_entorno:'ENT-ANA-C'})
WHERE candidato <> base AND candidato.estado = 'activo' AND t.activo = true
  AND NOT EXISTS {
     MATCH (candidato)-[:REQUIERE]->(q:Equipamiento)
     WHERE NOT EXISTS { MATCH (t)-[:DISPONE_DE]->(q) }
  }
RETURN DISTINCT candidato.id_ejercicio AS id, candidato.nombre AS candidato,
       candidato.nivel_minimo AS dificultad, p.nombre AS patron, m.nombre AS musculo_compartido
ORDER BY candidato;
