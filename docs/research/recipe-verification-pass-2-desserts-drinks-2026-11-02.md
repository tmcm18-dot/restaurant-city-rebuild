# Restaurant City — verificación de recetas, pase 2: postres y bebidas

Fecha: 2026-11-02

## Objetivo y fuentes

Contrastar las 17 recetas Dessert y las 14 recetas Drinks transcritas desde Gamezebo con el índice comunitario de recetas de Restaurant City Wiki.

Fuentes:
- Gamezebo, Restaurant City Walkthrough: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
- Restaurant City Wiki, Recipes: https://restaurantcity.fandom.com/wiki/Recipes
- Restaurant City Wiki, Level (Dish): https://restaurantcity.fandom.com/wiki/Level_(Dish)

La wiki reúne recetas pasadas y presentes, incluidas recetas de eventos y ofertas limitadas. Su presencia en el índice no implica disponibilidad permanente ni que todas correspondan a una misma versión del juego.

## Resultado ejecutivo

- Postres contrastados: 17 de 17 con correspondencia en el índice.
- Bebidas contrastadas: 14 de 14 con correspondencia en el índice.
- Discrepancias de grafía/normalización: Chocolate Cake with Ice Cream / Chocolate Cake with Icecream; Strawberry Cheesecake / Strawberry Cheese Cake; Coffee Bean / Coffee Beans en Espresso.
- Discrepancia de desbloqueo: Glass of Water aparece en Gamezebo con nivel 15 y en la wiki con nivel 9.
- No se modificaron los CSV maestros. Los nombres e ingredientes originales de Gamezebo se conservan.

## Postres

| Receta en el maestro | Resultado del contraste | Observación |
|---|---|---|
| Fruit Selection | Coincide | Strawberry, Apple. La wiki la identifica como postre inicial. |
| Strawberry Cake | Coincide | Strawberry, Flour, Butter, Sugar. |
| Chocolate Cake with Ice Cream | Coincide con variante de grafía | La wiki escribe Chocolate Cake with Icecream; ingredientes equivalentes. |
| Strawberry Cheesecake | Coincide con variante de nombre | La wiki escribe Strawberry Cheese Cake; ingredientes equivalentes. |
| Pancakes | Coincide | Flour, Egg, Butter. |
| Creme Brulee | Coincide | Egg, Cream, Sugar. Se conserva la grafía de la fuente. |
| Pumpkin Pie | Coincide | Pumpkin, Flour, Sugar. |
| Cheese Board | Coincide | Cheese ×3. |
| Banana Split | Coincide | Banana, Cream, Icecream/Ice Cream. |
| Sundae | Coincide | Icecream/Ice Cream, Chocolate, Cream. |
| Mango Pudding | Coincide | Mango, Milk, Lime. |
| Kiwi Sorbet | Coincide | Kiwi, Lemon, Sugar. |
| Exotic Fruit Skewers | Coincide | Dragon Fruit, Mango, Kiwi. |
| Pomegranate Parfait | Coincide | Pomegranate, Cream, Egg. |
| Vanilla Panna Cotta | Coincide | Vanilla, Sugar, Milk. |
| Tiramisu | Coincide | Egg, Cream, Coffee Beans. |
| Sweet Rice Cake | Coincide | Rice ×2, Sugar. |

## Bebidas

| Receta en el maestro | Resultado del contraste | Observación |
|---|---|---|
| Glass of Water | Coincide | Water, Ice, Lime. Nivel de desbloqueo discrepante entre fuentes. |
| Espresso | Coincide con discrepancia de grafía | Gamezebo: Coffee Bean ×2; wiki: Coffee Beans ×2. Water en ambas. |
| Coffee | Coincide | Coffee Beans, Sugar, Milk. |
| Tea | Coincide | Tea Leaves, Sugar, Water. |
| Chocolate Milkshake | Coincide | Chocolate, Ice Cream/Icecream, Milk. |
| Strawberry Milkshake | Coincide | Strawberry, Ice Cream/Icecream, Milk. |
| Lemonade | Coincide | Lemon, Ice, Water. |
| Peach Iced Tea | Coincide | Peach, Tea Leaves, Water. |
| Bubble Tea | Coincide | Tea Leaves, Milk, Sugar. |
| Fruit Smoothie | Coincide | Ice, Strawberry, Banana. |
| Ginger Beer Float | Coincide | Ginger, Sugar, Ice Cream/Icecream. |
| Vanilla Hot Chocolate | Coincide | Vanilla, Chocolate, Cream. |
| Saffron Tea | Coincide | Saffron, Tea Leaves, Water. |
| Orange Juice | Coincide | Orange. La guía también menciona la receta en contexto de Gourmet King; disponibilidad por versión pendiente. |

## Discrepancias y decisiones pendientes

### 1. Glass of Water: nivel de desbloqueo
- Gamezebo sitúa el desbloqueo de Drinks y Glass of Water en nivel 15.
- Restaurant City Wiki indica que Glass of Water se aprende automáticamente en nivel 9.
- La página comunitaria de niveles también señala nivel 9.
- Decisión: no sobrescribir datos del catálogo de recetas. Registrar el nivel como discrepancia histórica pendiente de resolver por versión/captura o datos originales.

### 2. Espresso: Coffee Bean / Coffee Beans
- Gamezebo transcribe Coffee Bean dos veces.
- La wiki muestra Coffee Beans dos veces.
- Decisión: conservar el texto original de Gamezebo en el maestro. No unificar singular/plural hasta disponer de evidencia primaria.

### 3. Variantes de nombres y escritura
- Chocolate Cake with Ice Cream / Chocolate Cake with Icecream.
- Strawberry Cheesecake / Strawberry Cheese Cake.
- Ice Cream / Icecream en varias recetas.
- Decisión: no alterar source_name ni normalizar automáticamente. Se pueden agregar alias de búsqueda en una fase posterior, con trazabilidad.

### 4. Orange Juice
La receta figura en la lista de Drinks de Gamezebo y en la tabla de bebidas de la wiki. Gamezebo también menciona su aparición como recompensa de Gourmet King. La presencia en el catálogo no prueba que su método de obtención fuera idéntico en todas las versiones.

## Alcance y limitaciones

- Este pase verifica correspondencia de nombre e ingredientes contra el índice comunitario; no verifica cantidades necesarias para subir cada receta de nivel.
- No se verificaron XML/BIN originales ni capturas primarias fechadas.
- La wiki es una fuente comunitaria secundaria y su tabla combina recetas de diferentes periodos, eventos y locales temáticos.
- No se debe interpretar que las recetas estándar de Gamezebo agotan todas las recetas históricas del juego.
- No se añadieron al maestro recetas de eventos, Fan Freebies, Sunday Special, Gourmet King ni Smoothie Station en este pase.
- No se modificaron recipes_master.csv, ingredients_master.csv ni recipe_ingredients_master.csv.

## Estado del pase

**Postres y bebidas: contraste de índice completado (31/31).** Las discrepancias y límites están documentados. La verificación primaria por versión y las cantidades de mejora siguen pendientes.
