// FITGRAPH 2.2 - Datos FICTICIOS reproducibles. MERGE hace idempotente la carga por identificador.
// Paso 1: nodos (10 etiquetas)
UNWIND [
  {id:'U001', alias:'Ana', nivel:'intermedio'},
  {id:'U002', alias:'Luis', nivel:'principiante'}
] AS f
MERGE (n:Usuario {id_usuario:f.id})
SET n.alias=f.alias, n.nivel_experiencia=f.nivel;

UNWIND [
 {id:'OBJ-HIP',nombre:'Hipertrofia',descripcion:'Objetivo de desarrollo muscular'},
 {id:'OBJ-FUE',nombre:'Fuerza',descripcion:'Objetivo de fuerza'},
 {id:'OBJ-RES',nombre:'Resistencia',descripcion:'Objetivo de resistencia muscular'}
] AS f
MERGE (n:Objetivo {id_objetivo:f.id}) SET n.nombre=f.nombre, n.descripcion=f.descripcion;

UNWIND [
 {id:'GM-PEC',nombre:'Pectoral',region:'Torso'},
 {id:'GM-TRI',nombre:'Tríceps',region:'Brazo'},
 {id:'GM-ESP',nombre:'Espalda',region:'Torso'},
 {id:'GM-CUA',nombre:'Cuádriceps',region:'Pierna'}
] AS f
MERGE (n:GrupoMuscular {id_grupo:f.id}) SET n.nombre=f.nombre, n.region=f.region;

UNWIND [
 {id:'PM-EMP',nombre:'Empuje horizontal',descripcion:'Patrón de empuje en plano horizontal'},
 {id:'PM-TIR',nombre:'Tracción horizontal',descripcion:'Patrón de tracción en plano horizontal'},
 {id:'PM-SEN',nombre:'Sentadilla',descripcion:'Patrón dominante de rodilla'}
] AS f
MERGE (n:PatronMovimiento {id_patron:f.id}) SET n.nombre=f.nombre,n.descripcion=f.descripcion;

UNWIND [
 {id:'EQ-MAN',nombre:'Mancuernas',categoria:'Peso libre'},
 {id:'EQ-BAN',nombre:'Banco',categoria:'Soporte'},
 {id:'EQ-BAR',nombre:'Barra',categoria:'Peso libre'},
 {id:'EQ-COL',nombre:'Colchoneta',categoria:'Accesorio'}
] AS f
MERGE (n:Equipamiento {id_equipo:f.id}) SET n.nombre=f.nombre,n.categoria=f.categoria;

UNWIND [
 {id:'ENT-ANA-C',nombre:'Casa de Ana',tipo:'casa',activo:true},
 {id:'ENT-ANA-G',nombre:'Gimnasio de Ana',tipo:'gimnasio',activo:true},
 {id:'ENT-LUIS-C',nombre:'Casa de Luis',tipo:'casa',activo:true}
] AS f
MERGE (n:EntornoEntrenamiento {id_entorno:f.id}) SET n.nombre=f.nombre,n.tipo=f.tipo,n.activo=f.activo;

UNWIND [
 {id:'EX-01',nombre:'Press con mancuernas',nivel:'intermedio',modalidad:'requiere_equipo',estado:'activo'},
 {id:'EX-02',nombre:'Flexiones',nivel:'principiante',modalidad:'sin_equipo',estado:'activo'},
 {id:'EX-03',nombre:'Press con barra',nivel:'intermedio',modalidad:'requiere_equipo',estado:'activo'},
 {id:'EX-04',nombre:'Remo con mancuerna',nivel:'principiante',modalidad:'requiere_equipo',estado:'activo'},
 {id:'EX-05',nombre:'Sentadilla con peso corporal',nivel:'principiante',modalidad:'sin_equipo',estado:'activo'},
 {id:'EX-06',nombre:'Press avanzado con mancuerna',nivel:'avanzado',modalidad:'requiere_equipo',estado:'activo'},
 {id:'EX-07',nombre:'Press guiado inactivo',nivel:'principiante',modalidad:'requiere_equipo',estado:'inactivo'}
] AS f
MERGE (n:Ejercicio {id_ejercicio:f.id})
SET n.nombre=f.nombre,n.nivel_minimo=f.nivel,n.modalidad_equipo=f.modalidad,n.estado=f.estado;

