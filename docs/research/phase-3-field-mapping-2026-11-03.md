# Etapa 3 — Bloque 2: mapa de correspondencias CSV → rc2

**Fecha:** 2026-11-03  
**Estado:** mapeo lógico completado; los CSV todavía no se consideran datos canónicos hasta pasar staging, normalización y conciliación.  
**Repositorio:** `tmcm18-dot/restaurant-city-rebuild`

## Principios de importación

1. La fuente original se conserva sin modificar; cada fila se copia primero a staging como JSONB, junto con archivo, número de fila, hash de contenido y lote.
2. Ningún ID `RC-REC-*`, `RC-ING-*`, `ITM-*` o `EVT-*` se trata como ID original de Playfish. Son identificadores de investigación.
3. Ninguna receta/ingrediente se asigna a una versión histórica concreta si el CSV no identifica build. Se usará una versión técnica explícita `unknown-historical-build` con evidencia provisional; no se afirmará que representa un build real.
4. Los nombres fuente, grafías, cantidades repetidas, notas y estado de evidencia se conservan. Los nombres canónicos son claves internas derivadas de claves explícitas o normalización reproducible.
5. Los costes de mejora no se derivan multiplicando ingredientes base. Los campos inferidos se quedan en staging o en un registro separado con su estado de evidencia.
6. La importación es idempotente: reejecutar el mismo archivo no crea filas duplicadas.
7. Fuentes incompatibles se mantienen como afirmaciones distintas enlazadas a sus fuentes; no se resuelven por precedencia arbitraria.

## Correspondencias de contenido

| Archivo CSV | Identidad / destino canónico | Campos y transformaciones | Tratamiento |
|---|---|---|---|
| `database/seeds/recipes_master.csv` | `rc2.recipes`, `rc2.recipe_versions` | `recipe_id` queda como clave externa de investigación; `normalized_name` → `canonical_key`; `source_name` → `display_name`; `category` → categoría normalizada; `availability_type` → enum permitido; `verification_status` → estado compatible; `notes` → notas | Importable tras validar categoría y estado; versión desconocida explícita |
| `database/seeds/ingredients_master.csv` | `rc2.ingredients`, `rc2.ingredient_versions` | `ingredient_id` externo; `normalized_name` → clave; `source_name` → nombre; `first_known_period` solo como atributo/evidencia, no fecha inventada | Importable tras resolver la versión desconocida |
| `database/seeds/recipe_ingredients_master.csv` | `rc2.recipe_ingredients` | resolver IDs externos a IDs internos; sumar cantidades solo si una misma receta repite el mismo ingrediente; mantener el orden y nombres de slots en staging/evidencia | Importable; no mezclar con costes de mejora |
| `database/recipes/recipes.csv` | `rc2.recipes`, `rc2.recipe_versions` | `recipe_key` → clave; `display_name`; `course` → category; `initial_level` → unlock_level solo cuando semántica confirmada; `availability` → availability_type; `version_scope` → notas/alcance | Catálogo wiki separado del seed Gamezebo; reconciliar por clave/nombre, no sobrescribir |
| `database/recipes/starter_recipes_historical.csv` | `rc2.recipes`, `rc2.recipe_versions`, `rc2.recipe_ingredients` | `recipe_key`, `display_name`, `course`, `availability`, `ingredients_ordered`, `cookbook`, `evidence_status`, `notes`; separar lista con `; `; preservar repetidos como quantity | Importar en namespace de evidencia wiki; incomplete/ambiguous permanece explícito |
| `database/recipes/main_recipes_historical.csv` | mismas tablas de receta | mismas transformaciones; categoría main | Igual que Starter |
| `database/recipes/dessert_recipes_historical.csv` | mismas tablas de receta | mismas transformaciones; categoría dessert | Igual que Starter |
| `database/recipes/drink_recipes_historical.csv` | mismas tablas de receta | mismas transformaciones; categoría drink; availability smoothie_station no equivale a disponibilidad estándar | Igual; Smoothie Station se vincula además a actividad especial |
| `database/recipes/ingredients.csv` | `rc2.ingredients`, `rc2.ingredient_versions` | `ingredient_key` → canonical_key; `display_name`; `category` → ingredient_group; `reported_total_april_2012` → attributes JSONB sin tratarlo como inventario verificado | Importable como fuente wiki provisional |
| `database/recipes/recipe_ingredients.csv` | `rc2.recipe_ingredients` y, solo si hay evidencia específica, `rc2.recipe_upgrade_requirements` | `recipe_key`, `ingredient_key`, `recipe_quantity`; `level_10_upgrade_quantity` solo upgrade si `upgrade_quantity_status` no es inferido; mantener ambos estados | No cargar cantidad inferida como hecho. Las filas inferidas quedan en staging/evidence |
| `database/recipes/special_access_events.csv` | `rc2.special_activity_definitions`, `special_activity_steps`, `event_versions`, `event_recipe_availability` | `access_channel` define actividad; `item_name/type` identifica recompensa/receta; `date_or_period` se conserva como texto si no es fecha inequívoca; `availability` → step_type/reglas | Importar sin duplicar la identidad de receta; el registro representa acceso/recompensa |
| `database/recipes/smoothie_station.csv` | `rc2.special_activity_definitions`, `special_activity_steps` | secuencia → sequence_order; recipe → display_name/recipe link si existe; efecto → step_rules JSONB; disponibilidad y fuente → evidencia | Importar como cadena de progresión de estación; no asumir fecha/build |
| `database/recipes/dish_levels.csv` | `rc2.recipe_upgrade_requirements` no corresponde; destino candidato `level_requirements`/tabla de configuración de nivel de plato | puntos, nombre de nivel y apariencia son progresión/calidad del plato, no ingredientes de mejora | Staging + evidencia; falta entidad canónica específica, no forzar en recipe upgrades |
| `database/recipes/catalog_coverage.csv` | documentación de calidad / staging | conteos y huecos por curso | Metadatos de cobertura; nunca filas de recetas |
| `database/seeds/initial-research.csv` | `rc2.sources` / `evidence_records` | registrar fuentes y observaciones; validar columnas reales antes de promoción | Registro de investigación, no contenido de juego |
| `database/seeds/mechanics.csv` | `rc2.mechanic_profiles` + `evidence_records` | claves/configuración/estado según encabezado; valores sin build quedan provisional | Staging primero; no ejecutar reglas como código |

