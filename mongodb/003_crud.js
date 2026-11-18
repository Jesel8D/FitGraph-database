// Cargar con load('/work/mongodb/003_crud.js') desde mongosh.
// Primitivas de persistencia: la API futura debe coordinar y autorizar cada operación.
const bitacoras = db.getSiblingDB('fitgraph').bitacoras;
function crearBitacora(doc) { return bitacoras.insertOne(doc); }
function consultarBitacora(sesionId) { return bitacoras.findOne({sesion_id: sesionId}); }
function actualizarBitacora(sesionId, version, ejercicios, observaciones) {
  return bitacoras.updateOne({sesion_id: sesionId, version: NumberInt(version)},
    {$set: {ejercicios, observaciones}, $inc: {version: NumberInt(1)}});
}
// Solo mantenimiento tras coordinación y autorización explícita; borrado lógico normal en SQL.
function eliminarBitacoraMantenimiento(sesionId, version) {
  return bitacoras.deleteOne({sesion_id: sesionId, version: NumberInt(version)});
}
