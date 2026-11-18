// Prueba local sin motores. Evalúa configuración JS y coherencia de la semilla, no reemplaza pruebas de MongoDB.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const root = path.resolve(__dirname, '..');
const read = p => fs.readFileSync(path.join(root, p), 'utf8');
let collectionOptions, indexSpec, indexOptions, seeded;
const collection = {
  createIndex(spec, options) { indexSpec = spec; indexOptions = options; },
  findOne() { return null; },
  insertOne(doc) { seeded = doc; }
};
const database = {
  bitacoras: collection,
  getCollectionNames() { return collectionOptions ? ['bitacoras'] : []; },
  createCollection(name, options) { assert.equal(name, 'bitacoras'); collectionOptions = options; }
};
const globals = {db: {getSiblingDB: name => { assert.equal(name, 'fitgraph'); return database; }}, NumberInt: n => n, print() {}};
vm.runInNewContext(read('mongodb/001_crear_coleccion.js'), {...globals});
assert.equal(collectionOptions.validationLevel, 'strict');
assert.equal(collectionOptions.validationAction, 'error');
assert.equal(indexSpec.sesion_id, 1);
assert.equal(indexOptions.unique, true);
const schema = collectionOptions.validator.$jsonSchema;
assert(schema.required.includes('sesion_id'));
assert(schema.required.includes('ejercicios'));
vm.runInNewContext(read('mongodb/002_semilla.js'), {...globals});
assert(new RegExp(schema.properties.sesion_id.pattern).test(seeded.sesion_id));
assert.equal(seeded.version, 1);
assert(seeded.ejercicios.length > 0 && seeded.ejercicios[0].series.length > 0);
const serie = seeded.ejercicios[0].series[0];
assert(serie.repeticiones > 0 && serie.carga_kg >= 0 && serie.rir >= 0 && serie.rir <= 10);
assert(read('postgres/002_semilla.sql').includes(seeded.sesion_id), 'Las semillas deben compartir el UUID de sesión');
console.log('OK: configuración JS, índice declarado y coherencia básica de semilla; motores no probados');
