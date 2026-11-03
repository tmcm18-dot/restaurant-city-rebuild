# Inventario preliminar de mecánicas

Este inventario reúne sistemas reportados en fuentes secundarias y comunitarias. Cada mecánica debe vincularse a una versión y evidencia antes de convertirse en requisito definitivo.

| Sistema | Elementos a investigar | Estado |
|---|---|---|
| Economía | monedas, ingresos, gastos, precios y recompensas | Parcial: fuentes por plato, visitas, basura, árboles, arcades y objetos registradas; fórmula total de ingresos offline pendiente |
| Gourmet Points | obtención, progresión y desbloqueos | Parcial: GP por platos, mejoras, visitas y ayuda documentados; tablas por versión disputadas |
| Approval Rating | cálculo, variaciones y efectos | Parcial: deltas +/−0,01 y +/−0,1 en conflicto; popularidad y eficiencia separadas; baños/arcades pendientes |
| Empleados | chef, waiter, janitor, bartender; contratación y asignación | Parcial: contratación, roles principales y cambio de energía 2010 documentados; bartender y parámetros por build pendientes |
| Energía/turnos | disponibilidad, pausas y recuperación | Parcial: sistema antiguo y eliminación oficial del descanso el 2010-05-31 documentados; tasa 3x/5x y turnos posteriores pendientes |
| Menú | selección de platos y capacidad de servicio | Parcial: flujo de servicio y abandono documentados; capacidad derivada de empleados no normativa |
| Cocina | tiempos, colas, preparación y calidad | Parcial: mediciones comunitarias 2009 registradas; parámetros de build y límites reales pendientes |
| Recetas | ingredientes, niveles de mejora, prerequisitos, dominio y cookbooks | Parcial: 21 páginas individuales aportan requisitos de nivel 10; Playfish confirma boosts de Cookbooks y recompensas; GP por servicio/mejora en Gamezebo y Wiki difieren; niveles 2–9 y magnitudes por receta pendientes |
| Mercado | compra e intercambio de ingredientes | Parcial: tres ingredientes diarios y rangos de precios divergentes; intercambio 1:1 y regalos separados |
| Regalos/vecinos | visitas, interacciones y límites | Parcial: visitas, ayuda a catástrofes, primera visita con ingrediente, intercambio, regalos, solicitudes y cajas documentados; límites/versiones pendientes |
| Jardín | parcelas, cultivo, cosecha e ingredientes | Parcial: 9 parcelas por niveles, semilla de 2.000 monedas, 48 horas regadas, sequía pausa crecimiento y cosecha aleatoria; riego por clic y pools por versión pendientes |
| Food Quiz | preguntas, respuestas y recompensas | Parcial: CSV e informe creados; pregunta diaria, 3 opciones, 10 segundos y 1 ingrediente por acierto; banco comunitario no equivale a dump histórico. |
| Gourmet King | aparición, selección de premio y publicación social | Parcial: anuncio oficial del 2009-12-01 confirma publicación compartida y que el descubridor no reclama su propio post; frecuencia y expiración pendientes. |
| Decoración | colocación, rotación, espacio y efectos | Parcial: editor drag-and-drop, superficies, tres layouts guardados y stackability selectiva documentados; huellas, rotación general y colisiones por objeto pendientes |
| Construcción y distribución | dimensiones interiores, ampliaciones exteriores, pisos, paredes, puertas, colocación, caminos, rotación y layouts | Parcial: fuentes oficiales/guías y tablas de dimensiones/expansiones estructuradas; progresiones en conflicto y geometría exacta pendiente |
| Premios | logros, hitos y recompensas | Parcial: 10 familias de awards con tres tiers transcritas desde Wiki; desafíos oficiales 2011 y concursos 2010–2011 documentados; catálogo total, fechas de introducción y build exacta pendientes |
| Eventos | contenido temporal y campañas | Parcial: 141 registros; pasadas del blog oficial y fuentes externas recuperables completadas; ciclo externo cerrado por agotamiento de fuentes públicas; faltan newsletters originales, FAQs de foros no recuperables e imágenes no transcritas |
| Arcade | minijuegos y recompensas | Parcial: 1 moneda por uso en anuncio 2009; acumulación temporizada offline desde 2010; ingresos de objetos clasificados por evidencia |
| Ganancias offline | acumulación, límites y cálculo | Parcial: Playfish anunció tope de hasta 7.000 monedas en febrero 2010 y máquinas offline en mayo 2010; fórmula posterior pendiente |
| Audio, música e interfaz | sonidos, música ambiental, reproductor, pistas, calidad gráfica, pantalla completa y guardado | Parcial: Gamezebo documenta toggles separados de sonido/música, calidad, fullscreen/ventana y Save; cuatro pistas de pago a 4.000 monedas y reproducción de una pista activa; Playfish confirma cambios UI en enero de 2010 y Music Note sin sonido/DJ Stove +5% en marzo; assets y semántica de guardado pendientes |
| Cámara/álbum | captura y publicación social | Provisional |

