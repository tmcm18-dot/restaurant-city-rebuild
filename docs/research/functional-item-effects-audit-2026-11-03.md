# Auditoría histórica: catálogo funcional y efectos de objetos

**Fecha:** 2026-11-03  
**Ámbito:** cliente Facebook clásico, 2009–2012.  
**Estado:** ciclo de fuentes públicas cerrado; catálogo de efectos **PARCIAL** (no equivale a catálogo completo).

## Objetivo y método

Esta auditoría normaliza efectos de objetos que modifican procesos del juego. No duplica el inventario de 219 objetos: se crea una tabla de efectos separada, enlazada por nombre y fecha, porque un mismo objeto puede tener más de un efecto y las reglas del sistema pueden cambiar entre builds.

Se priorizaron anuncios oficiales de Playfish/EA. Los efectos cualitativos se conservan como texto cuando la fuente no proporciona magnitud. No se extrapolan los valores de un objeto a otros de la misma clase.

## Cambio de reglas: economía de máquinas en mayo de 2010

El anuncio oficial del 31-05-2010 confirma un cambio de funcionamiento general:
- Los restaurantes podían abrir hasta 24 horas.
- Se retiraron las acciones de alimentar y descansar empleados.
- Las camas pasaron a acelerar al personal: cama roja +0,5%, cama gingerbread +1%; el efecto no se acumula.
- Las máquinas arcade pasaron a tener capacidad fija y tiempo de llenado; al completarse se recogen las monedas y el ciclo vuelve a empezar.
- Las máquinas acumulan monedas también cuando el jugador está desconectado.

Por lo tanto, no se debe modelar como una única mecánica atemporal el ingreso de arcade por uso (documentado en 2009) y el ingreso por tiempo/capacidad (documentado desde la actualización de mayo de 2010). Los importes publicados para objetos específicos tampoco deben suponerse iguales a su capacidad máxima si el post no lo afirma.

## Familias de efectos documentadas

### Cocina y bebidas
- Festive Stove: cocina 10% más rápido.
- Ray Gun Stove: 25%; UFO Grill: 8%.
- Tortilla Stove: 12%.
- Football Stove: 15%.
- Basketball Stove: 20%.
- Sci-fi Drink Dispenser y Cactus Dispenser: 10% más rápido.
- Sea Shell Drink Dispenser: 15%.
- Festive Fridge: camareros sirven bebidas 10% más rápido.
- Bar Tap: mejora permanente del bartender en 10%, desbloqueado al dominar Pink Lemonade.

Estos porcentajes se atribuyen únicamente a los ítems y anuncios que los declaran.

### Paciencia, capacidad y popularidad
- Hypnotic Artifact: +1 segundo de espera; no acumulable.
- Sphinx: +1 segundo de paciencia.
- Mariachi Band: aumenta paciencia mediante música, sin valor numérico.
- School Dining Table: 6 plazas y +1 segundo de paciencia.
- Exquisite Centerpiece Bridge: +3 popularidad máxima y paso transitable para clientes.
- Onyx Obelisk: +2,5 puntos de popularidad máxima.
- Washington Monument: +1 popularidad; duplicados del mismo objeto no acumulan.
- Magic Staircase: +1 popularidad máxima.

### Ingresos y entretenimiento
- Claw Machine, Crazy Planets Pinball y Deep Sea Arcade: 1 moneda por uso de cliente; Deep Sea Arcade además ofrece minijuego jugable.
- Oyster Farm: 400 monedas cada 4 horas.
- Blue Retro Arcade: 120 cada 4 horas (el anuncio muestra un signo de dólar; se conserva nota para revalidar la etiqueta de moneda).
- Foosball Table: entretiene y genera 1.700 cada 4 horas.
- DJ Arcade Machine: 850 cada 4 horas.
- Air Hockey: 1.500 cada 4 horas.
- Ping Pong Table: 1.000 cada 4 horas.
- Mirror of Gluttony: 1.500 cada 4 horas y se rompe cada 15 usos.
- Trick or Treat Monster House: 1.000 cada 4 horas y +3 popularidad máxima.
- Kung Fu Master: 100 monedas por hora; al estar lleno, clic activa animación y libera las monedas.

### Sanitarios y mantenimiento
- Hover Loo Red/Blue: cinco veces más durabilidad y 50% más velocidad.
- High Tech Smart Toilet: cuatro veces más durabilidad y clientes terminan 40% más rápido.
- Red Marble Toilet: cuatro veces más durabilidad y 40% más velocidad.
- Magic Broom: aporta un ayudante de Janitor limitado exclusivamente a recoger basura. No debe convertirse en un Janitor completo ni reparar baños/máquinas.

