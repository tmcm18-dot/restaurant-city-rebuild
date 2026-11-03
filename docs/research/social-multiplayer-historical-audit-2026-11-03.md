# Auditoría histórica — sistema social y multijugador

**Fecha:** 2026-11-03. **Alcance:** cliente clásico de Facebook (2009–2012) y apéndice separado de Gourmet Edition iOS (2011). **Estado:** PARCIAL; pasada de fuentes públicas recuperables completada.

## Modelo social
El cliente Facebook integraba la lista de amigos en la plantilla de empleados, vecindario, visitas, ayuda, intercambio de ingredientes, regalos y feed. EA describió en 2011 que los jugadores empleaban amigos como chefs/camareros y visitaban restaurantes de amigos para intercambiar ingredientes.

Fuentes principales: https://news.ea.com/press-releases/press-releases-details/2011/EA-Launches-Procter-and-Gambles-First-Social-Gaming-Campaign-in-Playfish-Social-Game-Restaurant-City/default.aspx ; https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

## Amigos, empleados y vecindario
- Gamezebo confirma empleados seleccionados de la lista de amigos.
- El jugador visitaba restaurantes desde la calle/lista de vecinos.
- Primera visita a vecino nuevo: ingrediente aleatorio. Playfish añadió el marcador New! el 2-03-2010 para identificar a quienes no se habían visitado.
- La historia publicada por Playfish el 7-02-2010 describe ayuda mutua, visitas, riego, limpieza, intercambio y regalos entre vecinos; es una historia de usuario, no una especificación de motor.

Fuentes: https://officialrestaurantcity.wordpress.com/2010/03/02/rock-on/ ; https://officialrestaurantcity.wordpress.com/2010/02/07/random-thoughts-from-random-street/

## Ayuda entre vecinos
- Playfish anunció el 6-11-2009 visitas para ayudar con hongos, zorrillos, limpieza, incendios, fugas, animales y riego; confirmó recompensa en monedas sin publicar una tabla.
- La Wiki comunitaria reporta cooldown de 24 h por vecino y una tabla de monedas/GP escalonada según número de vecinos ayudados. Se mantiene provisional; no se eleva a confirmado.
- La economía ya contiene los importes reportados para ayuda y visita. No se duplican en el CSV social.

Fuente primaria: https://officialrestaurantcity.wordpress.com/2009/11/06/earn-more-coins-in-restaurant-city/ ; fuente comunitaria: https://restaurantcity.fandom.com/wiki/Friends

## Intercambios y solicitudes
- Gamezebo describe trades uno-a-uno con valoración por estrellas 1–5. Los ingredientes bloqueados no se ofrecen.
- Trades equivalentes podían ejecutarse directamente; trades desiguales pasaban a secure trade con aprobación del receptor y aviso por mailbox al aprobar.
- El jugador podía solicitar un ingrediente por Facebook Live Feed; no garantizaba respuesta y otro vecino podía iniciar un secure trade.
- Trade, solicitud, regalo de comida, regalo de objeto y compartir un premio de Gourmet King son flujos distintos.

Fuente: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

## Regalos
Se distinguen: (1) regalo gratuito de comida/energía, (2) regalo de objeto comprado, (3) ingredientes solicitados/recibidos y (4) publicación de premio Gourmet King. Gamezebo informa hasta 20 vecinos cada 24 h para el regalo de comida en su snapshot, con cuatro opciones; Yahoo documenta el lanzamiento de octubre de 2009 para cuatro amigos. No se mezclan esos límites como si fueran contemporáneos.

Fuentes: https://ca.sports.yahoo.com/news/2009-10-10-restaurant-city-update-gift-food-to-friends.html ; https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/ ; https://officialrestaurantcity.wordpress.com/2009/12/01/let-the-festivities-begin/

