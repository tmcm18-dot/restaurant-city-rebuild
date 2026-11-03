# Etapa 5.5 — cierre de importación y promoción histórica

**Fecha:** 2026-11-03  
**Estado:** <badge color="success">CERRADO EN ALCANCE DE INGESTIÓN, TRAZABILIDAD Y PROMOCIÓN DE CATÁLOGOS</badge>  
**Workflow de validación:** [Phase 3 CSV staging validation — run 41732540447](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41732540447)  
**Commit validado:** `439cd7afbf7346b61b035e4e1624f21a33be3b34`

## Resultado reproducible

La validación parte de PostgreSQL 16 limpio, aplica el esquema rc2 y las extensiones de Etapa 5, importa los archivos CSV, registra evidencia, promueve catálogos y ejecuta aserciones finales.

- **38 archivos CSV** procesados.
- **1.867 filas** almacenadas en staging.
- **1.867 registros de evidencia** disponibles después de combinar las 1.507 filas registradas por el promotor de evidencia con las 360 filas seed cuya evidencia se crea durante la promoción canónica de recetas.
- La promoción de recetas mantiene 77 recetas, 61 ingredientes y 222 relaciones receta-ingrediente.
- Objetos: 219 objetos, 219 versiones y 219 vínculos de evidencia.
- Eventos: 141 eventos, 141 versiones y 141 vínculos de evidencia.
- Progresión: 33 logros, 12 misiones, 12 objetivos y 57 vínculos de evidencia.
- Parámetros de personal/energía: 34 definiciones, 34 valores y 68 vínculos.
- Avatar/personalización: 22 definiciones, 22 valores y 44 vínculos.
- Social, comunicación, audio, mantenimiento y captura fotográfica: 27, 23, 21, 15 y 14 definiciones respectivamente; cada fila conserva dos vínculos de evidencia.
- Economía y servicio al cliente: 52 y 30 definiciones/valores respectivamente; reconciliación aprobada.
- Construcción/colocación, dimensiones interiores, expansión exterior, jardín/ingredientes, Food Quiz/Gourmet King, desbloqueos de estaciones, características de estaciones, efectos funcionales de objetos y dominio de recetas: 29, 26, 14, 41, 20, 9, 18, 42 y 27 definiciones/valores respectivamente; reconciliación aprobada en cada catálogo.

## Validación

El workflow [41732540447](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41732540447) terminó con **conclusion=success**. Pasaron la importación, el registro de evidencia, todas las promociones y las aserciones finales.

Durante la validación se corrigieron dos defectos de la pipeline:
1. El total de evidencia no contemplaba que la promoción canónica de recetas registra las 360 filas seed que el promotor general omite para evitar duplicados.
2. Tres CSV (estaciones funcionales, efectos de objetos y dominio de recetas) no estaban incluidos en el manifiesto de staging. Se incorporaron junto con sus promotores y el total pasó de 35/1.780 a 38/1.867.

## Qué queda garantizado

- Los archivos de fuente, hashes, filas raw, registros de evidencia, valores de catálogo y vínculos de procedencia se validan en una base limpia.
- Los catálogos descriptivos que se promueven a `config_namespaces` quedan en namespaces `read_only`, conjuntos `frozen` y versiones `draft`; no se publican como balance activo ni como feature flags.
- Las fuentes contradictorias mantienen su estado de evidencia y no se resuelven mediante promedios o inferencias.
- Los registros sin versión/build verificable permanecen asociados a `unknown-historical-build` o conservan su scope textual. Esto no identifica una build histórica concreta.

## Límites que no se consideran bloqueantes para este alcance

- No se recuperó el conjunto completo de binarios originales, assets visuales/audio ni XML/BIN históricos.
- El staging no demuestra exhaustividad del universo de datos del juego; demuestra cobertura de los 38 CSV incluidos en el manifiesto.
- La promoción de metadatos JSON a configuración histórica no convierte automáticamente cada fila en una mecánica implementada en runtime.
- Persisten discrepancias comunitarias y campos desconocidos. Los valores no documentados no se inventan.
- No se afirma paridad histórica con una versión concreta de Restaurant City.

## Conclusión

**5.5 queda cerrado en el alcance de ingestión reproducible, trazabilidad, registro de evidencia y promoción de los catálogos históricos inventariados en los 38 CSV.** La implementación de esos sistemas en runtime y la validación de balance pertenecen a otros bloques de Etapa 5 y no quedan implícitamente aprobadas por esta importación.
