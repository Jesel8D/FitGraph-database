// FITGRAPH 2.2 - 10 tipos de nodos. Restricciones de unicidad compatibles con Community.
// IMPORTANTE: la unicidad NO obliga a que exista el valor. Otras RI se auditan aparte.
CREATE CONSTRAINT uq_usuario_id IF NOT EXISTS FOR (n:Usuario) REQUIRE n.id_usuario IS UNIQUE;
CREATE CONSTRAINT uq_objetivo_id IF NOT EXISTS FOR (n:Objetivo) REQUIRE n.id_objetivo IS UNIQUE;
CREATE CONSTRAINT uq_ejercicio_id IF NOT EXISTS FOR (n:Ejercicio) REQUIRE n.id_ejercicio IS UNIQUE;
CREATE CONSTRAINT uq_grupo_id IF NOT EXISTS FOR (n:GrupoMuscular) REQUIRE n.id_grupo IS UNIQUE;
CREATE CONSTRAINT uq_patron_id IF NOT EXISTS FOR (n:PatronMovimiento) REQUIRE n.id_patron IS UNIQUE;
CREATE CONSTRAINT uq_equipo_id IF NOT EXISTS FOR (n:Equipamiento) REQUIRE n.id_equipo IS UNIQUE;
CREATE CONSTRAINT uq_entorno_id IF NOT EXISTS FOR (n:EntornoEntrenamiento) REQUIRE n.id_entorno IS UNIQUE;
CREATE CONSTRAINT uq_rutina_id IF NOT EXISTS FOR (n:Rutina) REQUIRE n.id_rutina IS UNIQUE;
CREATE CONSTRAINT uq_sesion_id IF NOT EXISTS FOR (n:Sesion) REQUIRE n.id_sesion IS UNIQUE;
CREATE CONSTRAINT uq_programado_id IF NOT EXISTS FOR (n:EjercicioProgramado) REQUIRE n.id_programacion IS UNIQUE;

CREATE CONSTRAINT uq_objetivo_nombre IF NOT EXISTS FOR (n:Objetivo) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT uq_grupo_nombre IF NOT EXISTS FOR (n:GrupoMuscular) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT uq_patron_nombre IF NOT EXISTS FOR (n:PatronMovimiento) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT uq_equipo_nombre IF NOT EXISTS FOR (n:Equipamiento) REQUIRE n.nombre IS UNIQUE;

SHOW CONSTRAINTS YIELD name, type RETURN name, type ORDER BY name;