## Feed, mensajes, fotos y foros
- El feed podía compartir hitos de nivel, awards y primeras acciones; era opcional.
- Se podían dejar mensajes en el restaurante vecino.
- Playfish anunció el 29-06-2009 la publicación de fotos del restaurante en Facebook; Gamezebo detalla Full Room/Current Screen, captions y el álbum Restaurant City Images. La auditoría específica está en [photo-capture-social-album-audit-2026-11-03.md](photo-capture-social-album-audit-2026-11-03.md).
- Los foros Playfish y la fan page complementaban el juego, pero no son funciones internas por defecto.

Fuente: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/ ; https://officialrestaurantcity.wordpress.com/category/user-generated-content/

## Calles públicas y rating
- Random Street permitía visitar jugadores fuera de la lista de amigos.
- Rating Guide era opt-in y permitía puntuar restaurantes de 1 a 5 estrellas.
- Gourmet Street mostraba restaurantes de alta clasificación; no otorgaba bonus de primera visita ni monedas de visita del vecindario.
- No se recuperaron algoritmo de agregación, período ni límites de votos.

Fuente: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

## Eventos sociales temporales
**Good Spirits (4–9 nov. 2010):** nivel 10+, cinco amigos seleccionados por 24 h, un post por amigo al día, +1 spirit point por amigo ayudado, reset a las 12 GMT y hasta dos Mystery Boxes reclamables por amigo al día desde los muros. Fue una promoción limitada, no el límite general de regalos.

Fuente: https://officialrestaurantcity.wordpress.com/2010/11/04/thats-the-spirit/

**Bounty (30 jun. 2011):** Like de la página daba Bounty Tower (+5 popularidad); limpiar cinco derrames daba el rollo de papel capaz de limpiar todo el restaurante con un clic; usarlo para limpiar el restaurante cinco veces daba un Bounty Janitor 30% más rápido. Campaña de marca, no API general.

Fuente: https://news.ea.com/press-releases/press-releases-details/2011/EA-Launches-Procter-and-Gambles-First-Social-Gaming-Campaign-in-Playfish-Social-Game-Restaurant-City/default.aspx

## Gourmet Edition iOS — versión separada
Un preview de Yahoo de agosto de 2011 describe Community Menu con visitas a usuarios nombrados y no nombrados sin amistad Facebook; para intercambiar o enviar regalos sí se exigía ser amigo de Facebook; hasta cinco ingredientes podían ofrecerse en trade. No trasladar estas reglas al cliente Facebook clásico ni asumir progreso compartido.

Fuente: https://sports.yahoo.com/2011-08-25-restaurant-city-gourmet-edition-ios-preview.html

## Discrepancias y límites
- La tabla de monedas por visita está en el archivo económico y no equivale a la recompensa por resolver catástrofes.
- Los importes y cooldowns de ayuda a vecinos proceden de Wiki, no de una tabla primaria recuperada.
- El límite de 20 regalos diarios es un snapshot secundario; el anuncio inicial de 2009 habla de cuatro destinatarios.
- No se recuperó límite máximo de amigos/vecinos, algoritmo de ranking, reglas de random street, protocolo de red ni modelo original de persistencia.
- Privacidad, bloqueo, seguimiento, chat en tiempo real, invitaciones con estados y matchmaking del schema moderno son propuestas de reconstrucción, no hechos históricos confirmados.

## Resultado
- CSV: 27 registros, 13 columnas.
- Se separan funciones del cliente Facebook de la edición móvil.
- No se duplican recompensas ya registradas en economy_gp_offline_historical.csv.
- No se modificó phase-2-social-systems.sql: permanece como diseño técnico flexible.

## Pendientes globales
1. Recuperar FAQs del foro sobre límites, regalos, neighbor caps y secure trades.
2. Capturas fechadas de interfaz social y Rating Guide por build.
3. Verificar por build la progresión de 4 a 20 destinatarios.
4. Fuente primaria para tabla de ayuda a catástrofes, cooldowns y GP.
5. Límites de amigos/vecinos, ranking y random street.
6. Diferencias completas entre cliente Facebook y Gourmet Edition iOS.