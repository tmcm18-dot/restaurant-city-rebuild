# Auditoría histórica: estaciones especiales y cadenas de desbloqueo

**Fecha:** 2026-11-03  
**Repositorio:** `tmcm18-dot/restaurant-city-rebuild`  
**Estado global:** PARCIAL — se completó una pasada de fuentes públicas recuperables; faltan FAQs de foros y capturas de varias cadenas.

## Alcance

Nueve estaciones incluidas en el inventario conversacional REC-02:
Sushi Bar, Gourmet BBQ Grill, Pizzeria, Coffee Bar, Lounge Bar, Smoothie Station, Candy Shop, Karaoke Bar y Bowling Alley.

Se creó `database/stations/special_stations_unlocks_historical.csv` como índice normalizado de estación, adquisición inicial, función, staffing/capacidad, progresión, temporalidad, fuentes y confianza. Las cadenas detalladas de Smoothie Station permanecen en `database/recipes/smoothie_station.csv`; no se duplicaron sus diez recetas.

## Hallazgos con evidencia primaria

### Sushi Bar — 21 abril 2010

Playfish anunció el Sushi Bar y el desbloqueo al llevar Salmon Sashimi a nivel 10. El anuncio describe ocho Royal Dishes, todos necesitaban nivel 10, y capacidad para dos personas en la barra. Una respuesta del autor Playfish en comentarios aclara que solo sirve platos japoneses. Salmon y Wasabi se citan como ingredientes necesarios para mejorar Salmon Sashimi. El pool de ocho Mystery Crates era variable y no debe confundirse con los ocho Royal Dishes.

Fuente: https://officialrestaurantcity.wordpress.com/2010/04/21/its-sushi-time/

### Lounge Bar — 14 junio 2010 y extensiones del 23/29 junio

El lanzamiento oficial fija Coco Colada (Pineapple, Ice, Coconut, Cherry) como receta que desbloquea el Lounge Bar. Se asigna un empleado como Bartender. El post de lanzamiento relaciona Russian Cappuccino con asiento adicional, Strawberry Heaven con un empleado adicional y Tropical Sunrise con Bar Snacks (+1 segundo de paciencia). El post del 23 de junio documenta Pink Lemonade (Bar Tap +10% velocidad), Boston Cooler (Night Sculpture, efecto exterior) y Mint Breeze (asiento adicional). El post del 29 de junio amplía la cadena con Kiwi Twist y Mango Tango; las recompensas exactas de ambas se preservan como datos de la Wiki comunitaria, no como afirmación oficial.

Fuentes:
- https://officialrestaurantcity.wordpress.com/2010/06/14/lounging-around/
- https://officialrestaurantcity.wordpress.com/2010/06/23/saturday-night-fever/
- https://officialrestaurantcity.wordpress.com/2010/06/29/when-i-grow-up-i-wanna-be-famous/
- https://restaurantcity.fandom.com/wiki/Lounge_Bar

### Bowling Alley — 10 agosto 2010

El anuncio oficial dice que dominar P.F.C. Family Meal entrega gratis la Bowling Alley. La estación produce 500 coins cada cuatro horas. Otras tres recetas dominadas desbloquean el sistema de retorno de bolas, una segunda pista y estantes. El post identifica Salt y Soda como ingredientes nuevos de esa actualización; no se infieren cantidades.

Fuente: https://officialrestaurantcity.wordpress.com/tag/50s/

### Coffee Bar — 14 septiembre 2010

Playfish presenta el Coffee Bar como primer aparato que funciona simultáneamente como estufa y dispensador de bebidas. Se desbloquea dominando Hazelnut Latte. La guía oficial deriva a un FAQ del foro hoy no recuperado. La Wiki comunitaria detalla el resto de recetas, bonificaciones y el requisito de nivel 9; estos detalles secundarios quedan etiquetados como tales. La accesibilidad del lado izquierdo para que los camareros recojan bebidas también procede de la Wiki.

