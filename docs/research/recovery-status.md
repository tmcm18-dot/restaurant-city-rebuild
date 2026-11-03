# Estado de recuperación

**Corte:** 2026-11-02  
**Alcance:** versiones de 2009 a 2012.

## Criterio de clasificación

| Estado | Significado |
|---|---|
| Confirmado | Evidencia directa o fuente primaria verificable. |
| Corroborado | Coincide en dos o más fuentes independientes. |
| Provisional | Dato comunitario o secundario que requiere contraste. |
| Pendiente | Identificado como objetivo de búsqueda, sin copia íntegra verificada. |
| No disponible | No se ha localizado una copia verificable. |

## Hallazgos iniciales

- Se identificó una decompilación ActionScript 3 de una beta temprana, versión referida como `0.9.143a`, en el repositorio comunitario `Dippys/Restaurant-City-client`.
- Esa beta no debe confundirse con el cliente final de 2012.
- La comunidad de preservación Restaurant City Reborn documenta búsquedas de archivos tardíos.
- La wiki comunitaria conserva datos de objetos, ingredientes, recetas y mecánicas, pero no equivale a una base de datos oficial completa.

## Archivos prioritarios por localizar

| Archivo | Contenido esperado | Estado |
|---|---|---|
| `restaurant.bin` | Objetos interiores | Pendiente de copia íntegra y versión |
| `front.bin` | Objetos/exteriores | Pendiente de copia íntegra y versión |
| `recipe.bin` | Recetas | Pendiente de copia íntegra y versión |
| `avatar.bin` | Avatares/ropa | Pendiente de copia íntegra y versión |
| `quiz.bin` | Preguntas del quiz | Pendiente de copia íntegra y versión |

Los nombres anteriores son objetivos de recuperación reportados por la comunidad; no implican que los archivos estén disponibles ni que se haya verificado su contenido.

## Recursos SWF mencionados

`game.swf`, `game_asset.swf`, `indoor_asset.swf`, `outdoor_asset.swf`, `avatar_asset.swf`, `ingredient_asset.swf`, `perk_asset.swf`, `sound_asset.swf`, `preloader.swf`, `preloader_asset.swf`.

Cada recurso deberá registrarse con hash SHA-256, tamaño, origen, fecha de adquisición, versión y permiso de redistribución antes de incorporarse.

## Próximas tareas

1. Obtener copias verificables de builds y archivos BIN de 2011–2012.
2. Registrar hashes y procedencia sin redistribuir material no autorizado.
3. Comparar datos entre versiones y separar cambios confirmados de diferencias inferidas.
4. Extraer metadatos y documentar formatos antes de implementar importadores.
5. Crear fixtures sintéticos cuando falten datos, marcándolos como datos de prueba.

## Recuperación de investigaciones conversacionales

Se creó el registro [`conversation-recovery-register-2026-11-02.md`](conversation-recovery-register-2026-11-02.md). Reúne los bloques investigados en conversaciones que todavía requieren consolidación documental, identifica discrepancias y define el orden de recuperación.

## Ciclos históricos consolidados recientemente

- **Cámara, fotografías y álbum social:** auditoría [photo-capture-social-album-audit-2026-11-03.md](photo-capture-social-album-audit-2026-11-03.md), datos [photo_capture_historical.csv](../../database/media/photo_capture_historical.csv). Estado parcial: lanzamiento y actualización de tamaño confirmados por Playfish; operación detallada corroborada por Gamezebo; Gourmet Edition iOS desconocido.

**Advertencia:** que un hallazgo figure en ese registro no significa que ya esté confirmado ni que el bloque esté cerrado. Cada investigación debe recuperar URLs y evidencia, estructurar los datos y superar la verificación del repositorio antes de marcarse como completa.


- **Mantenimiento, averías y reparaciones:** auditoría [maintenance-repairs-audit-2026-11-03.md](maintenance-repairs-audit-2026-11-03.md), datos [maintenance_repairs_historical.csv](../../database/mechanics/maintenance_repairs_historical.csv). Estado parcial: EA confirma Bounty roll y Janitor 30% más rápido (2011); Gamezebo describe reparaciones, baños y umbrales arcade/pinball; discrepancia de 6/10 usos para arcade sigue abierta.


- **Catálogo funcional y efectos de objetos:** auditoría [functional-item-effects-audit-2026-11-03.md](functional-item-effects-audit-2026-11-03.md), datos [item_functional_effects_historical.csv](../../database/items/item_functional_effects_historical.csv). Estado parcial: efectos individuales y cambio de economía de máquinas en mayo de 2010 documentados por Playfish; falta cobertura exhaustiva y validación por build.


- **Estaciones funcionales y progresión por recetas:** auditoría [special-stations-audit-2026-11-03.md](special-stations-audit-2026-11-03.md), datos [special_stations_historical.csv](../../database/items/special_stations_historical.csv). Fuentes oficiales confirman desbloqueos y mejoras de varias estaciones; Pizzeria y algunas cadenas de recetas permanecen parciales. Datos comunitarios de Candy Shop no se elevan a oficiales.


- **Niveles de recetas y recompensas de dominio:** auditoría recipe-mastery-progression-audit-2026-11-03.md, datos recipe_mastery_progression_historical.csv. Playfish confirma Cookbooks, boosts y premio de velocidad del 50% por libro completo; 21 requisitos de nivel 10 proceden de páginas Wiki individuales. Escalas GP de Gamezebo y Wiki están en conflicto. Cobertura parcial; niveles 2–9 y catálogo completo pendientes.
