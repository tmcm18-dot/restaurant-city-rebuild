# Clasificación histórica de disponibilidad

Fuente principal: [Recipes — Restaurant City Wiki](https://restaurantcity.fandom.com/wiki/Recipes), consulta web del 2 de noviembre de 2026.

La tabla comunitaria distingue:

- **Free Recipe:** se entrega automáticamente al comenzar o al desbloquear bebidas.
- **Freely Available:** receta aprendible de forma permanente según la tabla actual de la wiki.
- **Limited Time:** disponible durante períodos acotados; las filas marcadas con asterisco se identifican como no obtenibles actualmente en esa tabla.

La wiki incluye además Fan Freebies, recompensas de Gourmet King, comidas temáticas y Sunday Special. No deben convertirse automáticamente en “evento anual”: hace falta evidencia fechada para establecer la ventana exacta y si la receta volvió a estar disponible.

## Reglas para el catálogo

1. Conservar el marcador `*` de la tabla histórica como `limited_marker=1`.
2. No inferir fecha de evento a partir del nombre o cookbook.
3. No inferir disponibilidad actual del juego original a partir de una wiki contemporánea; el juego cerró y la tabla es retrospectiva.
4. Mantener la composición en slots ordenados, incluso si un ingrediente se repite.
5. Dejar slots vacíos como `unknown` si el render de la fuente perdió datos; no completar por intuición.
6. Registrar fuente y fecha de consulta en cada importación.

## Estado del inventario

`starter_recipes_historical.csv` contiene la primera transcripción estructurada de las filas de Starter visibles en la tabla de la wiki. Es una extracción inicial, no una certificación de que cubre todas las versiones del período 2009–2012. La fila Tomato and Basil Soup aparece incompleta en la tabla renderizada; Carolina Hush Puppies también muestra un solo ingrediente. Waldorf Salad aparece truncada en el resultado consultado y no se completa sin recuperar la fila completa.

Las categorías Main, Dessert y Drink requieren transcripción y control de duplicados en entregas siguientes. La receta gratuita Glass of Water se desbloquea automáticamente al nivel 9; no se debe confundir con bebidas especiales de eventos.
