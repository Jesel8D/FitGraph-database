// C-01: ejercicios activos que trabajan Pectoral mediante Empuje horizontal
MATCH (e:Ejercicio)-[t:TRABAJA]->(m:GrupoMuscular {id_grupo:'GM-PEC'})
MATCH (e)-[:SIGUE_PATRON]->(p:PatronMovimiento {id_patron:'PM-EMP'})
WHERE e.estado = 'activo'
RETURN e.id_ejercicio AS id, e.nombre AS ejercicio, m.nombre AS musculo,
       t.participacion AS participacion, p.nombre AS patron
ORDER BY ejercicio;
