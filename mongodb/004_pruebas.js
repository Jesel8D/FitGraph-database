// Solo datos ficticios: no se elimina ningún documento, ni siquiera al finalizar o fallar.
const fitgraph = db.getSiblingDB('fitgraph');
const c = fitgraph.bitacoras;
load('/work/mongodb/003_crud.js');
const hex = new ObjectId().toHexString() + new ObjectId().toHexString();
const id = `${hex.slice(0,8)}-${hex.slice(8,12)}-4${hex.slice(13,16)}-8${hex.slice(17,20)}-${hex.slice(20,32)}`;
if (!fitgraph.getCollectionNames().includes('bitacoras')) throw new Error('Colección ausente');
if (c.findOne({sesion_id: id})) throw new Error('ID de prueba ya existe; no se modificará');
const doc = {sesion_id: id, version: NumberInt(1), observaciones: 'PRUEBA FICTICIA, sin sesión SQL', ejercicios: [{id_ejercicio_grafo: 'TEST', series: [
  {numero: NumberInt(1), repeticiones: NumberInt(8), carga_kg: 12.5, rir: NumberInt(2)}
]}]};
  const insertedId = crearBitacora(doc).insertedId;
  print(`Documento ficticio conservado: sesion_id=${id}`);
  const read = consultarBitacora(id);
  if (!read || read.ejercicios[0].series[0].repeticiones !== 8) throw new Error('Lectura anidada fallida');
  let duplicateRejected = false;
  try { c.insertOne({...doc, _id: new ObjectId()}); } catch (e) { if (e.code !== 11000) throw e; duplicateRejected = true; }
  if (!duplicateRejected) throw new Error('Índice único no rechazó duplicado');
  const invalidId = id.slice(0, -1) + (id.endsWith('0') ? '1' : '0');
  if (c.findOne({sesion_id: invalidId})) throw new Error('ID de prueba inválida ya existe; no se modifica');
  let invalidInsertRejected = false;
  try { crearBitacora({sesion_id: invalidId, version: NumberInt(1), ejercicios: [{id_ejercicio_grafo: 'TEST', series: [{numero: NumberInt(1), repeticiones: NumberInt(-1), carga_kg: 0, rir: NumberInt(0)}]}]}); }
  catch (e) { if (e.code !== 121) throw e; invalidInsertRejected = true; }
  if (!invalidInsertRejected) throw new Error('Validador no rechazó inserción inválida; documento conservado');
  let invalidRejected = false;
  try { c.updateOne({_id: insertedId}, {$set: {'ejercicios.0.series.0.rir': NumberInt(-1)}}); }
  catch (e) { if (e.code !== 121) throw e; invalidRejected = true; }
  if (!invalidRejected) throw new Error('Validador no rechazó RIR inválido');
  const updated = actualizarBitacora(id, 1, doc.ejercicios, 'PRUEBA FICTICIA editada, sin sesión SQL');
  if (updated.modifiedCount !== 1) throw new Error('Actualización fallida');
  if (actualizarBitacora(id, 1, doc.ejercicios, 'obsoleta').matchedCount !== 0) throw new Error('Versión obsoleta aceptada');
  print('Pruebas MongoDB OK; documento ficticio conservado y no vinculado a SQL');
