// Datos ficticios; insertOne solo si no existe el ID. Nunca sobrescribe un documento.
const fitgraph = db.getSiblingDB('fitgraph');
const id = '22222222-2222-4222-8222-222222222222';
if (!fitgraph.getCollectionNames().includes('bitacoras')) throw new Error('Crear y revisar colección primero');
if (!fitgraph.bitacoras.findOne({sesion_id: id})) {
  fitgraph.bitacoras.insertOne({
    sesion_id: id, version: NumberInt(1), observaciones: 'Entrenamiento ficticio de demostración',
    ejercicios: [{id_ejercicio_grafo: 'EX-01', series: [
      {numero: NumberInt(1), repeticiones: NumberInt(10), carga_kg: 20.5, rir: NumberInt(2)},
      {numero: NumberInt(2), repeticiones: NumberInt(8), carga_kg: 20.5, rir: NumberInt(1)}
    ]}]
  });
  print('Bitácora ficticia insertada; no confirma coordinación con SQL o Neo4j');
} else print('Documento ya existe: no se modifica');