UNWIND [
 {id:'R001',nombre:'Torso en gimnasio',estado:'publicada'},
 {id:'R002',nombre:'Borrador en casa',estado:'borrador'},
 {id:'R003',nombre:'Rutina de Luis',estado:'publicada'}
] AS f
MERGE (n:Rutina {id_rutina:f.id}) SET n.nombre=f.nombre,n.estado=f.estado;

UNWIND [
 {id:'S001',nombre:'Torso A',orden:1},
 {id:'S002',nombre:'Sesión futura',orden:1},
 {id:'S003',nombre:'Sesión con equipo faltante',orden:1}
] AS f
MERGE (n:Sesion {id_sesion:f.id}) SET n.nombre=f.nombre,n.orden=f.orden;

UNWIND [
 {id:'EP-01',orden:1,series:3,reps:10,descanso:90},
 {id:'EP-02',orden:2,series:3,reps:12,descanso:60},
 {id:'EP-03',orden:3,series:3,reps:8,descanso:120},
 {id:'EP-04',orden:1,series:3,reps:8,descanso:90},
 {id:'EP-05',orden:1,series:3,reps:10,descanso:90}
] AS f
MERGE (n:EjercicioProgramado {id_programacion:f.id})
SET n.orden=f.orden,n.series=f.series,n.repeticiones_objetivo=f.reps,n.descanso_segundos=f.descanso;

// Paso 2: relaciones (12 tipos). Unicidad por pareja mediante MERGE al cargar datos.
UNWIND [{u:'U001',o:'OBJ-HIP',p:1},{u:'U001',o:'OBJ-FUE',p:2},{u:'U002',o:'OBJ-HIP',p:1}] AS f
MATCH (u:Usuario {id_usuario:f.u}),(o:Objetivo {id_objetivo:f.o})
MERGE (u)-[r:TIENE_OBJETIVO]->(o) SET r.prioridad=f.p;

UNWIND [{u:'U001',t:'ENT-ANA-C'},{u:'U001',t:'ENT-ANA-G'},{u:'U002',t:'ENT-LUIS-C'}] AS f
MATCH (u:Usuario {id_usuario:f.u}),(t:EntornoEntrenamiento {id_entorno:f.t})
MERGE (u)-[:TIENE_ENTORNO]->(t);

UNWIND [
 {t:'ENT-ANA-C',e:'EQ-MAN'},
 {t:'ENT-ANA-G',e:'EQ-MAN'},
 {t:'ENT-ANA-G',e:'EQ-BAN'},
 {t:'ENT-ANA-G',e:'EQ-BAR'}
] AS f
MATCH (t:EntornoEntrenamiento {id_entorno:f.t}),(e:Equipamiento {id_equipo:f.e})
MERGE (t)-[:DISPONE_DE]->(e);

UNWIND [{u:'U001',r:'R001'},{u:'U001',r:'R002'},{u:'U002',r:'R003'}] AS f
MATCH (u:Usuario {id_usuario:f.u}),(r:Rutina {id_rutina:f.r})
MERGE (u)-[:POSEE_RUTINA]->(r);

UNWIND [{r:'R001',s:'S001'},{r:'R002',s:'S002'},{r:'R003',s:'S003'}] AS f
MATCH (r:Rutina {id_rutina:f.r}),(s:Sesion {id_sesion:f.s})
MERGE (r)-[:CONTIENE_SESION]->(s);

// S002 se queda sin entorno a propósito (solo es válida mientras su rutina sea borrador).
UNWIND [{s:'S001',t:'ENT-ANA-G'},{s:'S003',t:'ENT-LUIS-C'}] AS f
MATCH (s:Sesion {id_sesion:f.s}),(t:EntornoEntrenamiento {id_entorno:f.t})
MERGE (s)-[:SE_REALIZA_EN]->(t);

