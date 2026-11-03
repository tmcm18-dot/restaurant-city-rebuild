# Etapa 5.5 — hito de staging histórico y procedencia

**Fecha:** 2026-11-03  
**Estado:** hito de ingestión validado; catálogo canónico integral todavía PARCIAL.  
**Commit del dataset corregido:** `f73af2f999d79c0ce5d144f5e78d9882a0da13d7`

## Resultado verificable

La pipeline de staging existente de Etapa 3 se reutilizó para incorporar el inventario histórico ampliado. La ejecución limpia de PostgreSQL aplicó el esquema rc2 completo, creó tablas de staging aisladas, procesó los CSV y promovió los registros de evidencia y los seeds canónicos de recetas.

- 29 archivos CSV registrados con SHA-256, tamaño, encabezados y conteo de filas.
- 1.658 filas conservadas como JSONB en staging.
- 1.658 registros de evidencia en `rc2.evidence_records`.
- El promotor de evidencia registró 1.298 filas y omitió 360 filas seed para evitar duplicar la evidencia asociada a los seeds canónicos.
- Promoción canónica validada: 77 recetas, 61 ingredientes y 222 relaciones receta-ingrediente en `unknown-historical-build`.
- El workflow comprobó estado `validated`, 29 fuentes, 29 archivos, igualdad de conteos de filas y totales canónicos.

## Validación

[Workflow Phase 3 CSV staging validation — run 41725867184](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41725867184): **success**.

La validación final informó:

`PHASE3_STAGING_DB_PASS files 29, rows 1658; evidence=1658; canonical recipes=77 ingredients=61 relations=222`

Durante la ejecución se detectó una fila CSV de estaciones con espacio inválido antes de un campo entrecomillado. Se corrigió el archivo `database/stations/special_stations_unlocks_historical.csv` y se volvió a ejecutar el workflow con éxito.

## Qué significa y qué no significa

**Completado:** staging raw reproducible, checksums, trazabilidad por archivo/fila, evidencia con clasificación y promoción canónica de recetas/ingredientes.

**Promoción canónica adicional validada:** el catálogo de objetos se promovió a `rc2.items` y `rc2.item_versions`: 219 objetos, 219 versiones en `unknown-historical-build`, 219 vínculos de evidencia a versiones y una corrida de reconciliación `passed`. Las familias se asignaron con reglas provisionales explícitas; precio, nivel de desbloqueo, footprint y rotación permanecen NULL cuando la fuente no los documenta. Script: `scripts/phase5_promote_item_catalog.py`.

**Todavía pendiente para cerrar 5.5:**
- normalizar y promover catálogos de estaciones, eventos, construcción, expansión, economía, personal, avatar, social, comunicación y audio a sus entidades canónicas;
- reconciliar duplicados y discrepancias entre fuentes/versiones;
- fijar version scopes concretos cuando la fuente permita hacerlo; `unknown-historical-build` es un contenedor explícito, no una versión real identificada;
- cerrar huecos de cobertura histórica, especialmente recursos visuales/binarios no recuperados.

No se declara completo el catálogo histórico ni paridad con una build específica.


La promoción de objetos se validó en el mismo workflow limpio [41727510306](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727510306), con salida `PHASE5_ITEM_CATALOG_PASS items=219 versions=219 evidence_links=219 reconciliation=passed`. El workflow final mantuvo también los conteos previos de 29 archivos/1.658 filas y 77/61/222 recetas/ingredientes/relaciones.
