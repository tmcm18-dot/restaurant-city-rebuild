# Auditoría histórica: estaciones funcionales y progresión por recetas

**Fecha:** 2026-11-03  
**Ámbito:** Restaurant City clásico de Facebook, 2009–2012.  
**Estado:** ciclo de fuentes públicas recuperables cerrado; catálogo de estaciones **PARCIAL**.

## Objetivo y método

Se documentan estaciones que no son decoración pasiva: puestos de servicio, cocina especializada, entretenimiento y sistemas que se amplían al dominar recetas. La fuente prioritaria son anuncios del blog oficial Playfish/EA. Las referencias comunitarias se conservan como contraste, no se elevan a dato oficial.

El CSV no completa por inferencia los campos desconocidos. “No especificado” significa que la fuente examinada no publica el dato, no que el juego careciera de esa función.

## Hallazgos por estación

### Sushi Bar — 21-04-2010

Playfish anuncia que se desbloquea llevando Salmon Sashimi a nivel 10. El bar permite servir ocho Royal Dishes, que deben estar en nivel 10, y permite que dos personas estén de pie en el bar. El post menciona Salmon y Wasabi como ingredientes necesarios. No especifica tiempos de servicio, ingreso pasivo ni progresión adicional. Fuente: https://officialrestaurantcity.wordpress.com/2010/04/21/its-sushi-time/

### Lounge Bar — 14-06-2010 y extensiones del 29-06-2010

La estación se desbloquea con Coco Colada. El jugador asigna un empleado como Bartender, que sirve bebidas a clientes sentados en el bar. La progresión oficial documenta:
- Russian Cappuccino: un asiento usable adicional.
- Strawberry Heaven: un empleado adicional contratable.
- Tropical Sunrise: Bar Snacks que añaden un segundo de paciencia.
- Kiwi Twist: Bar Drink Mixer y 15% más de probabilidad de propina de dos monedas adicionales.
- Mango Tango: otro Bar Tap y mejora de 10% en velocidad del bartender.
- Mint Breeze: extensión con un asiento adicional.

No fusionar estos premios como una sola mejora: son desbloqueos de recetas distintos y de fechas diferentes. Fuentes:
- https://officialrestaurantcity.wordpress.com/2010/06/14/lounging-around/
- https://officialrestaurantcity.wordpress.com/2010/06/29/when-i-grow-up-i-wanna-be-famous/

### Bowling Alley — agosto de 2010

Se obtiene gratis al dominar PFC Family Bucket. La estación permite ver a los clientes jugar y genera 500 monedas cada cuatro horas. Las recetas posteriores añaden componentes:
- Playfish Fillet Meal: sistema de devolución de bolas.
- Strike Meal Deal: carril adicional.
- Nuggets Meal Deal: estantes para bowling.
- PFC Sundae: marcador animado.
- 10 Pin Apple Pie: carril adicional.

Una publicación posterior indica que, tras dominar los seis platos iniciales, se habilitan dos platos de campeonato: Split Pin Taco Meal desbloquea bolas de campeonato y un empleado adicional; Breakfast Meal Deal desbloquea pinos de campeonato y +1 GP por cliente. Fuentes:
- https://officialrestaurantcity.wordpress.com/tag/50s/
- https://officialrestaurantcity.wordpress.com/2010/08/17/sporting-a-new-look/
- https://officialrestaurantcity.wordpress.com/2010/08/24/how-bazaar/

### Coffee Bar — 14-09-2010

Playfish lo describe como una estación funcional inédita que combina estufa y dispensador de bebidas. Se desbloquea al dominar Hazelnut Latte. El anuncio dice que dominar recetas adicionales agrega beneficios y funciones, pero remite a un FAQ del foro que no se recuperó íntegramente. No se completan por inferencia sus mejoras. Fuente: https://officialrestaurantcity.wordpress.com/2010/09/14/paris-love-lights-and-cafe/

### Karaoke Bar — diciembre de 2010 y enero de 2011

El anuncio oficial lo vincula con atraer invitados famosos al restaurante al completar el Karaoke Booth. Muestra recetas como Shirley Temple, Satay Sensation y Vegetarian Platter y remite a un FAQ. En enero de 2011 Playfish advierte que quedaban dos semanas para aprender las recetas faltantes; posteriormente se anunció una última semana para aprenderlas antes de que quedaran bloqueadas. No se conocen aquí las condiciones completas de desbloqueo, el comportamiento de cada invitado ni el catálogo total de recetas. Fuentes:
- https://officialrestaurantcity.wordpress.com/tag/restaurant-city-blog/
- https://officialrestaurantcity.wordpress.com/category/special-features/
- https://playfish.wordpress.com/author/chorna/

### Smoothie Station — 28-04-2011

El anuncio oficial dice que Joe, un visitante que deambula por Restaurant City, entrega gratis la estación cuando el jugador habla con él. Playfish remite al foro para la explicación completa, pero esa FAQ no está recuperada. Se confirma adquisición por interacción con visitante y gratuidad; no se confirman capacidad, cantidad de recetas, tiempos ni efectos. Fuente: https://officialrestaurantcity.wordpress.com/author/chorna/

