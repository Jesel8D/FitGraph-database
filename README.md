# FitGraph database

## FitGraph 3.0 — etapa 2A, 18/11/2026

Etapa 2A.5 reanudada: los tres motores se ejecutaron y probaron individualmente en `fitgraph3-local`. Véase [resultados reales](../FitGraph-context/docs/13_RESULTADOS_PERSISTENCIA_2A5.md). Esta instalación ya contiene datos ficticios: no repetir la creación de esquema ni la carga del grafo sobre ella sin inspección. El backend y la coordinación se implementaron después en 2B y se verificaron localmente.

**Conservación de datos:** `mongodb/004_pruebas.js` fue corregido para conservar los documentos ficticios que crea. Hay dos documentos de prueba sin sesión SQL; están identificados y no deben confundirse con datos reales. El borrado físico Mongo no se probó.

Se añadieron archivos de persistencia y configuración aislada, y se probaron en motores reales. Las pruebas cubren los casos detallados en el informe, no toda la integración. No ejecutar inicializaciones contra bases existentes.

| Ruta | Contenido |
|---|---|
| `postgres/001_schema.sql` | Usuarios, sesiones realizadas, operaciones durables, restricciones e índices. Ejecutar una sola vez en base nueva. |
| `postgres/002_semilla.sql` | Usuario y sesión ficticios; su estado permanece pendiente. No confirma la bitácora ni el grafo. |
| `postgres/003_crud.sql` | Consultas parametrizadas `PREPARE`: altas, consultas, actualización, desactivación/anulación lógica. Cargar en cada sesión psql que las utilice. |
| `postgres/004_pruebas.sql` | Pruebas SQL con `ROLLBACK`; detener ante cualquier error. |
| `postgres/005_pruebas_crud.sql` | Ejecuta los ocho `PREPARE` en una transacción y comprueba rollback. |
| `mongodb/001_crear_coleccion.js` | Validador estricto y único índice por sesión; aborta si la colección existe. |
| `mongodb/002_semilla.js` | Una bitácora ficticia con el mismo UUID de sesión, sin sobrescribir. |
| `mongodb/003_crud.js` | Funciones de creación, consulta, edición con versión y eliminación para mantenimiento controlado. |
| `mongodb/004_pruebas.js` | Prueba de lectura, validación, unicidad y versión; conserva el documento ficticio que creó. |
| `neo4j/03_auditoria_ri04_corregida.cypher` | Copia de auditoría histórica que corrige falsos positivos RI-04, original conservado en fuentes locales. |
| `neo4j/modelo-2.2/` | Copias Cypher verificadas contra el manifiesto histórico y [precauciones](neo4j/modelo-2.2/README.md); la carga solo procede sobre una instancia nueva comprobada vacía. |
| `tests/contratos_estaticos.cjs` | Comprueba sin motores configuración JS declarada y coherencia básica de semilla con `node tests/contratos_estaticos.cjs`. No prueba el motor MongoDB. |
| `compose.integrado.yaml` | Tres motores aislados en proyecto `fitgraph3-local`, puertos 55432, 57017, 57474 y 57687 en loopback, volúmenes propios. Neo4j arranca vacío, sin semilla. |

Identidad: `usuarios.id` y `sesiones_realizadas.id` son UUID; `usuarios.id_usuario_grafo` es mapeo opcional único, y `id_sesion_planificada_grafo` conserva el ID original de la sesión planificada. Mongo guarda UUID como cadena minúscula `sesion_id`; no existe FK entre motores. La API valida existencia de ejercicios y pertenencia de la planificación al usuario mapeado. El mapeo ficticio U001/S001/EX-01 se verificó en el grafo aislado; no demuestra identidad de usuarios reales.

La política ordinaria propuesta es baja lógica en SQL (usuario `activo=false`; sesión `anulada`) y conservación de bitácora; la API no expone esas bajas. La función de borrado físico Mongo es solo mantenimiento posterior a coordinación explícita. Las primitivas SQL por sí solas no aseguran transiciones o autorización. El backend coordina hash, transiciones y reintentos; faltan retención, purga, cifrado y control de acceso para el payload antes de cualquier uso real. Véase [consistencia](../FitGraph-context/docs/04_PROPIEDAD_Y_CONSISTENCIA.md).

### Ejecución local futura (PowerShell o Git Bash)