### Efectos ambientales y cosméticos interactivos
- Alien Statue convierte la basura en goo verde.
- Alien Monolith coloca máscaras alienígenas en clientes.
- Purple Alien Pet deambula y asusta a clientes, sin magnitud de efecto.
- Night Sculpture mantiene la escena exterior de noche.
- Celebration Fireworks Stand y otros objetos generan animaciones/efectos visuales.
- Estos efectos se registran por separado de productividad; un efecto visual no implica mejora de popularidad o satisfacción.

## Datos estructurados

Se creó `database/items/item_functional_effects_historical.csv` con 42 registros, 13 columnas. Incluye efectos de objetos y una fila para la regla general de arcade posterior a mayo de 2010. Los registros enlazan nombre del ítem, clase de efecto, condición, descripción, valor/unidad, acumulación, fecha, URL, tipo de fuente y confianza.

El inventario general `item_catalog_historical.csv` no se reescribe ni se duplican sus 219 entradas. El nuevo CSV normaliza efectos; la auditoría conserva la procedencia por cada afirmación.

## Límites y pendientes

- El blog oficial no publica los valores de todos los objetos funcionales, ni la lista completa de capacidades/tiempos de todas las máquinas.
- En algunos posts se anuncian efectos pero no su magnitud, por ejemplo entretenimiento, cambios visuales o atracción de tipos de clientes.
- La etiqueta monetaria del Blue Retro Arcade debe contrastarse con la captura original por el signo de dólar en el texto.
- No se infiere si distintos objetos del mismo tipo se apilan, salvo que la fuente lo diga.
- Los anuncios pueden incluir notas de disponibilidad prevista y advertencias de cambios antes del lanzamiento; las fechas se conservan como fecha del anuncio.
- El cliente iOS Gourmet Edition no se mezcla con el cliente Facebook.
- No se recuperaron archivos ejecutables, assets, valores internos ni tablas BIN.

## Fuentes primarias

1. Playfish, 2009-11-24: https://officialrestaurantcity.wordpress.com/2009/11/24/autumn-comes-to-restaurant-city/
2. Playfish, 2009-12-01: https://officialrestaurantcity.wordpress.com/2009/12/01/let-the-festivities-begin/
3. Playfish, 2009-12-08: https://officialrestaurantcity.wordpress.com/2009/12/08/a-reindeers-favourite/
4. Playfish, 2010-03-23: https://officialrestaurantcity.wordpress.com/2010/03/23/lets-go-to-outer-space/
5. Playfish, 2010-04-07: https://officialrestaurantcity.wordpress.com/2010/04/07/its-time-to-blossom/
6. Playfish, 2010-04-27: https://officialrestaurantcity.wordpress.com/2010/04/27/its-fiesta-time-in-rc/
7. Playfish, 2010-05-31: https://officialrestaurantcity.wordpress.com/2010/05/31/under-the-sea/
8. Playfish, 2010-06-08: https://officialrestaurantcity.wordpress.com/2010/06/08/oh-the-possibilities/
9. Playfish, 2010-06-23: https://officialrestaurantcity.wordpress.com/2010/06/23/saturday-night-fever/
10. Playfish, 2010-06-29: https://officialrestaurantcity.wordpress.com/2010/06/29/when-i-grow-up-i-wanna-be-famous/
11. Playfish, 2010-08-17: https://officialrestaurantcity.wordpress.com/2010/08/17/sporting-a-new-look/
12. Playfish, 2010-10-27: https://officialrestaurantcity.wordpress.com/2010/10/27/whats-halloween-without-a-little-mystery/
13. Playfish, 2010-11-03: https://officialrestaurantcity.wordpress.com/2010/11/03/magic-mystery-and-mayhem/
14. Playfish, 2011-02-01: https://officialrestaurantcity.wordpress.com/2011/02/01/chinese-new-year-is-here/
15. Playfish, 2011-02-09: https://officialrestaurantcity.wordpress.com/2011/02/09/its-a-fairytale-romance/
16. EA, 2011-06-30: https://news.ea.com/press-releases/press-releases-details/2011/EA-Launches-Procter-and-Gambles-First-Social-Gaming-Campaign-in-Playfish-Social-Game-Restaurant-City/default.aspx

## Decisión para reconstrucción

El modelo debe separar:
1. `item_definition`: identidad visual, categoría, slot y restricciones.
2. `item_effect`: uno o más efectos versionados, con condición, magnitud, unidad, acumulación y fuente.
3. `effect_scheduler`: ciclos de ingreso con capacidad/tiempo y recolección, incluidos ticks offline cuando la build lo permita.
4. `staff_modifier`: modificadores de velocidad de roles específicos.
5. `customer_modifier`: paciencia, preferencias, atracción, capacidad y rutas.
6. `visual_behavior`: animaciones, estados de escena y efectos sin atribuirles productividad.

No usar los efectos aquí documentados como valores universales del catálogo ni como constantes de la beta. Mantenerlos ligados a fechas/builds y confianza documental.
