// PRUEBA NEGATIVA deliberada: esta sentencia debe FALLAR por el índice de unicidad.
// No la incluyas en la carga inicial. No modifica el grafo si se rechaza.
CREATE (:Usuario {id_usuario:'U001',alias:'Usuario duplicado',nivel_experiencia:'principiante'});