Fuentes:
- https://officialrestaurantcity.wordpress.com/2010/09/14/paris-love-lights-and-cafe/
- https://restaurantcity.fandom.com/wiki/Coffee_Bar

### Pizzeria — 22 febrero a 12 abril 2011

Playfish anuncia que dominar Pizza Vegetariana entrega la Pizzeria. En marzo informa que seis recetas concretas deben dominarse antes del 12 de abril para obtener Pizza Chef, que trabaja la Pizzeria sin asignarle un amigo. Prosciutto e Funghi desbloquea el minijuego Dough Boy. Las dependencias internas de Fritto Misto, Tartufo, Affettati y Capricciosa se conservan con fuente Wiki comunitaria y no se presentan como verificación primaria.

Fuentes:
- https://officialrestaurantcity.wordpress.com/tag/pizzeria/
- https://restaurantcity.fandom.com/wiki/Fritto_Misto
- https://restaurantcity.fandom.com/wiki/Pizza_Prosciutto_e_Funghi
- https://restaurantcity.fandom.com/wiki/Tartufo

### Smoothie Station — 28 abril 2011

Playfish confirma que el NPC Joe entrega una Smoothie Station gratuita al hablar con él. La publicación menciona Smoked Salmon Platter y Bean and Mushroom Noodles como recetas de esa semana, pero no lista la cadena de diez recetas ni sus efectos. La cadena de diez platos y recompensas está preservada en el CSV preexistente `database/recipes/smoothie_station.csv`, basado en Wiki comunitaria. El Joe bartender por dominar todas las recetas en tiempo limitado también procede de la Wiki.

Fuentes:
- https://officialrestaurantcity.wordpress.com/author/chorna/
- https://restaurantcity.fandom.com/wiki/Smoothie_Station

### Candy Shop — 12 y 18 octubre 2011

Playfish anuncia Candy Shop gratuita para todos, reclamable dentro del juego. Durante las semanas siguientes se podía mejorar para obtener monedas, GP, paciencia y popularidad. El post del 18 de octubre confirma dos nuevas recetas que desbloquean mejoras. La Wiki detalla diez recetas, efectos y un ingreso de 900 coins cada 10 horas; esos números y el grafo completo son secundarios. Algunas bonificaciones se señalan como limitadas hasta el 1 de diciembre en la Wiki.

Fuentes:
- https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/
- https://restaurantcity.fandom.com/wiki/Candy_Shop

### Karaoke Bar — diciembre 2010 / enero 2011

El post oficial del 14 de diciembre presenta Karaoke Bar y enlaza al FAQ del foro para sus reglas. Indica que completar la Karaoke Booth atrae celebridades. En enero 2011 Playfish anuncia una ventana final de dos semanas para aprender todas las recetas; Shirley Temple, Satay Sensation y Veggie Platter aparecen expresamente entre las recetas con ingredientes rebajados. Después de esa ventana las recetas quedarían bloqueadas para quien no las hubiera aprendido. No se recuperó el FAQ del foro ni el requisito inicial de adquisición ni el listado completo primario.

Fuentes:
- https://officialrestaurantcity.wordpress.com/tag/restaurant-city-blog/
- https://officialrestaurantcity.wordpress.com/category/special-features/
- https://restaurantcity.fandom.com/wiki/Karaoke_Bar

### Gourmet BBQ Grill — julio/agosto 2011

La Wiki comunitaria reporta la estación gratuita, diez recetas, capacidad de dos chefs, aceleración máxima de 40% y recompensas por dominio. Los posts oficiales recuperados confirman que el sistema estaba activo en julio/agosto 2011 y que Deep Fried Pickles desbloqueaba un empleado adicional; el 9 de agosto Playfish indicó que el Gourmet BBQ Grill terminaría en menos de dos semanas. La evidencia oficial recuperada no identifica el disparador inicial de adquisición ni reproduce el árbol completo de diez recetas. Esos elementos siguen parciales.

