# Auditoría histórica: Food Quiz y Gourmet King

**Fecha:** 2026-11-02  
**Alcance:** Restaurant City clásico de Facebook, 2009–2012.  
**CSV:** `database/mechanics/food_quiz_gourmet_king_historical.csv`

## 1. Resumen

Food Quiz y Gourmet King son sistemas distintos de obtención de ingredientes y contenido especial.

- Food Quiz: una pregunta diaria en el buzón, respuesta de opción múltiple y recompensa individual de un ingrediente aleatorio si se responde correctamente.
- Gourmet King: NPC de aparición no cuantificada que ofrece un premio para publicar en el feed de Facebook. El descubridor no recibe la recompensa de su propia publicación; debe reclamar la de otro jugador.

## 2. Food Quiz

Gamezebo y la Wiki coinciden en los parámetros principales:
- llega una pregunta diaria al buzón;
- tres opciones de respuesta;
- diez segundos para responder;
- respuesta correcta: un ingrediente aleatorio;
- respuesta incorrecta o vencimiento: sin ingrediente.

La Wiki actual conserva dos secciones de preguntas: Restaurant Streets (73 entradas) y Restaurant City (77 entradas). No deben sumarse automáticamente: pueden representar listas/ediciones distintas y la primera no necesariamente corresponde a la misma build. La lista actual es evidencia comunitaria de preguntas preservadas, no una captura directa del banco de preguntas del servidor original.

La FAQ en español también describe una recompensa de ingrediente por respuesta correcta, pero no preserva el banco completo.

## 3. Gourmet King / Food King

### Evidencia primaria

El anuncio oficial de Playfish “Let the festivities begin!”, publicado el 1 de diciembre de 2009, confirma:
- la presencia del Gourmet King/Food King;
- que puede encontrarse en restaurantes de amigos y en la calle, incluso sentado en una mesa;
- que al hacer clic permite publicar un feed en el muro;
- que el feed puede contener ingredientes o platos exclusivos;
- que quien lo encuentra no recibe el premio de su propia publicación;
- que para obtener el premio debe reclamar la publicación compartida por un amigo.

Esto confirma el carácter social del sistema desde diciembre de 2009.

### Detalles secundarios

Gamezebo describe tres opciones aleatorias y enumera ingredientes, recetas y objetos decorativos. Entre los ejemplos que registra están Strawberry, Ice Cream, Dragon Fruit, Orange, Chocolate y Carrot; recetas Corn on the Cob y Roast Turkey; y varios objetos decorativos. Son ejemplos de una instantánea de la guía, no el catálogo completo de todas las épocas.

El archivo oficial de Playfish de septiembre de 2010 incluye Seafood Pasta Bake identificado como receta Gourmet King. Esto demuestra que el pool de recetas se amplió o cambió con el tiempo.

### Datos no resueltos

No se encontró evidencia primaria suficiente para:
- probabilidad de aparición;
- frecuencia/cooldown por jugador;
- límite diario de descubrimientos o reclamaciones;
- expiración exacta de las publicaciones;
- catálogo íntegro por fechas y versiones;
- si todas las recompensas eran siempre tres opciones en todas las builds.

Una Wiki de un reboot reciente menciona 48 horas de expiración, pero no se adopta como regla del juego original sin fuente Playfish o captura histórica.

## 4. Modelo de reconstrucción recomendado

Food Quiz:
- guardar el calendario/reset diario como parámetro de versión;
- mantener banco de preguntas con origen, edición y respuesta correcta;
- aplicar temporizador de 10 segundos solo al snapshot sustentado;
- conceder un ingrediente aleatorio solo en respuesta correcta;
- no penalizar con pérdida de inventario por respuesta incorrecta.

Gourmet King:
- separar aparición del NPC, selección de premio, publicación social y reclamación;
- el autor de la publicación no puede reclamar su propia recompensa en el flujo clásico documentado;
- guardar el premio compartido con identificador de publicación, jugador publicador, tipo de recompensa, destinatarios/reclamaciones y fecha;
- no fijar spawn rate ni expiración sin nueva evidencia;
- versionar el pool de recompensas, incluyendo recetas y objetos temporales.

## 5. Fuentes

1. Playfish Official Blog, “Let the festivities begin!”, 2010-12-01 (fecha de la publicación: 2009-12-01): https://officialrestaurantcity.wordpress.com/2009/12/01/let-the-festivities-begin/
2. Gamezebo, Restaurant City Walkthrough: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
3. Restaurant City Wiki, Daily Food Quiz: https://restaurantcity.fandom.com/wiki/Daily_Food_Quiz
4. Restaurant City Wiki, Ingredients: https://restaurantcity.fandom.com/wiki/Ingredients
5. Playfish Official Blog, September 2010 archive: https://officialrestaurantcity.wordpress.com/2010/09/
6. Restaurant City en Español, FAQ: https://es-restaurantcity.blogspot.com/p/preguntas-frecuentes-de-restaurant-city.html
7. Restaurant City Reborn Wiki, Gourmet King (used only to flag unverified 48h expiry): https://rc-reborn.uk/wiki/gourmet-king-restaurant-city