## Correspondencias de objetos, eventos y sistemas

| Archivo CSV | Destino propuesto | Transformación / límite |
|---|---|---|
| `database/items/item_catalog_historical.csv` | `rc2.items`, `rc2.item_versions`, `rc2.evidence_records` | `item_id` es ID de investigación; mapear `item_class` a item_family mediante tabla explícita; slot, efecto, adquisición y fechas se guardan en attributes JSONB; no inventar precio, huella ni unlock_level |
| `database/events/events_promotions_historical.csv` | `rc2.events`, `rc2.event_versions`, `rc2.evidence_records`; campañas solo si event_type demuestra promoción comercial | `event_id` clave externa; ventana en texto se parsea solo si formato de fecha validado; `availability_scope` y `access_condition` en descripción/atributos; no crear reward links sin recompensa identificada |
| `database/construction/construction_placement_rules_historical.csv` | `rc2.placement_checks` no es catálogo histórico; destino candidato a perfil espacial / mechanic_profiles | Reglas y restricciones permanecen staging hasta identificar una tabla histórica de perfiles; no crear checks de ejecución a partir de afirmaciones |
| `database/construction/interior_dimensions_historical.csv` | `rc2.restaurant_floors` solo como plantilla/valor por versión, no como estado de jugador | Dimensiones históricas deben vincularse a build y tipo de espacio; sin build quedan staging |
| `database/construction/outdoor_expansions_historical.csv` | `rc2.items/item_versions` si es oferta/expansión identificada; `shop_offers` solo si precio y moneda constan | Coste, dimensiones y fechas no se infieren; guardar como evidencia hasta resolver versión |
| `database/mechanics/customers_service_popularity_historical.csv` | `rc2.mechanic_profiles`, `rc2.evidence_records` | variables y reglas descriptivas como configuración versionada; no insertar métricas operativas ni crear clientes ficticios |
| `database/mechanics/economy_gp_offline_historical.csv` | `rc2.economy_parameters`, `rc2.currency_definitions`, `rc2.evidence_records` | moneda/valores solo con unidad, versión y evidencia; fórmulas o aproximaciones no verificadas quedan en JSONB/evidence provisional |
| `database/mechanics/employees_energy_historical.csv` | `rc2.mechanic_profiles`, posible tabla de perfiles de empleados si se confirma el dominio | energía, velocidad y reglas de descanso no se insertan como valores por defecto sin versión |
| `database/mechanics/gardens_ingredients_historical.csv` | `rc2.ingredients/ingredient_versions` si son ingredientes; `special_activity_definitions` si es jardín/actividad | separar identidad del ingrediente de la mecánica de cultivo; no duplicar ingrediente por fuente |
| `database/mechanics/food_quiz_gourmet_king_historical.csv` | `rc2.special_activity_definitions`, `special_activity_steps`, `evidence_records` | preguntas/recompensas/flujo se guardan como actividad; no adjudicar receta como recompensa sin fila explícita |
| `database/progression/player_awards_challenges_historical.csv` | `rc2.reward_definitions`, `rc2.unlock_rules`, `rc2.evidence_records` | premios/desafíos se clasifican por tipo; cantidades y criterios solo si el CSV los define explícitamente |
| `database/seeds/assets.csv` | `rc2.assets` | filename/type/origin/recovery/right status; no marcar verified sin archivo binario y hash SHA-256 real |