Fuentes:
- https://restaurantcity.fandom.com/wiki/Gourmet_BBQ_Grill
- https://officialrestaurantcity.wordpress.com/author/dbolland/page/3/

## Matriz de evidencia

| Estación | Desbloqueo inicial | Cadena/recompensas | Estado |
|---|---|---|---|
| Sushi Bar | Salmon Sashimi nivel 10 | 8 Royal Dishes nivel 10 | Primario confirmado |
| Lounge Bar | Coco Colada nivel 10 | Asientos, empleado, snacks, taps, mixer | Núcleo primario; extensión contrastada |
| Coffee Bar | Hazelnut Latte nivel 10 | Máquinas, propinas y velocidad | Desbloqueo primario; detalle comunitario |
| Bowling Alley | P.F.C. Family Meal dominado | Retorno, segunda pista, estantes | Primario confirmado |
| Pizzeria | Pizza Vegetariana dominada | Partes, minijuego, Pizza Chef | Desbloqueo/recompensa primaria; dependencias parciales |
| Smoothie Station | Hablar con Joe; gratis | 10 recetas y mejoras | Regalo primario; cadena comunitaria |
| Karaoke Bar | No recuperado | Booth atrae celebridades; ventana final de recetas | Parcial |
| Candy Shop | Gratis para todos | 10 recetas y boosts | Regalo primario; detalle comunitario |
| Gourmet BBQ Grill | Gratis según Wiki; trigger no recuperado | 10 recetas, segunda parrilla, helper, speed/coins/popularity | Parcial |

## Discrepancias y límites

1. No hay evidencia para afirmar que todas las estaciones fueron permanentes. Pizzeria, Karaoke Bar y Gourmet BBQ Grill tienen ventanas/fechas de caducidad explícitas o reportadas.
2. La estación especial no es necesariamente una estación de cocina en el mismo sentido: Lounge Bar y Coffee Bar sirven bebidas; Bowling Alley y Karaoke Bar son entretenimiento; Candy Shop y Gourmet BBQ Grill usan progresión de recetas; Smoothie Station mezcla servicio y minijuego.
3. La presencia de diez recetas en varias estaciones es un patrón de Wiki, no una regla universal demostrada para todas las builds.
4. No se reconstruyeron cantidades de ingredientes desde imágenes, ni se asumió que todas las recetas empiezan en nivel 0 o 1.
5. Los FAQs del foro enlazados desde los posts oficiales no se recuperaron; sus enlaces y existencia no sustituyen el contenido.
6. Las recompensas con duración limitada se deben versionar por fecha; no deben tratarse como recompensas activas indefinidamente.
7. La palabra "free" describe adquisición gratuita reportada, no necesariamente el mismo flujo técnico en el servidor.

## Recomendaciones para la reconstrucción

- Modelar `special_stations` y `station_unlock_rules` separadamente de recetas normales.
- Modelar las recompensas como nodos de progresión, no como campos fijos en el objeto de estación.
- Versionar cada receta y cada unlock por período de disponibilidad.
- Separar empleado/rol asignado, capacidad física, número de clientes simultáneos y máquinas auxiliares.
- Mantener fuente, fecha, build, clase de evidencia y estado de confianza por cada requisito.
- No hardcodear las recompensas de Wiki sin permitir configuración por versión.

## Pendientes que impiden declarar el ciclo exhaustivo

- Recuperar los FAQs del foro de Coffee Bar, Karaoke Bar, Gourmet BBQ Grill, Pizzeria y Smoothie Station.
- Recuperar capturas de juego de las nueve estaciones y sus cadenas de recetas.
- Identificar el trigger exacto de Karaoke Bar y Gourmet BBQ Grill.
- Verificar el número total y el orden de recetas de cada estación contra build o capturas.
- Resolver qué recompensas expiraron, cuándo y en qué regiones/builds.
- Contrastar los efectos de las cadenas comunitarias con los archivos del cliente 0.9.143a, si corresponden a esa estación y build.

La pasada de fuentes públicas recuperables se cierra con cobertura parcial, no como catálogo completo.
