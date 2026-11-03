# Etapa 3 — Bloque 1: inventario inicial de fuentes y datos

**Fecha de auditoría:** 2026-11-03  
**Rama revisada:** `main`  
**Repositorio:** `tmcm18-dot/restaurant-city-rebuild`  
**Estado:** inventario inicial completado; no se ejecutaron importaciones.

## 1. Resultado ejecutivo

Se inspeccionó el árbol completo de Git de la rama `main` y se recuperaron los contenidos de los archivos CSV identificados. El árbol contiene **153 archivos versionados**. Se identificaron **29 CSV** que contienen datos históricos, catálogos, semillas o índices de investigación.

La base ya contiene material importable en varias áreas, no solamente recetas. Sin embargo, los CSV son fuentes de investigación con formatos y niveles de evidencia diferentes; no deben cargarse directamente como si fueran datos canónicos validados.

El esquema `rc2` dispone de entidades versionadas y de procedencia (entre ellas `game_versions`, `sources`, `evidence_records`, `ingredients`, `ingredient_versions`, `recipes`, `recipe_versions`, `recipe_ingredients`, `items`, `item_versions`, `events` y `event_versions`). El modelo es de reconstrucción y no una copia de la base original de Playfish.

## 2. Inventario de CSV versionados

Los conteos indicados son líneas físicas observadas, incluida la cabecera. No se presentan como conteos definitivos de registros CSV porque todavía falta una validación formal de parsing, encoding, columnas, comillas y duplicados.

| Área | Archivo | Líneas físicas | SHA del blob |
|---|---|---:|---|
| Construcción | `database/construction/construction_placement_rules_historical.csv` | 30 | `8e90d4e4f157f002d53a8d1fb974a5d856fdcac7` |
| Construcción | `database/construction/interior_dimensions_historical.csv` | 27 | `d0f5b3422e5022e0b5e965cda4101d0b6e91d0c9` |
| Construcción | `database/construction/outdoor_expansions_historical.csv` | 15 | `886e463064800fffa12868e738a7e8f35fd30e87` |
| Eventos | `database/events/events_promotions_historical.csv` | 142 | `b728b9b3d3325074bf886514c21b7e1487db60b3` |
| Objetos | `database/items/item_catalog_historical.csv` | 220 | `432eee6003a1a6a51d80e1b6fe741ae24c85dbc9` |
| Mecánicas | `database/mechanics/customers_service_popularity_historical.csv` | 31 | `48595ecc7b25f9437f518669934567f51f47b243` |
| Economía | `database/mechanics/economy_gp_offline_historical.csv` | 53 | `ff8f74f43c296ffe48ecb2e4af1125542a9501b1` |
| Empleados | `database/mechanics/employees_energy_historical.csv` | 35 | `f2706c8ecb2f1df08e4abfde448565b841e1ec48` |
| Gourmet King | `database/mechanics/food_quiz_gourmet_king_historical.csv` | 21 | `9aa0a762aeef10501b13bf4952094f44888ac2ad` |
| Jardines | `database/mechanics/gardens_ingredients_historical.csv` | 42 | `6c3dc349124fbb4879ebcf240d6747fdc4cff20d` |
| Progresión | `database/progression/player_awards_challenges_historical.csv` | 46 | `4fab1feacbe8f018e4ca948d0bd8dcf6d535dbbd` |
| Recetas | `database/recipes/catalog_coverage.csv` | 5 | `15c58f530d68c2629d644d89d142ccf9fce4d97d` |
| Recetas | `database/recipes/dessert_recipes_historical.csv` | 109 | `b068aa6dc96796772e5d46dcf1b294a8103aa28e` |
| Recetas | `database/recipes/dish_levels.csv` | 11 | `06ac1317b9741ee2b0c257671d32741f5976501d` |
| Recetas | `database/recipes/drink_recipes_historical.csv` | 73 | `c9fdb10b4acc01830fbc7d8577bcac02cfdf82bc` |
| Recetas | `database/recipes/ingredients.csv` | 72 | `e71bb3366bc15a162e570053025783dfff7c1247` |
| Recetas | `database/recipes/main_recipes_historical.csv` | 126 | `a70adec1944b126d3a8433ce6cd0e614dc765fbc` |
| Recetas | `database/recipes/recipe_ingredients.csv` | 72 | `56e9de050e3bdead3ffbbf32feb7653d84fd1d31` |
| Recetas | `database/recipes/recipes.csv` | 23 | `3514c0ca3ef2f33c440e6f7f77284f9c671d5c38` |
| Recetas | `database/recipes/smoothie_station.csv` | 11 | `47da0dbdeae352eed48d362d52cba8ceb3d48124` |
| Recetas | `database/recipes/special_access_events.csv` | 19 | `60e9007068d94c175106263837179327349a3164` |
| Recetas | `database/recipes/starter_recipes_historical.csv` | 87 | `68b5ea2ed7e70c217ad1e055356393d3d6fecc46` |
| Semillas | `database/seeds/assets.csv` | 16 | `f36200481a79c6e5d160d6f3ba3a0665728ae0cd` |
| Semillas | `database/seeds/ingredients_master.csv` | 62 | `6c05a7cc63add26efd8317f2346647add4db85ff` |
| Semillas | `database/seeds/initial-research.csv` | 8 | `017dcf5af4ecff831899108dc2616f5318091379` |
| Semillas | `database/seeds/mechanics.csv` | 20 | `c06eddfcd9a624332e5478ec3ebe340e8f3ee53d` |
| Semillas | `database/seeds/recipe_ingredients_master.csv` | 223 | `1d51e03f5a7184f2896b70175a9bec60d43d7948` |
| Semillas | `database/seeds/recipes_master.csv` | 78 | `7629a2076877752c7cefdc46b20c7b027b1ba2f7` |
| Estaciones | `database/stations/special_stations_unlocks_historical.csv` | 10 | `617273761365239bfd074072c459ea30866b20cc` |