Antes de iniciar, comprobar Docker activo con `docker info`, disponibilidad de puertos y que el proyecto/volúmenes `fitgraph3-local` no correspondan a otro trabajo. Revisar el Compose; no reutiliza el Compose ni los volúmenes históricos. Copiar `.env.example` a `.env` **solo si no existe**, y editar credenciales de demostración. `.env` está excluido de Git. Los valores iniciales de contenedores no cambian credenciales de volúmenes ya inicializados; no modificar contraseñas de la instalación anterior. En Git Bash: `cp -n .env.example .env`; en PowerShell: `if (!(Test-Path .env)) { Copy-Item .env.example .env }`.

Desde `FitGraph-database`, después de revisar la configuración:

```sh
docker compose --env-file .env -f compose.integrado.yaml config --quiet
docker compose --env-file .env -f compose.integrado.yaml up -d
docker compose --env-file .env -f compose.integrado.yaml ps
```

Esperar disponibilidad de motores. En una base **nueva y aislada**, ejecutar en orden (los comandos usan las variables del contenedor, sin imprimir contraseñas):

```sh
docker compose --env-file .env -f compose.integrado.yaml exec -T postgres sh -c 'exec psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1 -f /work/postgres/001_schema.sql'
docker compose --env-file .env -f compose.integrado.yaml exec -T postgres sh -c 'exec psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1 -f /work/postgres/002_semilla.sql'
docker compose --env-file .env -f compose.integrado.yaml exec -T postgres sh -c 'exec psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1 -f /work/postgres/004_pruebas.sql'
docker compose --env-file .env -f compose.integrado.yaml exec -T mongodb sh -c 'exec mongosh --quiet --username "$MONGO_INITDB_ROOT_USERNAME" --password "$MONGO_INITDB_ROOT_PASSWORD" --authenticationDatabase admin --file /work/mongodb/001_crear_coleccion.js'
docker compose --env-file .env -f compose.integrado.yaml exec -T mongodb sh -c 'exec mongosh --quiet --username "$MONGO_INITDB_ROOT_USERNAME" --password "$MONGO_INITDB_ROOT_PASSWORD" --authenticationDatabase admin --file /work/mongodb/002_semilla.js'
docker compose --env-file .env -f compose.integrado.yaml exec -T mongodb sh -c 'exec mongosh --quiet --username "$MONGO_INITDB_ROOT_USERNAME" --password "$MONGO_INITDB_ROOT_PASSWORD" --authenticationDatabase admin --file /work/mongodb/004_pruebas.js'
```

Los archivos SQL/Mongo se ejecutaron en Windows vía `docker exec` con un proceso que conserva argumentos; el bloque de comandos con `sh -c` no se validó por separado en PowerShell o Kubuntu. El esquema SQL falla deliberadamente si ya existen tablas; el instalador Mongo falla si existe la colección. No son migraciones para una base con datos; no usar `down -v` ni borrar volúmenes. El grafo aislado ya está cargado. El [procedimiento de carga](../FitGraph-context/docs/12_VALIDACION_PERSISTENCIA_2A5.md) aplica solo a un destino nuevo que se haya comprobado vacío: no repetir sobre el grafo actual.

## Antecedente de la primera etapa

Al inicio de la primera etapa, el 18/11/2026, esta carpeta estaba vacía y no tenía repositorio Git; el inventario siguiente describe ese momento. La sección superior refleja los archivos añadidos en la etapa 2A. Las responsabilidades actuales están en [contexto](../FitGraph-context/docs/04_PROPIEDAD_Y_CONSISTENCIA.md).

| Motor | Inventario local y siguiente paso |
|---|---|
| PostgreSQL | Sin esquema, semilla ni pruebas aquí. Diseñar usuarios, sesiones realizadas y coordinación tras validar decisiones. |
| MongoDB | Sin colecciones, validadores ni índices aquí. Diseñar bitácora anidada y referencia única a sesión SQL. |
| Neo4j | El JSON histórico incluye 18 archivos del paquete, recuperados con SHA-256 coincidente en `../FitGraph-context/fuentes-locales/neo4j-2.2-extraido-json/`; incluye `compose.yaml`, `cypher/`, `scripts/`, README e integridad. Están en fuentes locales ignoradas y no ejecutados aquí. El ZIP original no se encontró en las ubicaciones revisadas. |

La instalación histórica reportada estaba en Kubuntu, bajo el directorio de proyectos del usuario, con Docker Compose y Neo4j Community; ubicación, servicio y datos actuales no verificados. Consultar el README recuperado para entender su instalación, revisar comandos y aislar entorno antes de ejecutarlos. No resembrar, borrar nodos ni destruir volúmenes de una instancia existente.
