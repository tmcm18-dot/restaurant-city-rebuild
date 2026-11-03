# Auditoría histórica — comunicación interna, correo y notificaciones

**Fecha de investigación:** 2026-11-03  
**Alcance:** cliente clásico de Facebook, 2009–2012; correo interno, mensajes entre jugadores, newsletters, regalos y superficies externas.  
**Estado:** PARCIAL. Se cerró la pasada de fuentes públicas recuperables. No se recuperó el cliente ejecutable, el archivo original de emails ni el catálogo completo de ventanas/avisos.

## 1. Distinción fundamental de canales

La documentación identifica canales separados:

1. **Buzón interno del juego:** correo de vecinos, solicitudes de intercambio, quiz diario y newsletter interna.
2. **Newsletter por email de Playfish:** mensaje semanal enviado a la dirección registrada en la cuenta Playfish. Se usó para entregar información de eventos, ingredientes del Sunday Special y regalos.
3. **Facebook:** Facebook Home/Requests, feed y publicaciones compartidas. Son superficies externas al buzón interno.
4. **Blog y foro oficiales:** comunicación pública de actualizaciones, FAQs y eventos. No son elementos del buzón.

No unificar todos estos canales en una única tabla de mensajes sin conservar el tipo de origen y la superficie de entrega.

## 2. Buzón interno

Gamezebo describe dos accesos: icono de sobre en el lateral derecho y buzón rojo colocado dentro del restaurante. El sobre muestra un contador de mensajes no leídos. Los elementos se abren para leer y, cuando corresponde, responder. La guía enumera cuatro clases: quiz diario, mensajes de vecinos, solicitudes de intercambio y newsletter.

Fuente: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

La misma guía indica que el jugador no puede enviar mensajes ni responderlos en modo de pantalla completa; debe volver al modo ventana. Esto es una limitación de la interfaz de mensajería documentada, no evidencia de que el buzón no pueda abrirse en fullscreen.

## 3. Mensajes entre jugadores

Se podía enviar un mensaje desde el restaurante de un vecino mediante el control Leave a Message; la otra vía era responder a un mensaje recibido. El texto se asociaba a la relación entre vecinos y el buzón funcionaba como canal de comunicación interno.

Una investigación académica publicada en 2015, basada en observación netnográfica durante el ciclo de vida del juego, informa que jugadores nuevos usaban el correo interno para pedir consejo a jugadores experimentados. Esta fuente respalda el uso social real del buzón, no un protocolo técnico ni una clase adicional de mensaje.

Fuentes:
- https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
- https://doi.org/10.1177/1555412015595924

## 4. Solicitudes de intercambio y avisos

Las solicitudes de intercambio llegaban al buzón. En intercambios de valor desigual, Gamezebo describe un flujo de aprobación segura:
- el destinatario revisa y aprueba o rechaza;
- si aprueba, el solicitante recibe una notificación en el buzón;
- si rechaza, la guía afirma que el solicitante no recibe notificación.

No crear una notificación de rechazo simétrica sin nueva evidencia.

Fuente: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

## 5. Newsletter interna: The Restaurant City Times

Gamezebo identifica una newsletter semanal denominada **The Restaurant City Times**, dirigida a todos los jugadores, con recordatorios de artículos especiales y cambios del juego. La guía dice que aparece al abrir el juego por primera vez en el día y se puede volver a consultar desde el buzón.

Playfish anunció el 02-02-2010 que las newsletters habían recibido un rediseño visual y pidió comentarios a los jugadores.

Fuentes:
- https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
- https://officialrestaurantcity.wordpress.com/2010/02/02/it%C2%B4s-the-year-of-the-tiger/

La fuente no demuestra si todos los avisos de actualización eran obligatorios, si se podían descartar permanentemente ni si existía una preferencia para desactivar la apertura diaria.

## 6. Newsletter externa por email

Debe distinguirse de The Restaurant City Times dentro del buzón. Las publicaciones oficiales de 2011 hablan de una **weekly email newsletter** y recomiendan comprobar la dirección configurada en playfish.com/accounts.

Usos documentados:
- 09-02-2011: Heart Candy gratis para iniciar el desafío de San Valentín.
- 29-03-2011: informar los ingredientes del Sunday Special de 24 horas GMT.
- 28-04-2011: recordar que el email semanal proporcionaba ingredientes necesarios para Bean and Mushroom Noodles, Sunday Special.

