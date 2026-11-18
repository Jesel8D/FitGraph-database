// Ejecutar solo en la base nueva fitgraph del entorno aislado; no modifica colecciones existentes.
const fitgraph = db.getSiblingDB('fitgraph');
if (fitgraph.getCollectionNames().includes('bitacoras')) {
  throw new Error('bitacoras ya existe: revisar esquema y datos; no se modifica automáticamente');
}
const uuidPattern = '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$';
const schema = {
  bsonType: 'object', additionalProperties: false,
  required: ['sesion_id', 'version', 'ejercicios'],
  properties: {
    _id: { bsonType: 'objectId' },
    sesion_id: { bsonType: 'string', pattern: uuidPattern },
    version: { bsonType: 'int', minimum: 1 },
    observaciones: { bsonType: 'string', maxLength: 2000 },
    ejercicios: {
      bsonType: 'array', minItems: 1, items: {
        bsonType: 'object', additionalProperties: false,
        required: ['id_ejercicio_grafo', 'series'],
        properties: {
          id_ejercicio_grafo: { bsonType: 'string', minLength: 1, maxLength: 100 },
          series: { bsonType: 'array', minItems: 1, items: {
            bsonType: 'object', additionalProperties: false,
            required: ['numero', 'repeticiones', 'carga_kg', 'rir'],
            properties: {
              numero: { bsonType: 'int', minimum: 1 },
              repeticiones: { bsonType: 'int', minimum: 1 },
              carga_kg: { bsonType: ['int', 'long', 'double', 'decimal'], minimum: 0 },
              rir: { bsonType: ['int', 'long', 'double', 'decimal'], minimum: 0, maximum: 10 }
            }
          } }
        }
      }
    }
  }
};
fitgraph.createCollection('bitacoras', {validator: {$jsonSchema: schema}, validationLevel: 'strict', validationAction: 'error'});
fitgraph.bitacoras.createIndex({sesion_id: 1}, {unique: true, name: 'uq_bitacoras_sesion_id'});
print('Colección y índice creados');
