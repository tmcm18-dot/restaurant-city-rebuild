# Eventos, promociones y contenido temporal

**Fecha:** 2026-11-03  
**Estado:** parcial. 37 registros, respaldados principalmente por anuncios oficiales de Playfish. No es un calendario exhaustivo de 2009–2012.

Datos estructurados: `database/events/events_promotions_historical.csv`.

## Reglas históricas relevantes

### Recetas temporales
- 19 nov. 2009: Corn on the Cob y Apple Pie debían aprenderse al menos a nivel 1 antes del 1 dic. Las aprendidas podían mejorarse después; las no aprendidas desaparecían del menú. Fuente: https://officialrestaurantcity.wordpress.com/2009/11/19/limited-dishes/
- 8 dic. 2009: Reindeer's Favourite, Gingerbread House y Festive Pudding vencían el 5 ene. 2010. Festive Stove (+10% cocina) y Festive Fridge (+10% servicio de bebidas) disponibles hasta 4 ene. Fuente: https://officialrestaurantcity.wordpress.com/2009/12/08/a-reindeers-favourite/
- 22 dic. 2009: Santa's Hat of Treats, Snowman y Gingerbread Milkshake vencían el 5 ene. 2010. Gingerbread Milkshake se describe como opción para clientes sedientos, aunque el pie de imagen dice dessert; ambigüedad conservada. Fuente: https://officialrestaurantcity.wordpress.com/2009/12/22/it%C2%B4s-an-icy-world/
- 30 mar. 2010: Hot Cross Buns, Easter Lamb with Herbs y Hot Easter Chocolate debían aprenderse antes del 26 abr. Cute Chocolate Egg también vencía ese día y requería ingredientes distribuidos como regalos gratuitos. Fuentes: https://officialrestaurantcity.wordpress.com/2010/03/30/do-you-need-an-eggsplanation/ y https://officialrestaurantcity.wordpress.com/2010/03/23/lets-go-to-outer-space/

**Implicación:** separar ventana de adquisición, fecha límite de aprendizaje y persistencia del desbloqueo. Vencimiento no equivale a borrar una receta ya aprendida.

### Colecciones y recompensas
- Easter Hunt 2010: el flujo inicial daba 500 monedas por huevo reclamado y agradecimiento publicado. El 30 mar. se modificó para dar un huevo coleccionable al descubridor; se documentan ocho variantes. No fusionar los dos flujos.
- Halloween Mystery Boxes 2010: disponibles 26 oct.–16 nov. Seis figuras por serie desbloqueaban una estufa; completar tres series daba Trick or Treat Monster House (1.000 monedas cada 4 h y +3 popularidad máxima). Fuente: https://officialrestaurantcity.wordpress.com/tag/trick-or-treat/
- Good Spirits (4–9 nov. 2010): nivel 10+, cinco amigos seleccionados por 24 h, un envío diario por amigo, reinicio 12 GMT, +1 punto por amigo y máximo de dos cajas reclamables por amigo al día. Fuente: https://officialrestaurantcity.wordpress.com/category/special-features/
- San Valentín 2011: Heart Candies, etapas bronce/plata/oro y Strawberry Romance; newsletter daba una Heart Candy inicial. Umbrales y fecha de cierre desconocidos. Fuente: https://officialrestaurantcity.wordpress.com/tag/valentine/
- Año Nuevo chino 2011: cuatro recetas desbloqueaban cuatro réplicas; dominar las cuatro daba Exquisite Bridge Centerpiece (+3 popularidad máxima). El anuncio advierte que un stove fue retirado antes del build. Fuente: https://officialrestaurantcity.wordpress.com/2011/02/

### Desafíos y campañas
- Pets Café Week (13 abr. 2011): Paw Tokens, recompensas de mascotas, arcade, desafíos y Pomegranate Juice como Sunday Special de 24 h. Fuente: https://officialrestaurantcity.wordpress.com/category/weekly-updates/
- Halloween 2011: Bleu Vampire Steak regresó por una semana; dominarla transformaba clientes en murciélagos. Black Forest Cake estaba ligada a la fan page; murales se obtenían por desafíos. Fuente: https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/
- Dinner At Midnight y Restaurant of the Year fueron concursos externos de diseño con premios en Cooking Cash o merchandising; no son misiones internas.
- Sunday Special era un formato de receta disponible 24 horas GMT, independiente de la actualización semanal.
- El 1 may. 2012 se anunció el retiro para el 29 jun. y una promoción cruzada con The Sims Social: regalo de 1.000 Simoleons y conversión de Cooking Cash para jugadores elegibles. Fuente: https://officialrestaurantcity.wordpress.com/