Fuentes:
- https://officialrestaurantcity.wordpress.com/2011/02/15/
- https://officialrestaurantcity.wordpress.com/2011/02/09/its-a-fairytale-romance/
- https://officialrestaurantcity.wordpress.com/2011/03/29/time-flies-when-youre-having-fun/
- https://officialrestaurantcity.wordpress.com/author/chorna/

No se recuperaron emails originales, asunto/cuerpo completos, HTML, headers, calendario íntegro, segmentación de destinatarios ni mecanismo de baja. No inferir que el newsletter externo y el interno compartían contenido o frecuencia.

## 7. Regalos: transición de Facebook Requests al buzón

La cobertura contemporánea de Yahoo del 10-10-2009 describe el sistema inicial de food gifts: seleccionar un alimento y cuatro amigos, con aceptación desde superficies de Facebook. Es una instantánea inicial; Gamezebo posteriormente documenta hasta veinte destinatarios cada 24 horas, por lo que los límites deben versionarse.

Fuente:
https://ca.sports.yahoo.com/news/2009-10-10-restaurant-city-update-gift-food-to-friends.html

Una copia archivada de un anuncio atribuido al equipo de Restaurant City, fechado el 11-08-2010, documenta la aceptación de regalos dentro del propio juego:
- el mismo regalo podía aparecer tanto en Facebook Requests como en la lista interna;
- solo podía reclamarse una vez;
- aceptar desde Facebook lo quitaba de la lista interna;
- aceptar dentro del juego no quitaba el request de Facebook, aunque ya no se podía reclamar desde allí;
- al aceptar dentro del juego, el objeto se agregaba directamente al inventario;
- no se enviaba un mail interno confirmando esa aceptación.

Copia archivada:
https://rcbofbfb.blogspot.com/

El enlace original del blog blog.restaurantcitygame.com actualmente falla al abrirse. Por eso se etiqueta como copia preservada atribuida al equipo, corroborada pero no equivalente a una captura de la fuente primaria activa.

## 8. Notificaciones y ventanas emergentes: qué está probado y qué no

Probado:
- contador numérico de mensajes no leídos en el sobre;
- newsletter interna presentada al primer inicio diario según Gamezebo;
- avisos de aprobación de secure trade;
- regalos visibles en buzón o Facebook Home;
- invitaciones y posts compartidos mediante Facebook/feed;
- visitantes y eventos especiales que se activaban al hacer clic en NPCs o controles específicos, documentados en otros expedientes.

No recuperado:
- un centro general de notificaciones configurable;
- notificaciones push del navegador o móvil para el cliente Facebook;
- historial persistente de pop-ups cerrados;
- reglas de prioridad, expiración o agrupamiento de avisos;
- sonidos/animaciones específicos para cada tipo de mensaje;
- contador separado por categoría;
- preferencias de desactivación de newsletter/avisos;
- plantillas y payloads completos de mensajes.

No convertir la palabra notification de la documentación de un secure trade en evidencia de un sistema moderno de push notifications.

## 9. Inventario de datos

El CSV database/communication/communication_mail_notifications_historical.csv contiene 23 registros con canal, clave funcional, emisor/origen, superficie de entrega, forma de acceso, resultado, fecha/build, clase de fuente, URL, estado de verificación y notas.

Los sistemas ya registrados en otros expedientes (quiz, mecánica social, regalos, feed, challenges) se referencian aquí solo en su dimensión comunicacional; no se duplican las reglas completas.

## 10. Implicancias para reconstrucción

Propuesta moderna de dominio, no esquema original Playfish:
- mailbox_entries con tipo, emisor, estado leído y timestamps;
- player_messages para mensajes jugador-jugador;
- trade_request_notifications vinculadas a estado de intercambio;
- in_game_newsletters para The Restaurant City Times;
- external_email_campaigns y email_delivery_events para newsletter externa;
- gift_claim_surfaces para deduplicación entre Facebook Requests y juego;
- announcement_surfaces para avisos de evento/actualización;
- message_read_receipts solo si el comportamiento histórico requiere estados de lectura.

El modelo debe mantener separado el mensaje, la notificación y la acción de dominio. Por ejemplo, aceptar un regalo en agosto de 2010 actualizaba inventario directamente y no creaba un correo de confirmación.

No usar las tablas ni nombres de este apartado como afirmación de que Playfish implementó un servicio de correo o protocolo específico.

## 11. Cierre

La pasada de fuentes públicas recuperables está cerrada. El ciclo sigue **PARCIAL** por falta de emails originales, capturas completas de cada versión, código/cliente ejecutable y especificación de notificaciones/ventanas emergentes. Se conserva la diferencia entre canales internos, email externo y Facebook.