## Preguntas técnicas por sistema

- ¿Qué estado se guarda en servidor y qué estado se calcula en cliente?
- ¿Qué límites existen por sesión, jugador o día?
- ¿Qué reglas cambian entre 2009, 2010, 2011 y 2012?
- ¿Qué ocurre en desconexión, cierre del juego o visita de vecinos?
- ¿Qué datos pueden recuperarse de archivos y cuáles solo de evidencia visual?


## Investigación de clientes, servicio y popularidad

Expediente: [`customer-service-popularity-audit-2026-11-02.md`](../research/customer-service-popularity-audit-2026-11-02.md). Datos estructurados: [`customers_service_popularity_historical.csv`](../../database/mechanics/customers_service_popularity_historical.csv).

Estado: parcial. Las discrepancias de popularidad (+/-0,01 Gamezebo frente a +/-0,1 Wiki), baños y comportamiento de clientes arcade permanecen abiertas. Los tiempos son mediciones comunitarias fechadas en mayo de 2009, no constantes universales.


## Investigación de economía, GP e ingresos offline

Expediente: [`economy-gp-offline-audit-2026-11-02.md`](../research/economy-gp-offline-audit-2026-11-02.md). Datos estructurados: [`economy_gp_offline_historical.csv`](../../database/mechanics/economy_gp_offline_historical.csv).

Estado: parcial. Las tablas GP de Gamezebo y Wiki no coinciden; se mantienen ambas series como disputadas. Se distingue el límite offline anunciado en febrero de 2010 del sistema de turnos y acumulación de máquinas introducido en mayo de 2010. Los ingresos pasivos se clasifican por objeto, fuente y período.


## Investigación de jardines y obtención de ingredientes

Expediente: [`gardens-ingredients-audit-2026-11-02.md`](../research/gardens-ingredients-audit-2026-11-02.md). Datos estructurados: [`gardens_ingredients_historical.csv`](../../database/mechanics/gardens_ingredients_historical.csv).

Estado: parcial. El jardín tiene nueve desbloqueos por nivel, semilla de 2.000 monedas y 48 horas de crecimiento efectivo regado. La pausa por sequía está corroborada por varias guías; la cantidad de horas añadidas por clic y la evolución del pool de ingredientes requieren verificación por build. Las recompensas diarias y del mercado difieren entre snapshots.


## Investigación de Food Quiz y Gourmet King

Expediente: [`food-quiz-gourmet-king-audit-2026-11-02.md`](../research/food-quiz-gourmet-king-audit-2026-11-02.md). Datos estructurados: [`food_quiz_gourmet_king_historical.csv`](../../database/mechanics/food_quiz_gourmet_king_historical.csv).

Estado: parcial. Food Quiz: pregunta diaria, tres opciones, diez segundos y un ingrediente aleatorio por acierto, según Gamezebo y Wiki. Gourmet King: Playfish confirma en diciembre de 2009 que el descubridor comparte el premio y no puede reclamar su propia publicación. Spawn rate, cooldown, caducidad de publicaciones y catálogo completo por fecha siguen pendientes.


## Investigación de eventos, promociones y contenido temporal

Expediente: [`events-promotions-temporal-content-audit-2026-11-03.md`](../research/events-promotions-temporal-content-audit-2026-11-03.md). Datos: [`events_promotions_historical.csv`](../../database/events/events_promotions_historical.csv).

Estado: parcial. Ciclos del blog oficial y fuentes externas recuperables cerrados; catálogo total no exhaustivo por newsletters originales, FAQs de foros no recuperables e imágenes no transcritas. Se distingue entre recetas que deben aprenderse antes de vencer, artículos de tienda con ventana temporal, colecciones, desafíos, funciones sociales, concursos externos y promociones cruzadas.


## Investigación de catálogo histórico de objetos, recompensas y recursos visuales

Expediente: [`item-catalog-visual-assets-audit-2026-11-03.md`](../research/item-catalog-visual-assets-audit-2026-11-03.md). Datos: [`item_catalog_historical.csv`](../../database/items/item_catalog_historical.csv).

Estado: parcial. Extracción selectiva de 219 objetos y recompensas desde publicaciones oficiales Playfish, con funciones cuantificadas cuando están documentadas. Se distinguen artículos de tienda, regalos, estaciones, coleccionables y recompensas por dominio de recetas. No se han recuperado los SWF/BIN ni las imágenes originales en calidad de assets; tampoco se transcribió por completo el catálogo visual de 2012. No usar este catálogo como inventario completo.


