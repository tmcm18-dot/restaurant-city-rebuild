# Auditoría inicial de Drink Recipes — 2026-11-02

## Alcance y resultado

Se comparó el inventario existente en `database/recipes/drink_recipes_historical.csv` con la tabla Drink Recipes de la wiki y con la categoría comunitaria Drink.

- CSV previo: 40 recetas, 9 columnas.
- CSV normalizado en esta etapa: 40 recetas, 10 columnas.
- Claves duplicadas: ninguna detectada en el inventario previo.
- Esta etapa es una auditoría de estructura y discrepancias, **no una transcripción completa** de la tabla Drink.

## Fuentes

- Tabla principal: https://restaurantcity.fandom.com/wiki/Recipes
- Índice de categoría: https://restaurantcity.fandom.com/wiki/Category:Drink

La wiki es una fuente comunitaria mutable, no un volcado oficial ni una build histórica fechada.

## Discrepancias identificadas

1. **Cobertura insuficiente:** el índice de categoría declara 87 páginas de bebidas; el CSV previo contiene 40 filas. No deben tratarse como conjuntos equivalentes: el índice incluye nombres que no aparecen en la extracción visible de la tabla y puede incluir páginas sin receta vigente en esa tabla.
2. **Filas ausentes del CSV:** la tabla de recetas muestra, entre otras, Coco Colada, Coffee, Drink Me, Mint Tea, Orange Juice, Peach Iced Tea, Pineapple Smoothie, Pink Lemonade, Russian Cappuccino y Saffron Tea, ausentes del CSV previo.
3. **Bebidas limitadas ausentes:** faltan numerosas filas con asterisco, entre ellas Eggnog, Festive Hot Chocolate, Gingerbread Milkshake, Love Potion, Magic Potion, Hot Easter Chocolate, High Tea, Oktoberfest Mocktail y varias bebidas de eventos posteriores.
4. **Conflicto de Butternut Squash:** una extracción presenta `Soda;Sugar;Water;Pineapple` y cookbook Special Collectibles; otra presenta `Soda;Icecream;Butter` y cookbook Best of British. Se conserva el valor del CSV anterior como provisional; no se resuelve el conflicto sin fuente adicional.
5. **Smoothie Station:** Banana Drama, Fruit Fighters, Just Peachy, Kiwi Sweetie, Tropical Thunder y Very Berry Crush aparecen asociados a esa estación en la tabla. La clasificación de disponibilidad no debe confundirse con la cadena de diez recetas del archivo `smoothie_station.csv`.
6. **Glass of Water:** la introducción de la página indica que se aprende automáticamente al nivel 9 cuando se desbloquea el servicio de bebidas. Se mantiene `free_unlock_level_9`.
7. **Nombres de producto/licencia:** Florida's Natural Brand Orange Juice y Coca-Cola aparecen con marcas registradas en la tabla; conservar grafía de fuente en la transcripción final y documentar cualquier normalización de clave.

## Estado de la estructura

El CSV se normalizó a diez columnas:

`recipe_key,display_name,course,availability,limited_marker,ingredients_ordered,cookbook,evidence_status,source_ref,notes`

Se preservaron los valores ya existentes y se añadió la columna `notes` vacía. No se agregaron recetas ni se inventaron ingredientes en esta etapa.

## Próximo trabajo

1. Transcribir todas las filas de la tabla Drink, conservando el orden de ingredientes y slots repetidos.
2. Registrar explícitamente filas presentes solo en el índice de categoría, sin inventar ingredientes.
3. Resolver Butternut Squash y celdas de cookbook/ingredientes incompletas mediante páginas individuales, capturas o archivos originales.
4. Separar bebidas regulares, limitadas, promocionales y de Smoothie Station.
5. Auditar recetas de eventos, promociones, Gourmet King y Fan Freebies; después contrastar requisitos de mejora por nivel.
