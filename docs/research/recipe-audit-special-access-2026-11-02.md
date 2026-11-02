# Auditoría de acceso especial, Gourmet King y Fan Freebies — 2026-11-02

## Alcance

Esta fase documenta **cómo se podían obtener** recetas y regalos especiales. No sustituye los cuatro catálogos de Starter, Main, Dessert y Drink, ni demuestra por sí sola que un elemento estuviera disponible en todas las versiones del juego.

Se creó `database/recipes/special_access_events.csv` como registro de procedencia y canal de obtención. Contiene 18 registros; cada registro identifica canal, elemento, tipo, periodo, disponibilidad y nivel de evidencia.

## Hallazgos con evidencia primaria de Playfish

### Gourmet King

- El anuncio oficial del 10 de febrero de 2010 informa que Gourmet King dejaría de distribuir Vegetarian Soup Noodles, Chicken Tacos, Chocolate Mousse y Meat Platter.
- El anuncio oficial del 16 de marzo de 2010 enumera 2010 Cake y Meat Platter como recetas que los jugadores podían compartir y reclamar mediante Gourmet King.
- Meat Platter aparece, por tanto, retirado del pool en febrero y de nuevo disponible en el anuncio de marzo. No se debe modelar como eliminación permanente de la receta.
- El anuncio de marzo explica que encontrar al personaje habilitaba compartir la recompensa con amigos; quien recibía el enlace podía reclamarla.

Fuentes:
- https://officialrestaurantcity.wordpress.com/tag/playfish-cash/ (publicación Love Overload!, 2010-02-10)
- https://officialrestaurantcity.wordpress.com/2010/03/16/new-york-new-york/ (publicación New York, New York!, 2010-03-16)

### Eventos y promociones temáticas

- **Valentine Cake:** Playfish la anunció como postre limitado el 10 de febrero de 2010 y señaló que debía aprenderse antes del 1 de marzo.
- **Love Potion:** bebida limitada, con Strawberry, Saffron y Vanilla; debía aprenderse antes del 9 de marzo.
- **Giant Pretzel** y **Pastrami Sandwich:** anunciadas como platos limitados durante la semana temática New York del 16 de marzo de 2010. La primera es Starter y la segunda Main según el anuncio.
- Las recetas y datos de ingredientes de estas entradas se conservan en sus CSV de categoría; este registro especial no duplica sus slots de ingredientes.

Fuente primaria: https://officialrestaurantcity.wordpress.com/2010/03/16/new-york-new-york/ y https://officialrestaurantcity.wordpress.com/tag/playfish-cash/

## Fan Freebies

Una recopilación periodística del 29 de marzo de 2010 enumera seis enlaces gratuitos: Chicken, Chili, 500 Coins, Chocolate Bunny, Orange y Cheese.

**No son seis recetas.** Se registran como ingredientes, moneda u objeto/recompensa. La fuente es secundaria y no ofrece una fecha de publicación individual para cada enlace; por eso el periodo se expresa como ronda recopilada, no como fecha exacta de entrega.

Fuente: https://www.aol.com/2010/03/29/restautant-city-round-up-links-to-all-6-fan-freebies/

## Evidencia comunitaria secundaria

Una guía comunitaria menciona Corn on the Cob y Roast Turkey como platos ofrecidos por Gourmet King. Se registran como reportes comunitarios, no como hechos confirmados por los anuncios oficiales consultados.

Fuente: https://restaurantcityguidestipshints.blogspot.com/2011/01/locate-gourmet-king.html

## Interpretación y límites

1. El canal de obtención no equivale a la disponibilidad general: una receta puede permanecer en el juego aunque se retire temporalmente de un pool de recompensas.
2. Un asterisco en Recipes indica oferta limitada según la wiki actual, pero no aporta fecha exacta de lanzamiento o retiro.
3. Fan Freebies no debe confundirse con Fan Freebie recipes: la evidencia encontrada en la ronda de marzo enumera regalos, no recetas.
4. 2010 Cake se registra como receta compartible, pero todavía necesita página individual o evidencia de ingredientes para completar sus slots.
5. Corn on the Cob y Roast Turkey requieren corroboración primaria adicional.
6. No se han reconstruido enlaces de reclamación `playfi.sh` ni se asume que sigan activos.

## Próximas verificaciones

1. Buscar anuncios oficiales individuales de 2010 Cake y de otras recetas del pool Gourmet King.
2. Auditar si otras recetas limitadas pasaron a Gourmet King después de su evento original.
3. Comparar las fechas de anuncio con las filas limitadas de los cuatro CSV de categorías.
4. Recién después cerrar la matriz de disponibilidad por canal y periodo; mantener separada de los requisitos de mejora de nivel 1 a 10.
