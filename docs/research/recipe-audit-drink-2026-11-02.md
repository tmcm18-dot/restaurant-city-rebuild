# Auditoría Drink Recipes — 2026-11-02

## Resultado de esta revisión

Se amplió el inventario desde 40 a 72 filas y se normalizó a diez columnas. Esta es una transcripción ampliada de lo visible en la tabla Drink de la página Recipes, combinada con el inventario previo y el índice Category:Drink. **No equivale todavía a un catálogo histórico cerrado ni a una validación ingrediente por ingrediente.**

- Filas en CSV: 72
- Columnas: 10
- Claves duplicadas: 0 (validación local del contenido preparado)
- Recetas con ingredientes vacíos: 1 (Strawberry Heaven, celda ambigua)
- Cookbooks vacíos: 6 (celdas sin valor visible o no asignables en la extracción)
- Se preservan ingredientes repetidos como slots independientes.

## Fuentes consultadas

- Tabla principal y explicación de asteriscos/desbloqueo: https://restaurantcity.fandom.com/wiki/Recipes
- Índice Category:Drink (87 páginas): https://restaurantcity.fandom.com/wiki/Category:Drink
- Página individual Cafe Viennois: https://restaurantcity.fandom.com/wiki/Cafe_Viennois
- Página individual Coffee Bar: https://restaurantcity.fandom.com/wiki/Coffee_Bar
- Gamezebo walkthrough (corroboración secundaria de bebidas iniciales): https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

La wiki es comunitaria y mutable; el índice de categoría no es equivalente a la tabla de recetas.

## Discrepancias y límites detectados

1. **Cobertura diferente:** Category:Drink enumera 87 páginas. La tabla Drink extraída en esta consulta contiene un subconjunto y no todas las páginas del índice. No se inventan recetas para completar la diferencia.
2. **Filas del índice o de capturas previas:** Cafe Viennois, Cherry Crazy, Chocolate Milkshake, Chocolate Thickshake, Coco Colada, Coffee, Detox Delight, Drink Me, Strawberry Milkshake, Tea, Tropical Sunrise, Vanilla Hot Chocolate y Witch's Brew se conservan con estado de evidencia diferenciado porque no todas aparecen en la tabla visible de esta extracción.
3. **Butternut Squash:** dos extracciones muestran composiciones y cookbooks incompatibles. La tabla visible más reciente muestra Soda; Sugar; Water; Pineapple; Chili / Special Collectibles; una extracción anterior mostraba Soda; Icecream; Butter / Best of British. Conflicto abierto.
4. **Mango Tango:** la tabla visible actual muestra Mango; Mango; Cherry; Mint; una extracción previa presentaba siete ingredientes. Se conserva la tabla visible actual y se exige cotejo individual.
5. **Strawberry Heaven:** la extracción HTML ubica “Pomegranate Juice*” inmediatamente después del nombre. No se puede asignar con seguridad como ingrediente o receta separada; la fila queda sin ingredientes.
6. **Cookbook incompleto:** Pink Lemonade, Strawberry Heaven, Wheatgrass Shot, Cup of Milk, Fresh Coconut Juice y Golden Ambrosia Ice Cream no muestran cookbook inequívoco o asignable en el extracto; se dejan vacíos.
7. **Limitadas:** el asterisco de la tabla se representa con limited_marker=1 y availability=limited. No aporta fechas exactas de evento ni versión de cliente.
8. **Smoothie Station:** Banana Drama, Fruit Fighters, Just Peachy, Kiwi Sweetie, Tropical Thunder, Very Berry Crush, Raspberry Rumble y Mango Mamba aparecen vinculadas a la estación. Las dos últimas son limitadas/no disponibles según la tabla. Esto no debe confundirse con el archivo de secuencia de mejoras de diez recetas.
9. **Glass of Water:** la introducción de Recipes indica que se aprende automáticamente al nivel 9 cuando se desbloquea el servicio de bebidas; se conserva free_unlock_level_9.
10. **Marcas:** se preserva la grafía Florida's Natural® Brand Orange Juice.

## Clasificación de evidencia

- table_transcribed: visible en la tabla Drink extraída.
- category_or_individual_page: respaldada por el índice o página individual, pero no visible en la tabla actual.
- category_or_previous_capture: retenida desde el inventario/captura anterior, pendiente de validación con página individual.
- category_only: aparece en índice, no en tabla visible actual.
- conflicting_extractions / source_table_ambiguous: contradicción o desalineación que requiere verificación adicional.

## Próximas tareas

1. Revisar páginas individuales de las bebidas conflictivas y de las filas category-only.
2. Completar el índice de 87 bebidas sin asumir que cada página es una receta jugable o que pertenece a la misma versión.
3. Transcribir y auditar recetas de eventos, promociones, Gourmet King y Fan Freebies.
4. Después contrastar ingredientes y cantidades requeridas para subir cada receta de nivel 1 a 10 con páginas individuales y la tabla de Dish Levels.
