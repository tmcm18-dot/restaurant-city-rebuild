# Restaurant City — cierre documental de la revisión de recetas (fase 1)

Fecha de corte: 2026-11-02

## Estado ejecutivo

La fase de recopilación y contraste de recetas queda **documentalmente cerrada con reservas**. No equivale a una recuperación completa de los datos originales del servidor ni a una validación binaria/XML de todas las recetas. Los datos que no se pueden demostrar se mantienen como pendientes explícitos; no se completan por inferencia.

El catálogo maestro existente conserva 77 recetas estándar transcritas de Gamezebo (19 Starter, 27 Main, 17 Dessert, 14 Drink), 61 nombres de ingredientes y 222 relaciones receta-ingrediente. Este conjunto es una selección de referencia, no el catálogo histórico total: la wiki registra además recetas limitadas, de eventos, Sunday Special, Fan Freebies, Gourmet King y Smoothie Station.

## 1. Fuentes y jerarquía

1. Cliente AS3 decompilado v0.9.143a: permite confirmar el formato lógico de recetas (categoría, nombre, coste, grupo e ingredientes), pero el repositorio inspeccionado no incluye el catálogo completo original de datos.
2. Inventario histórico comunitario fechado 29-06-2009: evidencia de una instantánea temprana con 17 starters, 22 mains, 14 desserts y 10 drinks.
3. Gamezebo Restaurant City Walkthrough: guía secundaria con el conjunto de 77 registros usado para el CSV inicial.
4. Restaurant City Wiki/Fandom: índice acumulativo de recetas de distintas épocas, con recetas permanentes y limitadas; útil para detectar variantes y contenido especial, pero no es una instantánea de una versión única.
5. Blog oficial archivado de Restaurant City: fuente primaria publicada para anuncios de eventos, ventanas de disponibilidad y nuevos platos.

## 2. Comparación de alcance por fuente

| Fuente/instantánea | Starter | Main | Dessert | Drink | Total |
|---|---:|---:|---:|---:|---:|
| Inventario comunitario 29-06-2009 | 17 | 22 | 14 | 10 | 63 |
| Gamezebo (captura de investigación) | 19 | 27 | 17 | 14 | 77 |
| CSV maestro actual | 19 | 27 | 17 | 14 | 77 |

Los totales no deben sumarse: representan instantáneas y criterios de inclusión distintos. La wiki acumulativa no se reduce a estos totales porque incluye contenido limitado y colecciones posteriores.

## 3. Contenido especial documentado

### 3.1 Eventos navideños

El anuncio oficial del 1-12-2009 documenta cuatro platos limitados disponibles hasta la medianoche del 5-1-2010:
- Latkas — Starter
- Festive Glazed Ham — Main
- Mince Pie — Dessert
- Eggnog — Drink

El anuncio indica que, una vez aprendidos antes del cierre, podían seguir mejorándose después. También anuncia Orange y Raisins como ingredientes nuevos.

### 3.2 Fan Freebies

La ficha de Level (Dish) de la wiki da Carrot Cake como ejemplo explícito de Fan Freebie distribuido mediante la página de fans. La misma ficha advierte que Carrot Cake también podía obtenerse mediante Gourmet King empezando en nivel 0; por tanto, la procedencia y el nivel inicial dependen del método de obtención. No se ha encontrado una lista primaria completa de todos los Fan Freebies.

### 3.3 Gourmet King

La documentación comunitaria confirma que Gourmet King/Food King podía proporcionar ingredientes compartibles y que algunas recompensas podían ser recetas. La ficha de Carrot Cake demuestra una receta asociada a Gourmet King. La mención de Orange Juice como posible recompensa en la guía de Gamezebo no basta para establecer su disponibilidad universal ni su receta/estado por versión. No se encontró una tabla primaria completa de recompensas.

### 3.4 Smoothie Station

La ficha de Smoothie Station enumera diez recetas y sus recompensas al dominarlas:
1. Fruit Fighters — Bowl of Fruit display y bartender 10% más rápido.
2. Very Berry Crush — mini jardín de Wheatgrass.
3. Banana Drama — dispensador normal de smoothies; los camareros pueden servirlos.
4. Tropical Thunder — decoración y +2 paciencia para clientes en la estación.
5. Just Peachy — mejora del dispensador y bartender 25% más rápido.
6. Detox Delight — más displays de Bowl of Fruit y +1 popularidad.
7. Cherry Crazy — bartender mujer y minijuego de clic.
8. Kiwi Sweetie — tercer asiento.
9. Raspberry Rumble — +2 GP por smoothie servido; marcado como ya no disponible.
10. Mango Mamba — +2 monedas por smoothie servido; marcado como ya no disponible.

La primera receta de Smoothie Station se lanzó el 28-04-2011. Joe, bartender gratuito, se ofrecía por dominar todos los platos dentro de un plazo limitado y ya no estaba disponible según la ficha consultada. La fuente disponible enumera nombres y efectos, pero no expone en el resultado consultado la lista completa de ingredientes de las diez recetas; no se inventan.

### 3.5 Sunday Specials y otras recetas limitadas

El índice acumulativo de la wiki identifica Sunday Special, Themed Meals, Fan Freebies y Gourmet King como clases separadas. La tabla también contiene numerosas recetas marcadas con asterisco como ofertas de tiempo limitado. Estas filas deben mantenerse en una tabla separada del catálogo estándar y asociarse a su fecha/ventana solo cuando exista anuncio fechado.

## 4. Ingredientes y mejoras de nivel