## Taxonomía para implementación
- `limited_recipe`: debe aprenderse antes de fecha.
- `limited_shop_item`: compra durante ventana.
- `collection`: reunir piezas para desbloquear premio.
- `challenge_reward`: completar etapas/tareas.
- `social_feature`: acciones entre amigos, publicaciones y reclamaciones.
- `external_competition`: concurso en foro, fan page o My Playfish.
- `cross_promotion`: recompensa o conversión en otro juego.
- `weekly_theme`: actualización temática que combina distintos contenidos.

## Limitaciones
En varios posts no hay fecha de cierre exacta. No se recuperaron umbrales de Heart Candies, premios completos de Easter 2012 ni catálogo exhaustivo de Sunday Specials. Fecha de publicación no siempre equivale a disponibilidad. Cobertura de Navidad, Halloween, Pascua y San Valentín 2009–2012 incompleta.

## Próxima ampliación
Revisar archivos mensuales y etiquetas oficiales para San Patricio, Halloween 2009/2011, Navidad 2010/2011, Año Nuevo, promociones newsletter/fan page y Sunday Specials. Cruzar cada registro con recetas y objetos existentes para evitar duplicados.


## Ampliación por archivos mensuales y etiquetas oficiales (2026-11-03)

Se agregaron 14 registros nuevos al CSV tras revisar el archivo por mes y las categorías/etiquetas del blog oficial. Se comprobó la identidad por ID antes de anexarlos; no se reemplazaron ni duplicaron los 23 registros previos.

### Hallazgos incorporados

- **Noviembre–diciembre 2010:** Candy Factory week (ventanas diferenciadas para Candy Maker, Bubble Gum Stove y Shrink Ray TV); Christmas Toyshop week con Arcadion, Cooktommus Prime Stove y Megashake Kitchen Tyrant; Winter Wonderland/Karaoke Bar. El archivo oficial permite distinguir artículos con fechas de expiración concretas de artículos que solo aparecen en una actualización semanal.
- **Enero–marzo 2011:** desafío de Lt Sugar Cane para recuperar azúcar y obtener un Gazebo; semana temática de Irlanda dentro del Euro Trip (no etiquetada por Playfish como evento de St Patrick); aniversario de dos años con recogida de cake gratuita; campaña Garden of Hope para ayuda a Japón; tokens de Amsterdam y artículos exclusivos de Euro Mystery Box.
- **Septiembre–noviembre 2011:** Recipe Madness incluyó recompensas de dominio y objetos antiguos que regresaban a la boutique por un día; Spicy Quest documenta un Sunday Special de 24 horas y el Weapon Merchant como recompensa de desafío.
- **Diciembre 2011:** Swiss Holiday Getaway y Countdown to 2012; este último remite a regalos gratuitos de la fan page, sin enumerarlos.
- **Sunday Specials con nombre:** Pomegranate Juice, First Class Meal y Bean and Mushroom Noodles. Para First Class Meal y Bean and Mushroom Noodles, la fecha concreta de domingo se deriva del calendario de la semana anunciada; queda marcada como fecha calculada, no como timestamp explícito del post.

### Fuentes oficiales adicionales

- Archivo/tag general del blog, con Candy Factory, Toyshop, Winter Wonderland y Good Spirits: https://officialrestaurantcity.wordpress.com/tag/restaurant-city-blog/
- Weekly Updates, con Ireland, Pets Café y First Class Meal: https://officialrestaurantcity.wordpress.com/category/weekly-updates/
- Celebrate with Maggie (15 mar. 2011): https://officialrestaurantcity.wordpress.com/2011/03/15/celebrate-with-maggie/
- Archivo de diciembre 2011: https://officialrestaurantcity.wordpress.com/2011/12/
- Autor archive, septiembre–noviembre 2011: https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/ y https://officialrestaurantcity.wordpress.com/author/dbolland/page/3/
- Smoothie Station y Bean and Mushroom Noodles: https://officialrestaurantcity.wordpress.com/author/chorna/
- Archivo de febrero 2011, con China New Year y San Valentín: https://officialrestaurantcity.wordpress.com/2011/02/

### Criterios de deduplicación y precisión

- Los 14 registros se añadieron con IDs nuevos y se contrastaron contra el CSV existente.
- La semana de Irlanda no se renombra como St Patrick: el post la describe como parada del Euro Trip y no menciona esa festividad.
- Swiss Holiday Getaway no se asume como Navidad; se registra como tema invernal suizo.
- Los Sunday Specials se registran por receta concreta, además del registro genérico del formato de 24 horas.
- Las fechas inferidas por calendario se identifican explícitamente en notas.
- Los catálogos visuales no transcritos por completo no se convierten en listas inventadas.

### Cobertura todavía pendiente

No se encontró evidencia oficial suficiente en esta pasada para afirmar una campaña independiente de St Patrick, ni para cerrar el inventario de Navidad 2010/2011, todas las recetas Sunday Special, ni los contenidos completos de cada actualización semanal. El CSV sigue siendo una recopilación parcial, no un catálogo completo.