## Estados de evidencia: traducción conservadora

| Estado de origen | Estado rc2 |
|---|---|
| `confirmed`, `official_primary` | `confirmed` solo si la afirmación y localizador son específicos |
| `corroborated`, `corroborated_individual` | `corroborated` |
| `transcribed`, `table_transcribed`, `transcribed_secondary_source_unverified`, `provisional`, `source_table_incomplete`, `source_table_ambiguous`, `rule_inferred` | `provisional` (conservar literal original en raw/evidence) |
| `disputed`, `corrected` | `disputed` o `provisional` con nota de contradicción/corrección; no borrar el valor anterior |
| `pending`, `unavailable` | `pending` / `unavailable` según enum de destino |

## Decisiones para el primer piloto

- La primera carga se hará a staging, no directamente a tablas canónicas.
- El lote piloto será el conjunto de tres CSV maestros `recipes_master`, `ingredients_master`, `recipe_ingredients_master`, porque tienen claves explícitas y relaciones verificables.
- La promoción canónica de recetas/ingredientes se hará en una segunda pasada, cuando exista una versión de referencia explícita y la reconciliación de colisiones entre Gamezebo y wiki esté documentada.
- Los CSV con formato de lista separada por punto y coma se analizan con CSV estándar; nunca dividir una fila cruda con `split(',')`.
- Los registros de acceso especial no se duplican como recetas; son vínculos de disponibilidad/acceso.

## Pendientes que impiden la promoción canónica completa

1. Determinar la semántica exacta de los campos de `dish_levels.csv` y diseñar entidad de niveles de plato.
2. Confirmar encabezados y valores de todos los CSV de mecánicas/construcción para fijar transformaciones de campo exactas.
3. Resolver la versión/build de los catálogos que hoy dicen `version unknown`.
4. Conciliar duplicados por clave/nombre entre Gamezebo y wiki sin fusionar contradicciones.
5. Obtener XML/BIN o snapshots primarios para subir el nivel de evidencia.
6. Confirmar reglas de parseo de fechas con rangos abiertos y ventanas expresadas como texto.

El mapeo de destinos es una especificación de importación, no una afirmación de que todas las filas ya estén cargadas en tablas canónicas.