- Aprender una receta consume el conjunto de ingredientes indicado; volver a subirla de nivel requiere reunir nuevamente ese mismo conjunto.
- Las recetas pueden llegar hasta nivel 10. En consecuencia, una receta que usa, por ejemplo, 1 Lime, 1 Egg, 1 Milk y 1 Cream por operación requiere diez conjuntos para alcanzar el nivel 10 desde nivel 0; la ficha individual de Key Lime Pie publica explícitamente 10 de cada ingrediente para nivel 10.
- La wiki de ingredientes declara que el número necesario y la rareza cambiaban de semana a semana. También documenta 49 ingredientes originalmente y 101 al 8-4-2012. No hay que aplicar el inventario de 2012 a las builds de 2009.
- Las fuentes antiguas difieren en los puntos gourmet por servicio y las bonificaciones de subida. La guía de Gamezebo y documentación posterior no coinciden exactamente con la tabla acumulativa actual de la wiki. Esos valores quedan versionados por fuente, no fusionados.
- Las cantidades agregadas de una ficha de ingrediente (p. ej. “Number needed”) representan el total para completar el conjunto de recetas de esa ficha/versión, no la cantidad de una receta individual.

## 5. Discrepancias que deben permanecer visibles

1. Glass of Water / desbloqueo de bebidas: Gamezebo y una guía asiática antigua señalan nivel 15; la wiki acumulativa y la documentación de niveles más reciente señalan nivel 9. No se asigna un nivel universal.
2. Receta inicial Main: Gamezebo dice Margarita Pizza; wiki posterior y el servidor comunitario declaran Burger and Fries. Es probable que sea diferencia de época/build, no error que pueda corregirse sin versionar.
3. Starter inicial: Gamezebo y wiki señalan Tomato and Basil Soup; el servidor comunitario también declara Garden Salad como starter inicial. Requiere confirmar el build de origen de ese servidor.
4. Garden Soup vs Garden Salad: no fusionar solo por compartir ingredientes.
5. Lobster: la lista de Gamezebo y la wiki acumulativa presentan asociaciones distintas; la wiki posterior vincula Lobster con Soda/Bowling Alley.
6. Tuna Sushi: las listas tempranas y posteriores difieren por Wasabi.
7. Espresso: Coffee Bean singular en una fuente y Coffee Beans plural en otra.
8. Carrot Cake: Fan Freebie y Gourmet King se documentan como vías distintas con niveles iniciales distintos.
9. Orange Juice: presencia en Drinks y asociación con Gourmet King requieren verificación de versión.

## 6. Qué se considera terminado y qué no

### Cerrado a nivel documental
- Transcripción del catálogo de referencia de 77 recetas en cuatro categorías.
- Registro de 61 ingredientes derivados y 222 relaciones.
- Contraste preliminar de las cuatro categorías con la wiki acumulativa.
- Identificación de diferencias entre la instantánea de junio de 2009, Gamezebo y la wiki.
- Registro de ejemplos confirmados de contenido de evento, Fan Freebie, Gourmet King y Smoothie Station.
- Documentación de las reglas generales de aprendizaje y mejora de recetas.

### No recuperado / no verificable con los materiales públicos disponibles
- XML/BIN originales completos de todas las versiones.
- Lista completa de todos los Fan Freebies y de todas las recompensas de Gourmet King.
- Ingredientes de las diez recetas de Smoothie Station a partir de una fuente verificable accesible en esta revisión.
- Catálogo exhaustivo, con fecha y versión, de todos los Sunday Specials y todas las promociones.
- Tabla primaria completa de cantidades de cada receta por cada nivel y por cada build.
- Confirmación de cada receta frente a capturas originales del cliente o datos originales del servidor.

Estos límites no se rellenan con datos supuestos. Para resolverlos se necesitan archivos de datos originales, capturas fechadas o documentación comunitaria preservada que identifique build/fecha.

## 7. Decisión para el proyecto

Se puede pasar a la siguiente etapa de arquitectura/datos **si se conserva la trazabilidad y se trata el catálogo actual como dataset versionado y parcialmente verificado**. No se debe presentar el catálogo de 77 como “todas las recetas de Restaurant City” ni marcar todos sus registros como verificados contra datos primarios.

Los CSV maestros se mantienen sin cambios en este cierre para evitar convertir coincidencias secundarias en verdades de versión. La ampliación del catálogo especial y la recuperación de cantidades primarias quedan como trabajo de preservación/dataset posterior, no como bloqueante para diseñar el modelo de datos.

## 8. Fuentes

- Gamezebo, Restaurant City Walkthrough: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
- Restaurant City Wiki, Recipes: https://restaurantcity.fandom.com/wiki/Recipes
- Restaurant City Wiki, Level (Dish): https://restaurantcity.fandom.com/wiki/Level_%28Dish%29
- Restaurant City Wiki, Ingredients: https://restaurantcity.fandom.com/wiki/Ingredients
- Restaurant City Wiki, Smoothie Station: https://restaurantcity.fandom.com/wiki/Smoothie_Station
- Restaurant City Wiki, Key Lime Pie: https://restaurantcity.fandom.com/wiki/Key_Lime_Pie
- Blog oficial, Let the festivities begin (1-12-2009): https://officialrestaurantcity.wordpress.com/2009/12/01/let-the-festivities-begin/
- FB Game Guide, septiembre 2009: https://fbgameguide.blogspot.com/2009/09/
- Guía de ingredientes, GameYum: https://www.gameyum.com/other-food-games/66531-cooking-in-restaurant-city-where-to-get-your-ingredients/
- Guía histórica española: https://es-restaurantcity.blogspot.com/p/preguntas-frecuentes-de-restaurant-city.html
