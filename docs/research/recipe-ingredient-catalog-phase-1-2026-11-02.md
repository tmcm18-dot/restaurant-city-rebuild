# Restaurant City — catálogo inicial de recetas e ingredientes

Fecha de recopilación: 2026-11-02

## Alcance
Primera extracción documental de recetas estándar e información histórica de ingredientes. Inventario de investigación; no implica que todos los registros correspondan a una misma versión.

## Fuentes
1. Gamezebo, Restaurant City Walkthrough: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/ — categorías Starter/Main/Dessert/Drink y lista de recetas estándar.
2. FB Game Guide, septiembre de 2009: https://fbgameguide.blogspot.com/2009/09/ — declara 59 ingredientes, 56 platos, 12 bebidas y una demanda total estimada de 2.060 unidades.
3. Restaurant City Wiki, Recipes: https://restaurantcity.fandom.com/wiki/Recipes — referencia acumulativa de recetas estándar, gratuitas, limitadas, Fan Freebies y Gourmet King.
4. Restaurant City Wiki, Ingredients: https://restaurantcity.fandom.com/wiki/Ingredients — declara 101 ingredientes al 8 de abril de 2012.

## Recetas transcritas — entrega inicial
Los nombres e ingredientes se transcriben de Gamezebo. Se conservan los nombres originales. Las repeticiones se indican con ×.

| Categoría | Receta | Ingredientes |
|---|---|---|
| Starter | Tomato and Basil Soup | Tomato |
| Starter | Garden Soup | Salad, Tomato, Egg |
| Starter | Chicken and Leek Soup | Chicken, Leek ×2 |
| Starter | Cream of Mushroom Soup | Mushroom, Milk, Bay leaf |
| Starter | Vegetable Chowder | Milk, Potato, Peas |
| Starter | Pea and Bacon Soup | Peas ×2, Bacon |
| Starter | Camembert Baked in a Box | Cheese ×2, Bread |
| Starter | Tuna Fishcakes | Tuna, Flour, Potato |
| Starter | Bruschetta with Tomato and Basil | Bread, Tomato, Basil |
| Starter | Lamb Samosas | Lamb, Flour, Bay leaf |
| Starter | Caribbean Chicken Salad | Chicken, Beans, Salad |
| Starter | Lobster Soup | Lobster, Butter, Lemon |
| Starter | Pumpkin Soup | Pumpkin, Cream, Chili |
| Starter | Sweetcorn Soup | Sweetcorn, Cream, Egg |
| Starter | Lamb Skewers | Lamb, Garlic, Lemon |
| Starter | Onion Soup | Onion, Garlic, Bay leaf |
| Starter | Tiger Prawn Platter | Prawn, Garlic, Lime |
| Starter | Dim sum | Prawn, Pork, Flour |
| Starter | Meat Platter | Pepperoni, Sausage, Pork, Bread |
| Main | Burger and Fries | Beef, Potato |
| Main | Margarita Pizza | Cheese, Tomato, Flour |
| Main | Roast Chicken | Chicken, Potato, Salad |
| Main | Hot dog and Fries | Sausage, Bread, Potato |
| Main | Pepperoni Pizza | Pepperoni, Cheese, Tomato |
| Main | Roast Beef | Beef, Carrot, Salad |
| Main | Tuna Steak with Vegetables | Tuna, Potato, Carrot |
| Main | Spaghetti Carbonara | Pasta, Bacon, Egg |
| Main | Spaghetti Bolognese | Pasta, Beef, Tomato |
| Main | Chicken Tikka Masala | Chicken, Rice, Bay leaf |
| Main | Tuna Sushi | Tuna, Rice, Wasabi |
| Main | Sausages and Mash | Sausage, Potato, Butter |
| Main | Chili Con Carne | Chili, Beans, Rice |
| Main | Lasagna | Beef, Cheese, Pasta |
| Main | Caesar Salad | Salad, Bread, Egg |
| Main | Vegetarian Fried Rice | Rice, Tofu, Leek, Mushroom |
| Main | Lobster | Lobster, Butter, Salad |
| Main | Grilled Rump Steak | Beef, Potato, Salad |
| Main | Yakibuta Ramen | Noodles, Pork, Onion |
| Main | Seafood Paella | Rice, Saffron, Prawn |
| Main | Mapo Tofu | Tofu, Rice, Chili |
| Main | Pork and Apple Chops | Pork, Apple, Onion |
| Main | Bak Kut Teh | Coriander, Pork, Garlic |
| Main | Three Cup Chicken | Ginger, Basil, Chicken |
| Main | Mushroom Risotto | Rice, Mushroom, Oregano |
| Main | Lamb with Pomegranate Sauce | Lamb, Pomegranate, Garlic |
| Main | Vegetarian Soup Noodles | Noodles, Mushroom, Tofu, Coriander |
| Dessert | Fruit Selection | Strawberry, Apple |
| Dessert | Strawberry Cake | Strawberry, Flour, Butter, Sugar |

## Datos históricos de ingredientes
### Septiembre de 2009
- La fuente declara 59 ingredientes disponibles.
- La fuente calcula 56 platos y 12 bebidas y una demanda total estimada de 2.060 unidades para completarlos.
- Oregano aparece como excepción: la entrada indica que todavía no se utilizaba en ningún plato o bebida.
- La integración con Country Story habría añadido Ginger, Vanilla, Coriander, Wasabi y Oregano.
- Los grupos publicados describen frecuencia de uso/intercambio; no deben convertirse en una escala oficial de rareza.

### Abril de 2012
La wiki declara 101 ingredientes al 8 de abril de 2012. Su tabla de cantidades corresponde al estado acumulado de ese catálogo y no debe equipararse con la demanda estimada de septiembre de 2009.

## Reglas de transcripción
- Conservar los nombres originales en inglés.
- Mantener ingredientes repetidos como cantidades explícitas.
- No inferir cantidades de mejora desde una lista de ingredientes de desbloqueo.
- No asignar una versión exacta a Gamezebo sin evidencia adicional.
- Separar recetas estándar, iniciales gratuitas, limitadas, Fan Freebies y Gourmet King.
- Registrar fuente, fecha, versión conocida y nivel de confianza.
- Documentar discrepancias entre fuentes en lugar de resolverlas por intuición.

## Pendientes
1. La transcripción de las cuatro categorías estándar se consolidó en `database/seeds/recipes_master.csv`; ver metodología en `docs/research/recipe-master-catalog-methodology-2026-11-02.md`.
2. Recuperar y transcribir las imágenes de los grupos de ingredientes de septiembre de 2009.
3. CSV normalizados creados: `database/seeds/recipes_master.csv`, `database/seeds/ingredients_master.csv` y `database/seeds/recipe_ingredients_master.csv`.
4. Contrastar nombres y relaciones con fichas individuales de la wiki.
5. Separar cantidades de desbloqueo de cantidades necesarias para mejorar recetas del nivel 1 al 10.
6. Comparar cortes de 2009, años intermedios y 2012.

## Estado actualizado — 2026-11-02
- Esta entrega inicial contenía una transcripción parcial; su recuento declarado de 47 no debe interpretarse como el total de la lista estándar.
- La consolidación posterior reúne 77 recetas de Gamezebo: 19 Starter, 27 Main, 17 Dessert y 14 Drink.
- El catálogo maestro contiene 61 grafías de ingredientes y 222 relaciones receta–ingrediente; los detalles están en los tres CSV relacionados.
- El inventario histórico completo de ingredientes sigue pendiente: 61 es solo el conjunto derivado de estas 77 recetas.
- La verificación contra XML/BIN originales y fichas individuales sigue pendiente.