## 3. Hallazgos por dominio

### 3.1 Recetas e ingredientes

Hay dos conjuntos que no deben mezclarse sin conciliación:

- Semillas iniciales: 77 recetas, 61 ingredientes únicos y 222 relaciones receta-ingrediente, basadas en la transcripción secundaria de Gamezebo.
- Catálogo histórico ampliado: archivos por categoría y tablas de recetas/ingredientes derivados de la wiki comunitaria, con filas incompletas, ambiguas, duplicadas o sin build/fecha exacta.

El README de `database/recipes` documenta expresamente que los CSV ampliados no son un catálogo histórico cerrado. La disponibilidad limitada de la wiki no equivale a una fecha histórica exacta. Se conservarán ambas fuentes como observaciones distintas, no se sobrescribirá una con la otra.

### 3.2 Eventos, objetos, construcción y mecánicas

Existen CSV históricos separados para eventos/promociones, objetos, dimensiones y expansiones, reglas de colocación, economía, empleados, clientes/popularidad, jardines, Gourmet King, progresión y estaciones especiales. Sus esquemas son heterogéneos: algunos registran afirmaciones/valores con fuente y estado; otros describen filas de catálogo. Requieren adaptadores por dominio y no un importador genérico que asuma columnas comunes.

### 3.3 Activos originales y datos comunitarios

La auditoría previa de `Dippys/Restaurant-City-Server` encontró parsers comunitarios que esperan XML/BIN bajo `public/data`, pero los archivos originales no están versionados en el commit inspeccionado; `.gitignore` excluye `public/data`. El código comunitario contiene ciertos IDs, hashes y datos iniciales, pero no reemplaza los XML/BIN de origen ni demuestra por sí solo que una extracción sea una instantánea oficial sin modificaciones.

No se recuperaron ni incorporaron binarios protegidos en esta auditoría.

## 4. Fuentes y niveles de evidencia

El esquema ya permite registrar fuentes y evidencias separadamente. Para la importación se aplicarán estas reglas:

1. Cada fila importada conserva ruta y nombre del archivo de origen, clave original, URL/fuente declarada y estado de verificación.
2. Una guía secundaria, wiki comunitaria, código de un servidor comunitario y anuncio oficial se registran como tipos de fuente diferentes.
3. Una fecha de consulta no se confundirá con una fecha de publicación, versión o disponibilidad en el juego.
4. Los registros contradictorios se conservan como evidencias separadas; la normalización no elige silenciosamente un ganador.
5. Los identificadores `RC-REC-*` y `RC-ING-*` son claves internas del proyecto, no IDs originales de Playfish.
6. Los valores derivados o inferidos no se elevarán a confirmados durante la importación.

## 5. Riesgos y pendientes detectados

- No se ha ejecutado todavía un parser CSV estricto sobre todos los archivos.
- No se ha auditado aún la unicidad de claves, duplicados exactos, claves foráneas lógicas ni variantes de nombres entre dominios.
- Los CSV de recetas tienen formatos paralelos y posible solapamiento entre semillas y transcripciones históricas.
- Los campos de versión/fecha son incompletos o expresan ventanas amplias.
- No existe todavía un registro canónico completo de builds históricas con el que asociar cada observación.
- Los XML/BIN originales no están disponibles en el repositorio comunitario inspeccionado.

## 6. Decisión del Bloque 1

**Resultado:** inventario inicial aprobado como base para el Bloque 2.

**No realizado:** carga a PostgreSQL, creación de tablas de staging, asignación de IDs de base de datos, deduplicación destructiva ni transformación de los CSV fuente.

La siguiente tarea es construir el mapa de correspondencias por dominio entre los encabezados reales de cada CSV y las tablas `rc2`, identificando campos directos, transformaciones, campos sin destino y datos que deben permanecer como evidencia sin convertirse en catálogo canónico.

## 7. Referencias internas

- [Cierre de Etapa 1](recipe-phase-1-closeout-2026-11-02.md)
- [Cierre de Etapa 2](phase-2-closeout-2026-11-03.md)
- [Disponibilidad de datos del servidor comunitario](community-data-availability-2026-11-02.md)
- [Estado de preservación externa](external-preservation-status-2026-11-02.md)
- [Documentación de transcripción histórica de recetas](../../database/recipes/README.md)
- [Modelo versionado de contenido](../../database/schema/phase-2-content-model-v2.sql)
