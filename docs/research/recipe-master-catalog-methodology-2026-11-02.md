# Restaurant City — catálogo maestro normalizado (fase 1)

Fecha: 2026-11-02

## Archivos
- `database/seeds/recipes_master.csv`: una fila por receta, con ID interno del proyecto.
- `database/seeds/ingredients_master.csv`: nombres de ingredientes únicos extraídos de las recetas disponibles.
- `database/seeds/recipe_ingredients_master.csv`: relación receta-ingrediente con cantidad explícita.

## Cobertura de esta fase
- Entradas (Starter): 19
- Platos principales (Main): 27
- Postres (Dessert): 17
- Bebidas (Drink): 14
- Total de recetas únicas por nombre y categoría: 77
- Ingredientes distintos por grafía fuente: 61
- Relaciones receta-ingrediente: 222

## Convenciones
- Los IDs `RC-REC-####` y `RC-ING-####` son identificadores internos de esta investigación. No son IDs originales de Restaurant City.
- Se conserva el nombre original en inglés y la grafía de la fuente.
- La tabla puente transforma repeticiones como `Cheese ×3` en una relación con cantidad 3; no se pierde la cantidad indicada.
- La lista de ingredientes es la transcrita por Gamezebo para cada receta; no equivale a cantidades de mejora por nivel.
- `Coffee Bean` y `Coffee Beans` permanecen separados hasta confirmar si son variantes de escritura o registros diferentes.
- Orange Juice queda marcado con disponibilidad especial no confirmada: Gamezebo la incluye en Drinks y también la menciona como recompensa de Gourmet King.
- Los nombres normalizados son inicialmente iguales a los nombres fuente. No se aplicaron traducciones, equivalencias ni fusiones semánticas.
- Los registros se marcan como transcripción secundaria no verificada contra XML/BIN originales ni contra fichas individuales.

## Límites
Este catálogo consolida únicamente las 77 recetas enumeradas en las dos transcripciones previas de Gamezebo. No incluye todavía recetas de eventos, promociones, Fan Freebies, Gourmet King como colección independiente, Smoothie Station ni otras recetas limitadas. Tampoco representa un inventario completo de todos los ingredientes del juego.

## Discrepancias y verificaciones pendientes
1. Desbloqueo de Drinks/Glass of Water: Gamezebo indica nivel 15; la wiki comunitaria consultada indica nivel 9. No se incorpora como dato estructural.
2. Orange Juice: verificar disponibilidad por versión y condición de Gourmet King.
3. Coffee Bean/Coffee Beans: verificar en fichas individuales y datos del cliente/servidor.
4. Recetas iniciales: Gamezebo indica Tomato and Basil Soup, Margarita Pizza y Fruit Selection; el servidor comunitario declara Garden Salad, Burger and Fries y Fruit Selection. Debe resolverse por versión y por fuente primaria.
5. Comparar las recetas con XML/BIN originales o capturas históricas fechadas.
6. Extraer por separado ingredientes, cantidades y progresión de mejora por niveles 1–10.
7. Añadir las colecciones especiales solicitadas en fases posteriores.

## Fuente principal
Gamezebo, Restaurant City Walkthrough: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

Fuentes complementarias para discrepancias: Restaurant City Wiki Recipes (https://restaurantcity.fandom.com/wiki/Recipes), FB Game Guide (https://fbgameguide.blogspot.com/2009/09/), y el repositorio comunitario Dippys/Restaurant-City-Server. Las referencias complementarias no se usan para reemplazar silenciosamente la transcripción de Gamezebo.
