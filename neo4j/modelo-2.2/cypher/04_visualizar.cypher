// Pegar esta consulta en Neo4j Browser: ofrece un recorrido visual de la rutina R001.
MATCH p=(r:Rutina {id_rutina:'R001'})-[:CONTIENE_SESION]->(:Sesion)
  -[:PROGRAMA]->(:EjercicioProgramado)-[:REFERENCIA]->(:Ejercicio)
  -[:TRABAJA]->(:GrupoMuscular)
RETURN p LIMIT 30;