## Investigación de construcción y distribución

Expediente: [`restaurant-layout-construction-audit-2026-11-03.md`](../research/restaurant-layout-construction-audit-2026-11-03.md). Datos estructurados: [`interior_dimensions_historical.csv`](../../database/construction/interior_dimensions_historical.csv), [`outdoor_expansions_historical.csv`](../../database/construction/outdoor_expansions_historical.csv) y [`construction_placement_rules_historical.csv`](../../database/construction/construction_placement_rules_historical.csv).

Estado: parcial. Playfish confirma tres layouts guardados, expansión exterior y tileado posterior, stacking de un lote específico y giro de un objeto concreto. Las dimensiones por nivel y los requisitos/precios de expansión difieren entre Gamezebo y Wiki; huellas, pivotes, colisiones y rotación general siguen pendientes.


## Investigación de estaciones especiales y cadenas de desbloqueo

Expediente: [`special-stations-unlock-chains-audit-2026-11-03.md`](../research/special-stations-unlock-chains-audit-2026-11-03.md). Datos: [`special_stations_unlocks_historical.csv`](../../database/stations/special_stations_unlocks_historical.csv). Diseño de reconstrucción: [`phase-2-special-stations-progression.md`](../architecture/phase-2-special-stations-progression.md).

Estado: parcial. Playfish confirma desbloqueos por receta de Sushi Bar, Lounge Bar, Coffee Bar, Bowling Alley y Pizzeria; Smoothie Station y Candy Shop se anunciaron gratuitos. Las cadenas completas de Smoothie, Candy, BBQ y Karaoke dependen en parte de Wiki comunitaria. No se recuperaron los FAQs del foro para Coffee, Karaoke, BBQ, Pizzeria y Smoothie; faltan triggers iniciales de Karaoke y BBQ y verificación de build.


## Investigación de premios, logros, desafíos y progresión del jugador

Expediente: [`player-awards-challenges-progression-audit-2026-11-03.md`](../research/player-awards-challenges-progression-audit-2026-11-03.md). Datos: [`player_awards_challenges_historical.csv`](../../database/progression/player_awards_challenges_historical.csv).

Estado: parcial. Se separan Awards acumulativos (Wiki comunitaria), progreso por Gourmet Points, desafíos temporales oficiales y concursos comunitarios. Playfish confirmó cambios en GP en mayo de 2010; las curvas de Gamezebo y Wiki no se mezclan. Las FAQs del foro enlazadas desde los anuncios no se recuperaron, por lo que faltan contadores exactos de desafíos y el catálogo completo de premios. El esquema SQL de misiones/logros continúa siendo diseño moderno y no evidencia del sistema original.

| Sistema social | vecinos, visitas, regalos, intercambio y comunidad | Parcial: 27 interacciones históricas estructuradas; límites, rankings y detalles por build incompletos; iOS Gourmet Edition separada del cliente Facebook |
| Avatar e identidad | creación del avatar, ropa, uniformes, empleados-avatar, clientes, fotografías y plataformas | Parcial: 22 hallazgos históricos estructurados; editor Facebook y prendas temáticas documentados; Uniform y clientes-amigos dependen de Wiki; catálogo completo y diferencias por build pendientes |
| Comunicación y correo | buzón, mensajes de vecinos, intercambios, newsletters, regalos y avisos | Parcial: 23 registros históricos; buzón, contador no leído, mensajes, trade notices y newsletter interna descritos por Gamezebo; Playfish confirma rediseño 2010 y email semanal externo con regalos; faltan emails originales, ventanas y notificaciones técnicas |


## Investigación de avatar, identidad y personalización

Expediente: [avatar-identity-personalization-audit-2026-11-03.md](../research/avatar-identity-personalization-audit-2026-11-03.md). Datos: [avatar_personalization_historical.csv](../../database/identity/avatar_personalization_historical.csv).

Estado: parcial. Playfish confirma ropa de avatar desde el lanzamiento, prendas temáticas, disfraces Gourmet King, selección aleatoria de vestuario de clientes a partir de objetos de cambio y mejora de fotos sociales. Gamezebo describe el editor, rotación de vista y cámara; el panel Uniform, vestuario predeterminado y clientes-amigos/NPC se mantienen comunitarios. Gourmet Edition iOS se documenta aparte. No se recuperó el catálogo completo ni el editor ejecutable.


## Investigación de comunicación interna, correo y notificaciones

Expediente: [communication-mail-notifications-audit-2026-11-03.md](../research/communication-mail-notifications-audit-2026-11-03.md). Datos: [communication_mail_notifications_historical.csv](../../database/communication/communication_mail_notifications_historical.csv).

