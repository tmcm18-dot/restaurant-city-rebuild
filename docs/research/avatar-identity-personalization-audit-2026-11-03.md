# Auditoría histórica — avatar, identidad y personalización

**Fecha:** 2026-11-03  
**Alcance:** cliente clásico de Facebook (2009–2012), con comparación separada de Gourmet Edition para iOS (preview de 2011).  
**Estado:** PARCIAL. Se cerró la pasada de fuentes públicas recuperables; no se recuperó el editor ejecutable ni un inventario completo de prendas, peinados y accesorios.

## 1. Modelo de identidad

Restaurant City combina entidades visuales distintas:
1. Avatar del jugador: personaje configurable por quien juega y presente como empleado de su propio restaurante.
2. Avatar de empleado/amigo: representa a un amigo de Facebook contratado. Su apariencia puede reflejar la personalización de ese amigo; el propietario también puede aplicar uniformes.
3. Cliente: puede aparecer como avatar de amigo o NPC aleatorio. Playfish documentó además que el vestuario de clientes podía seleccionarse aleatoriamente entre disfraces asociados a objetos de cambio de vestuario colocados en el restaurante.

No se debe colapsar estas entidades ni asumir un sistema RPG de personajes independientes.

## 2. Creación y edición del avatar

El anuncio de lanzamiento de Playfish del 28-04-2009 dice que el jugador puede comprar ropa para su personaje y destaca un sombrero con forma de queso como ejemplo humorístico. También afirma que el estilo cartoon 3D permitía amplias posibilidades de personalización.
Fuente primaria: https://playfish.wordpress.com/2009/04/28/cook-up-a-storm-with-restaurant-city/

La guía Gamezebo describe que al iniciar se diseña el avatar; se eligen tono de piel y color de pelo, se selecciona atuendo, se gira el modelo para observarlo desde distintos lados y se puede tomar una foto del avatar para el álbum de Facebook. La guía indica que también se puede editar desde el menú de carpeta azul o haciendo clic directamente sobre el avatar en el restaurante.
Fuente secundaria contemporánea: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

**Límite:** no se recuperó una lista exhaustiva de rasgos faciales, tonos, peinados, categorías de prendas, accesorios, restricciones por género ni precios por artículo. No implementar un editor completo a partir de campos inventados.

## 3. Ropa del jugador y vestuario de empleados

La ropa era un sistema cosmético con varias vías:
- Compra de ropa para el avatar, documentada desde abril de 2009.
- Artículos temáticos de disponibilidad semanal o limitada: Bellboy (30-03-2010), New York (16-03-2010), Bowling/PFC/Hawaiian (10-08-2010).
- Prankster Tiki Mask, presentada como ropa compartible mediante Gourmet King.
- RC Polo Shirt: noticia contemporánea del 03-06-2010 informa precio de 2.300 monedas y alternativa gratuita por iniciar y completar un turno.

Fuentes:
- https://officialrestaurantcity.wordpress.com/2010/03/30/do-you-need-an-eggsplanation/
- https://officialrestaurantcity.wordpress.com/2010/03/16/new-york-new-york/
- https://officialrestaurantcity.wordpress.com/tag/bowling/
- https://ca.sports.yahoo.com/news/2010-06-03-restaurant-city-celebrates-new-hours-with-a-limited-edition-rc-p.html

### Uniforme vs. vestuario propio

La Wiki comunitaria describe un control Uniform dentro de Employee Info. Se accede haciendo clic en el empleado/avatar o en su nameplate; cambiar el uniforme cuesta monedas. La misma página señala vestuario predeterminado distinto para empleados masculinos y femeninos y que, si el amigo contratado también juega, puede verse su ropa personalizada.
Fuente comunitaria: https://restaurantcity.fandom.com/wiki/Employee

No se recuperó un post oficial que describa el panel Uniform completo ni una matriz de compatibilidad de prendas. Los detalles permanecen como evidencia comunitaria.

## 4. Avatar como empleado y separación entre rol y apariencia

Gamezebo indica que el avatar del jugador es el primer empleado contratado y que se le asigna un trabajo (por ejemplo, Chef) desde el menú de empleado.
Fuente: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

**Regla de reconstrucción:** el rol laboral debe modelarse como dato funcional separado del outfit. No atribuir bonificaciones de cocina, servicio o limpieza a una prenda salvo evidencia explícita.

## 5. Clientes y disfraces

El post oficial del 30-03-2010 documenta que la ropa de los clientes pasó a seleccionarse aleatoriamente entre los disfraces procedentes de objetos de cambio de vestuario colocados en el restaurante.
Fuente primaria: https://officialrestaurantcity.wordpress.com/2010/03/30/do-you-need-an-eggsplanation/

