# Modelo Neo4j 2.2 recuperado

Copias seleccionadas de los diez scripts Cypher recuperados del JSON histórico de FitGraph. Se conservaron sus bytes originales: sus SHA-256 coinciden con el manifiesto del JSON y con `SHA256SUMS.txt`; los originales siguen en la carpeta privada `FitGraph-context/fuentes-locales/`. Esto verifica correspondencia con el JSON, no con el ZIP original, que no está disponible. No se copiaron el Compose histórico, las credenciales, las fuentes privadas ni las capturas.

| Archivo | Uso y precaución |
|---|---|
| `cypher/01_schema.cypher` | 14 restricciones de unicidad para Neo4j Community. |
| `cypher/02_datos_demo.cypher` | Semilla ficticia; usa `MERGE` y `SET`, por lo que **puede modificar datos existentes**. Solo ejecutar en una base aislada verificada vacía. |
| `cypher/03_auditoria.cypher` | Original histórico conservado para trazabilidad. **RI-04 produce falsos positivos**; utilizar la [copia corregida](../03_auditoria_ri04_corregida.cypher). |
| `cypher/04_visualizar.cypher` | Consulta para inspección del grafo. |
| `cypher/05_prueba_unicidad_espera_error.cypher` | Prueba negativa histórica con `CREATE`: ejecutar solo si la restricción ya existe y en instancia aislada desechable; sin ella puede insertar un nodo. No ejecutada en G1. |
| `cypher/consultas/C01_*.cypher`–`C05_*.cypher` | Consultas históricas con valores ficticios fijos; C-03 no supone validación clínica. |

La ejecución original de estas fuentes en un entorno aislado se describe en [resultados 2A.5](../../../FitGraph-context/docs/13_RESULTADOS_PERSISTENCIA_2A5.md). Copiar los archivos y verificar sus hashes en G1 **no constituye una nueva carga ni una instalación limpia comprobada**.

## Preparación de una instalación nueva

1. Usar exclusivamente un proyecto y volumen Neo4j nuevos y aislados, con credenciales de demostración privadas y sin tocar la instancia histórica. El Compose integrado de este repositorio no monta estos scripts ni hace cargas automáticas.
2. Confirmar identidad del contenedor y que la base tiene **cero nodos, cero relaciones y cero restricciones**. Si no está vacía, detenerse; no borrar ni reinicializar datos para cumplir la comprobación.
3. Alimentar `cypher/01_schema.cypher` y después `cypher/02_datos_demo.cypher` al `cypher-shell` autenticado del contenedor aislado. Cotejar después conteos y [consultas](../../../FitGraph-context/docs/18_CATALOGO_OPERACIONES.md). Las credenciales deben permanecer dentro del entorno; no incluirlas en comandos registrados ni archivos versionados.
4. Para ejecución concreta con Docker y lectura desde stdin, adaptar el procedimiento histórico de [validación 2A.5](../../../FitGraph-context/docs/12_VALIDACION_PERSISTENCIA_2A5.md) reemplazando las rutas de entrada por estas copias. Sus ejemplos Git Bash no se han revalidado en una instalación limpia durante G1; no ejecutarlos contra los volúmenes existentes.

En PowerShell, comprobar hashes sin modificar datos:

```powershell
Get-ChildItem -Path .\cypher -Recurse -Filter *.cypher -File | Get-FileHash -Algorithm SHA256
```

Comparar con `SHA256SUMS.txt`. Si existe una discrepancia o la instancia no está vacía, detenerse e investigar. Se requiere ensayo independiente desde un checkout limpio antes de afirmar reproducibilidad completa.
