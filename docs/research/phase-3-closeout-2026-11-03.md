# Cierre de Etapa 3 — importación y normalización de datos históricos

**Fecha:** 2026-11-03  
**Estado:** COMPLETADA — pipeline reproducible, staging íntegro y primera promoción canónica validados  
**Rama:** \`main\`  
**Repositorio:** \`tmcm18-dot/restaurant-city-rebuild\`

## 1. Resultado

La Etapa 3 deja implementado y probado el proceso reproducible para incorporar las fuentes históricas al modelo \`rc2\`, conservando los CSV originales, la fila de origen, el hash, la fuente y el nivel de evidencia.

La ejecución final aprobada se realizó sobre PostgreSQL 16.15 desde una base limpia:

- [GitHub Actions — Phase 3 CSV staging validation: SUCCESS](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41661585525)
- Commit validado: \`e8cd952d333ea4e8f0c7ef6ace50b5324616522a\`
- Workflow: \`.github/workflows/phase-3-staging-validation.yml\`
- Aplicación previa del esquema: 36 archivos SQL, con auditoría y smoke tests de Etapa 2 aprobados.

## 2. Importación ejecutada y verificada

| Resultado | Cantidad | Estado |
|---|---:|---|
| CSV históricos procesados | 29 | PASS |
| Filas históricas leídas y almacenadas en staging | 1.658 | PASS |
| Registros de evidencia creados | 1.658 | PASS |
| Filas de evidencia de fuentes distintas de los tres seeds | 1.298 | PASS |
| Filas de seeds con evidencia específica | 360 | PASS |
| Recetas canónicas promovidas | 77 | PASS |
| Ingredientes canónicos promovidos | 61 | PASS |
| Relaciones receta–ingrediente promovidas | 222 | PASS |

El log de la ejecución final incluye:

- \`PHASE3_STAGING_PASS files=29 rows=1658\`
- \`PHASE3_EVIDENCE_REGISTER_PASS inserted=1298 skipped_seed_rows=360 total_staged_rows=1658\`
- \`PHASE3_CANONICAL_PROMOTION_PASS recipes=77 ingredients=61 recipe_ingredients=222\`
- \`PHASE3_STAGING_DB_PASS files 29, rows 1658; evidence=1658; canonical recipes=77 ingredients=61 relations=222\`

## 3. Componentes incorporados al repositorio

- \`docs/research/phase-3-source-inventory-2026-11-03.md\`: inventario corregido y verificado de 29 CSV.
- \`docs/research/phase-3-field-mapping-2026-11-03.md\`: mapa de campos, transformaciones, destinos y límites por dominio.
- \`database/staging/phase-3-staging.sql\`: tablas de lotes, fuentes y filas crudas, con claves de idempotencia.
- \`scripts/phase3_stage_csv.py\`: parser CSV reproducible, tolerante a BOM y espacios antes de campos entrecomillados, con hashes SHA-256 y validación estructural.
- \`scripts/phase3_promote_staged_evidence.py\`: registro de afirmaciones históricas, fuentes, localizadores y confianza.
- \`scripts/phase3_promote_recipe_seeds.py\`: promoción del catálogo maestro a las tablas canónicas versionadas.
- \`.github/workflows/phase-3-staging-validation.yml\`: ejecución automatizada sobre PostgreSQL 16 limpio y validación de conteos.

## 4. Política de normalización aplicada

1. Los 29 CSV se mantienen como fuentes maestras en GitHub; la importación no los sobrescribe.
2. Cada fila conserva \`source_path\`, número de fila, SHA-256 del archivo y hash de fila, además del contenido JSONB original.
3. Cada fila importada tiene un registro en \`rc2.evidence_records\`, con fuente y localizador.
4. El catálogo Gamezebo se promovió a \`recipes\`, \`recipe_versions\`, \`ingredients\`, \`ingredient_versions\` y \`recipe_ingredients\`.
5. Los 77/61/222 registros conservan estado provisional, ya que son transcripciones de una guía secundaria no identificada por build.
6. La versión técnica \`unknown-historical-build\` es un contenedor explícito para datos cuyo build no está identificado; no representa una versión real conocida del juego.
7. Las diferencias y los datos incompletos de las fuentes comunitarias no se fusionaron silenciosamente. Permanecen en staging y en el registro de evidencia hasta que exista una regla de dominio respaldada.

## 5. Límites explícitos

**La ejecución de CI utiliza una base PostgreSQL temporal que se destruye al terminar el workflow.** Por lo tanto, esta etapa certifica el pipeline, la integridad de la importación y la promoción reproducible; no afirma que los datos ya estén instalados en una instancia PostgreSQL persistente o productiva.

Tampoco se declara que los 1.298 registros de dominios heterogéneos sean entidades canónicas completas. Sus afirmaciones y fuentes quedaron registradas y trazables; la proyección de cada familia a entidades específicas debe respetar el mapa de correspondencias y resolver primero los casos ambiguos. Esto evita inventar precios, dimensiones, fechas, reglas o versiones.

## 6. Criterios de cierre

- [x] Inventario de fuentes versionadas y conteo CSV reconciliado.
- [x] Mapa de correspondencias y transformaciones documentado.
- [x] Staging PostgreSQL reproducible e idempotente.
- [x] Los 29 CSV procesan sin pérdida de filas.
- [x] 1.658 filas disponibles en staging y registradas como evidencia.
- [x] Primer catálogo canónico promovido y conciliado: 77 recetas, 61 ingredientes, 222 relaciones.
- [x] Aplicación del esquema completo \`rc2\` desde base limpia.
- [x] Auditoría estructural, smoke tests y aserciones de importación aprobadas.
- [x] Ejecución final de GitHub Actions verificada como \`success\`.
- [x] Límites de versión, evidencia y persistencia documentados.

## Declaración final

**ETAPA 3 — IMPORTACIÓN Y NORMALIZACIÓN DE DATOS HISTÓRICOS: COMPLETADA EN SU ALCANCE DE INGESTIÓN, TRAZABILIDAD, STAGING Y PRIMERA PROMOCIÓN CANÓNICA.**

El repositorio contiene ahora las fuentes, el mapa de correspondencias, los importadores reproducibles y una validación automatizada que demuestra la carga íntegra de 1.658 filas y la promoción del catálogo maestro de recetas e ingredientes. La instalación en una base persistente y la normalización de dominios que todavía presentan ambigüedades quedan expresamente fuera de lo que esta ejecución temporal puede certificar.