La Wiki comunitaria indica que los clientes pueden ser avatares de amigos (incluyendo ropa personalizada si el amigo juega) o NPC escogidos y vestidos aleatoriamente.
Fuente comunitaria: https://restaurantcity.fandom.com/wiki/Customers

La regla oficial confirma el vínculo entre objetos de vestuario y apariencia de clientes, pero no identifica todos esos objetos ni el algoritmo de selección.

## 6. Fotografías y presencia social

Gamezebo documenta tres acciones diferentes: cámara junto al editor de avatar, cámara del restaurante y cámara desde la escena exterior/calle. La guía también distingue captura de habitación completa y captura del viewport/zoom actual, caption, destino en Facebook Profile y álbum Restaurant City Images, y administración posterior (editar, borrar y reordenar).

Playfish anunció el lanzamiento de la función fotográfica el 29-06-2009 y explicó que servía para mostrar el diseño del restaurante a los amigos. El 30-03-2010 anunció que las fotos compartidas en el álbum serían mayores que 720×720 píxeles; el post no da la nueva resolución.

La investigación específica y los IDs PH-001–PH-013 están en [photo-capture-social-album-audit-2026-11-03.md](photo-capture-social-album-audit-2026-11-03.md) y [photo_capture_historical.csv](../../database/media/photo_capture_historical.csv). La casilla visual “Add caption link” queda sin semántica asignada. Gourmet Edition iOS permanece desconocido para este flujo.

Fuentes: https://officialrestaurantcity.wordpress.com/2009/06/29/say-cheese-in-restaurant-city/ ; https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/ ; https://officialrestaurantcity.wordpress.com/2010/03/30/do-you-need-an-eggsplanation/

Estas funciones conectan identidad visual y difusión social. No prueban que existiera un perfil interno con biografía, estadísticas públicas o página de personaje separada.

## 7. Diferencia de plataforma: Gourmet Edition iOS

Una reseña/preview contemporánea del 25-08-2011 sobre Gourmet Edition para iPhone/iPad observó pocas plantillas de avatar y ausencia de un editor completo. También describe a Shelly como avatar propio y a otros trabajadores como personajes controlados por computadora.
Fuente: https://sports.yahoo.com/2011-08-25-restaurant-city-gourmet-edition-ios-preview.html

Es evidencia de la versión revisada, no prueba de que todas las actualizaciones iOS conservaran esa limitación. No mezclar las plantillas iOS con el editor del cliente Facebook.

## 8. Estado de evidencia

El CSV database/identity/avatar_personalization_historical.csv contiene 22 registros con URL, tipo de fuente, alcance temporal y estado.

- **Confirmado por fuente primaria:** ropa para el avatar desde el lanzamiento; prendas de campañas Bellboy/New York/Bowling; Tiki Mask como recompensa Gourmet King; selección aleatoria de disfraces para clientes a partir de objetos de vestuario; actualización del tamaño de fotos sociales.
- **Corroborado por fuentes contemporáneas/secundarias:** controles de creación del avatar, selección de piel/cabello/ropa, rotación de vista, capturas para álbum, cámara de restaurante, RC Polo Shirt y limitación observada en iOS.
- **Comunitario/provisional:** vestuario predeterminado por género, panel Uniform, clientes que pueden ser avatares de amigos o NPC y desbloqueos de ropa por nivel.
- **No recuperado:** catálogo completo de ropa/peinados/accesorios, precios de todos los artículos, fechas de introducción de cada control, reglas exactas de uniformes, editor facial, guardado/serialización del avatar, límites de personalización y evolución por build.

## 9. Consecuencias para la reconstrucción

No implementar todavía una réplica exacta del editor. Mantener separados:
- player_avatar y sus atributos cosméticos;
- avatar_wardrobe_item y su disponibilidad/ventana de tienda;
- employee_avatar asociado a amigo o jugador;
- employee_uniform como override del atuendo;
- employee_role como dato funcional independiente;
- customer_appearance_source (amigo, NPC o pool de disfraces);
- restaurant_photo y avatar_photo como capturas sociales distintas.

Estos son nombres de modelado moderno, no nombres de tablas originales de Playfish. Los campos, capas gráficas, pivotes, IDs internos y formato de assets siguen sin evidencia.

## 10. Cierre

La pasada de fuentes públicas recuperables para avatar, identidad y personalización queda cerrada. El ciclo global queda **PARCIAL** porque no hay dump ejecutable de una build tardía, catálogo completo de prendas ni capturas comparables de cada versión. No se declara completo el sistema histórico.