Estado: parcial. Se separan el buzón interno (mensajes de vecinos, quiz, solicitudes de intercambio y The Restaurant City Times), la newsletter externa semanal por email de Playfish y las superficies Facebook Requests/Home/feed. Gamezebo documenta sobre con contador no leído, acceso por buzón rojo, lectura/respuesta y limitación de mensajería en fullscreen. Playfish confirma rediseño de newsletters el 2010-02-02 y el uso del email semanal para regalos y datos de Sunday Special. Una copia archivada del anuncio de regalos del 2010-08-11 describe aceptación dentro del juego, deduplicación entre Facebook y el buzón, y ausencia de correo de confirmación al aceptar. No se recuperaron emails originales, cliente ejecutable, centro de notificaciones general ni reglas completas de pop-ups.


## Investigación de audio, música y controles de interfaz

Expediente: [audio-music-interface-controls-audit-2026-11-03.md](../research/audio-music-interface-controls-audit-2026-11-03.md). Datos: [audio_music_interface_historical.csv](../../database/audio/audio_music_interface_historical.csv).

Estado: parcial. Gamezebo documenta los controles de sonidos, música, calidad de imagen, pantalla completa/ventana y Save; el reproductor desde la carpeta azul; música predeterminada gratuita y cuatro pistas de pago de 4.000 monedas, con preview, colección de varias pistas y reproducción de una pista activa. Playfish confirma el 19-01-2010 una interfaz más ancha/baja, botones reubicados y compra de música sin poseer reproductor; el 02-03-2010 Music Note genera notas visuales sin sonido y DJ Stove acelera cocción 5%. No se recuperaron archivos de audio, catálogo completo, presets de calidad, controles de volumen ni semántica técnica del botón Save. Gourmet Edition iOS permanece separada y sin evidencia suficiente de controles de audio.

## Investigación de cámara, fotografías y álbum social

Expediente: [photo-capture-social-album-audit-2026-11-03.md](../research/photo-capture-social-album-audit-2026-11-03.md). Datos: [photo_capture_historical.csv](../../database/media/photo_capture_historical.csv).

Estado: parcial. Playfish confirma el lanzamiento del 29-06-2009 y la actualización del 30-03-2010 que aumenta el tamaño por encima de 720×720 px sin publicar la nueva dimensión. Gamezebo detalla cámara, Full Room/Current Screen, caption, perfil/álbum Facebook, gestión de fotos y capturas desde avatar/calle. La casilla “Add caption link” no tiene función conocida. Gourmet Edition iOS permanece desconocido para este flujo; no importar las reglas del cliente Facebook.


## Investigación de mantenimiento, averías y reparaciones

Expediente: [maintenance-repairs-audit-2026-11-03.md](../research/maintenance-repairs-audit-2026-11-03.md). Datos: [maintenance_repairs_historical.csv](../../database/mechanics/maintenance_repairs_historical.csv).

Estado: parcial. Gamezebo documenta averías de arcade tras seis usos y pinball tras diez, reparación gratuita manual o por Janitor, baños desde nivel 8 y Awards de reparaciones manuales. La Wiki de Janitor describe reparación de baños/arcades y recogida de basura. EA confirma la campaña Bounty de 2011: rollo para limpieza total con un clic y Janitor 30% más rápido. Un post comunitario contemporáneo informa diez usos para arcade, en conflicto con Gamezebo. No se fija umbral canónico ni se asume que reparaciones automáticas cuenten para Awards manuales.


## Investigación de catálogo funcional y efectos de objetos

Expediente: [functional-item-effects-audit-2026-11-03.md](../research/functional-item-effects-audit-2026-11-03.md). Datos: [item_functional_effects_historical.csv](../../database/items/item_functional_effects_historical.csv).

Estado: parcial. Anuncios oficiales documentan modificadores concretos de velocidad de cocina/bebidas, paciencia, capacidad, popularidad, ingresos periódicos, entretenimiento, sanitarios y automatización limitada. Cambio clave de 31-05-2010: arcade con capacidad/tiempo de llenado y generación offline; camas pasan a aumentar velocidad de personal 0,5%/1% sin acumulación. Los datos de arcade por uso de 2009 se mantienen separados. No es catálogo exhaustivo de los 219 objetos ni se trasladan efectos a iOS.


| Estaciones funcionales | Sushi Bar, Lounge Bar, Bowling Alley, Coffee Bar, Karaoke Bar, Smoothie Station, Gourmet BBQ Grill, Candy Shop y Pizzeria | Parcial: auditoría por estación y progresión de recetas en special_stations_historical.csv; faltan FAQs de foros, condiciones de acceso de Pizzeria/BBQ y cadenas completas de varias estaciones. |
