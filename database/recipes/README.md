# Catálogo de recetas e ingredientes

## Alcance de esta entrega

Primer corte estructurado del catálogo. Incluye recetas de muestra de las cuatro categorías, ingredientes normalizados, relaciones receta-ingrediente y progresión de nivel del plato. No representa todavía el catálogo completo de todas las versiones 2009–2012.

## Archivos

- `recipes.csv`: una fila por receta; categoría, disponibilidad, cookbook, nivel inicial y condición de desbloqueo cuando está documentada.
- `ingredients.csv`: catálogo maestro de ingredientes conocidos en las recetas incorporadas. No es todavía el inventario completo de 101 ingredientes.
- `recipe_ingredients.csv`: relación normalizada receta/ingrediente. `recipe_quantity` cuenta apariciones del ingrediente en los slots de la tabla de recetas; no debe interpretarse como cantidades culinarias.
- `dish_levels.csv`: títulos, puntos Gourmet por cliente y puntos concedidos al subir de nivel.

## Interpretación de cantidades

Hay dos conceptos diferentes:

1. **Composición/lista de receta:** los ingredientes que aparecen en la tabla de recetas. Cuando un ingrediente aparece repetido, se conserva la multiplicidad.
2. **Mejora del plato:** la wiki de cada plato puede indicar cuántas unidades de cada ingrediente hacen falta para alcanzar nivel 10. En los casos con página individual consultada se registran diez unidades por ingrediente. Para otras recetas, `level_10_upgrade_quantity=10` queda marcado como `rule_inferred`, no como dato confirmado para esa receta.

No se calcula un consumo por cada nivel intermedio sin evidencia. La tabla de progresión contiene GP, no una tabla de coste de ingredientes por nivel.

## Estados de evidencia

- `corroborated`: dato respaldado por una página de catálogo y/o página individual.
- `provisional`: dato transcrito de una fuente comunitaria o secundaria, pendiente de contraste por build.
- `rule_inferred`: valor derivado de una regla general y aún no confirmado en la página individual de la receta.
- `confirmed_individual_page`: cantidad o ingrediente explícitamente indicado en una página individual de plato.

## Advertencias de calidad

- La tabla de Tomato and Basil Soup se representa de forma incompleta en el extracto consultado: aparece Tomato, aunque el nombre del plato menciona Basil. No inventar el slot faltante; queda señalado para verificación.
- Las recetas marcadas como free comienzan en nivel 1 según la wiki; muchas otras empiezan en nivel 0 y deben llegar al nivel 1 antes de servirse.
- Las recetas de tiempo limitado deben registrarse con su ventana temporal real cuando se consiga evidencia fechada.
- Los nombres y cantidades pueden cambiar entre revisiones de la wiki o builds del juego. Añadir versión, fecha y fuente por registro antes de convertirlos en datos definitivos.