### Gourmet BBQ Grill — julio/agosto de 2011

Los anuncios oficiales de julio confirman nuevas recetas para el Gourmet BBQ Grill. En agosto se informa que dominar Deep Fried Pickles desbloquea un miembro de personal adicional para la estación. No se recuperó en esta pasada la condición inicial de desbloqueo ni la mecánica completa de preparación, cantidad de empleados base, recetas totales o capacidad. Fuentes:
- https://officialrestaurantcity.wordpress.com/author/dbolland/page/3/
- https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/

### Candy Shop — 12-10-2011

Playfish anuncia que la Candy Shop es gratuita para todos: el jugador debe entrar y recogerla. El sistema se mejora durante las semanas siguientes dominando recetas y puede otorgar monedas, Gourmet Points y mejoras de paciencia y popularidad. Un catálogo comunitario atribuye 900 monedas cada 10 horas y describe mejoras específicas de display, Cotton Candy Machine, Gumball Machine, puntos por plato y animaciones; el ingreso periódico se conserva como comunitario, no como confirmado por el anuncio oficial. Fuentes:
- https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/
- https://restaurantcity.fandom.com/wiki/Candy_Shop

### Pizzeria — cobertura incompleta

El archivo oficial de Weekly Updates confirma que la Pizzeria tenía recetas asociadas y que dominar seis recetas nombradas desbloqueaba un Pizza Chef. Proscuitto e Funghi desbloqueaba el minijuego Dough Boy. No se recuperó el anuncio original de lanzamiento ni la secuencia completa de acceso y mejoras. Se mantiene parcial. Fuente: https://officialrestaurantcity.wordpress.com/category/weekly-updates/

## Conclusiones de arquitectura histórica

Las estaciones representan más que un “objeto funcional” unitario:
1. Servicio especializado: Lounge Bar, Coffee Bar, Sushi Bar y Smoothie Station.
2. Cocina especializada: Gourmet BBQ Grill y Pizzeria.
3. Entretenimiento con progresión: Bowling Alley y Karaoke Bar.
4. Coleccionable con mejoras por recetas: Candy Shop.

Los desbloqueos por recetas modifican diferentes subsistemas: plazas, empleados, paciencia, propinas, velocidad de servicio, minijuegos, elementos visuales, capacidad y recompensas por cliente. La reconstrucción debe modelar las recompensas como relaciones receta → efecto, y no como un único booleano “estación desbloqueada”.

No asumir que todas las estaciones comparten el mismo tipo de trabajador, capacidad, cola, modo de preparación, ciclo de ingresos, cantidad de recetas o ventana de disponibilidad.

## Límites abiertos

- FAQs de foros Playfish enlazadas desde Lounge Bar, Coffee Bar, Karaoke Bar y Smoothie Station no recuperadas íntegramente.
- Condición inicial de Gourmet BBQ Grill y Pizzeria no confirmada.
- Catálogo completo y efectos receta por receta de Candy Shop, Karaoke Bar y Pizzeria pendientes.
- La cifra de 900 monedas cada 10 horas para Candy Shop proviene de Wiki comunitaria y no se promociona a confirmada.
- No se atribuyen estas mecánicas a Gourmet Edition iOS.
- No se recuperaron archivos BIN, SWF, sprites, assets ni tablas internas.

## Datos estructurados

database/items/special_stations_historical.csv: 18 registros, 14 columnas. Los estados se refieren a cada afirmación registrada, no a la integridad del catálogo completo.

## Fuentes principales

- Playfish, Sushi Bar: https://officialrestaurantcity.wordpress.com/2010/04/21/its-sushi-time/
- Playfish, Lounge Bar: https://officialrestaurantcity.wordpress.com/2010/06/14/lounging-around/
- Playfish, Lounge Bar upgrades: https://officialrestaurantcity.wordpress.com/2010/06/29/when-i-grow-up-i-wanna-be-famous/
- Playfish, Bowling Alley: https://officialrestaurantcity.wordpress.com/tag/50s/
- Playfish, Bowling upgrades: https://officialrestaurantcity.wordpress.com/2010/08/17/sporting-a-new-look/
- Playfish, Bowling championship: https://officialrestaurantcity.wordpress.com/2010/08/24/how-bazaar/
- Playfish, Coffee Bar: https://officialrestaurantcity.wordpress.com/2010/09/14/paris-love-lights-and-cafe/
- Playfish, Karaoke Bar: https://officialrestaurantcity.wordpress.com/tag/restaurant-city-blog/
- Playfish, Karaoke recipe window: https://officialrestaurantcity.wordpress.com/category/special-features/
- Playfish, Smoothie Station: https://officialrestaurantcity.wordpress.com/author/chorna/
- Playfish, Gourmet BBQ Grill: https://officialrestaurantcity.wordpress.com/author/dbolland/page/3/
- Playfish, Candy Shop: https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/
- Community Wiki, Candy Shop: https://restaurantcity.fandom.com/wiki/Candy_Shop