UNWIND [
 {s:'S001',p:'EP-01'},{s:'S001',p:'EP-02'},{s:'S001',p:'EP-03'},
 {s:'S002',p:'EP-04'},{s:'S003',p:'EP-05'}
] AS f
MATCH (s:Sesion {id_sesion:f.s}),(p:EjercicioProgramado {id_programacion:f.p})
MERGE (s)-[:PROGRAMA]->(p);

UNWIND [
 {p:'EP-01',e:'EX-01'}, {p:'EP-02',e:'EX-02'}, {p:'EP-03',e:'EX-04'},
 {p:'EP-04',e:'EX-03'}, {p:'EP-05',e:'EX-03'}
] AS f
MATCH (p:EjercicioProgramado {id_programacion:f.p}),(e:Ejercicio {id_ejercicio:f.e})
MERGE (p)-[:REFERENCIA]->(e);

UNWIND [
 {e:'EX-01',g:'GM-PEC',rol:'principal'},{e:'EX-01',g:'GM-TRI',rol:'secundaria'},
 {e:'EX-02',g:'GM-PEC',rol:'principal'},{e:'EX-02',g:'GM-TRI',rol:'secundaria'},
 {e:'EX-03',g:'GM-PEC',rol:'principal'},{e:'EX-03',g:'GM-TRI',rol:'secundaria'},
 {e:'EX-04',g:'GM-ESP',rol:'principal'},
 {e:'EX-05',g:'GM-CUA',rol:'principal'},
 {e:'EX-06',g:'GM-PEC',rol:'principal'},
 {e:'EX-07',g:'GM-PEC',rol:'principal'}
] AS f
MATCH (e:Ejercicio {id_ejercicio:f.e}),(g:GrupoMuscular {id_grupo:f.g})
MERGE (e)-[r:TRABAJA]->(g) SET r.participacion=f.rol;

UNWIND [
 {e:'EX-01',p:'PM-EMP'},{e:'EX-02',p:'PM-EMP'},{e:'EX-03',p:'PM-EMP'},
 {e:'EX-04',p:'PM-TIR'},{e:'EX-05',p:'PM-SEN'},
 {e:'EX-06',p:'PM-EMP'},{e:'EX-07',p:'PM-EMP'}
] AS f
MATCH (e:Ejercicio {id_ejercicio:f.e}),(p:PatronMovimiento {id_patron:f.p})
MERGE (e)-[:SIGUE_PATRON]->(p);

UNWIND [
 {e:'EX-01',q:'EQ-MAN'},{e:'EX-01',q:'EQ-BAN'},
 {e:'EX-03',q:'EQ-BAR'},{e:'EX-03',q:'EQ-BAN'},
 {e:'EX-04',q:'EQ-MAN'}, {e:'EX-06',q:'EQ-MAN'},
 {e:'EX-07',q:'EQ-MAN'}
] AS f
MATCH (e:Ejercicio {id_ejercicio:f.e}),(q:Equipamiento {id_equipo:f.q})
MERGE (e)-[:REQUIERE]->(q);

UNWIND [
 {e:'EX-01',o:'OBJ-HIP'},{e:'EX-02',o:'OBJ-HIP'},
 {e:'EX-03',o:'OBJ-HIP'},{e:'EX-03',o:'OBJ-FUE'},
 {e:'EX-04',o:'OBJ-HIP'},{e:'EX-05',o:'OBJ-RES'},
 {e:'EX-06',o:'OBJ-HIP'},{e:'EX-07',o:'OBJ-HIP'}
] AS f
MATCH (e:Ejercicio {id_ejercicio:f.e}),(o:Objetivo {id_objetivo:f.o})
MERGE (e)-[:CONTRIBUYE_A]->(o);

MATCH (n) RETURN count(n) AS total_nodos;
MATCH ()-[r]->() RETURN count(r) AS total_relaciones;
