# Auditoría histórica — premios, logros, desafíos y progresión del jugador

**Fecha de investigación:** 2026-11-03  
**Repositorio:** `tmcm18-dot/restaurant-city-rebuild`  
**Estado:** parcial; pasadas de fuentes públicas recuperables completadas, catálogo histórico no exhaustivo.

## Alcance

Se separaron cuatro sistemas que suelen confundirse:

1. **Niveles del restaurante:** progresión por Gourmet Points (GP), desbloqueos y recompensas por nivel.
2. **Awards/logros permanentes:** hitos acumulativos de actividad (platos, visitas, reparaciones, gasto, decoración, etc.).
3. **Desafíos temporales:** objetivos de campaña con recompensas concretas, ingredientes, objetos, recetas o mejoras.
4. **Concursos comunitarios:** competencias de diseño organizadas por Playfish, con premios en moneda premium; no equivalen a logros automáticos del juego.

## Fuentes primarias y hallazgos oficiales

### Cambios de nivel y trofeos compartibles — 2010-02-16

Playfish anunció que al subir de nivel o ganar trofeos se podía publicar un feed. Los amigos podían reclamar 500 coins por una publicación de level-up; los trofeos Gold, Silver y Bronze permitían reclamar 5.000, 1.000 y 500 coins respectivamente. Son recompensas sociales para quien reclama el feed, no necesariamente el saldo que recibe quien obtuvo el trofeo.  
Fuente: https://officialrestaurantcity.wordpress.com/2010/02/16/its-a-fairy-tale/

### Progresión por niveles y GP — 2010-05-31 y guías

El anuncio oficial del 31-05-2010 confirma que, al extender los turnos hasta 24 horas, Playfish elevó los GP necesarios para subir de nivel porque los puntos eran más fáciles de acumular. La misma publicación dice que los GP por plato seguían dependiendo del nivel del plato y que se aumentaron los puntos obtenibles por otras acciones, como mejorar recetas y visitar amigos. No publicó la nueva tabla completa.  
Fuente: https://officialrestaurantcity.wordpress.com/2010/05/31/under-the-sea/

Gamezebo describe una tabla de 65 niveles con umbrales bajos (por ejemplo 50 GP para nivel 1, 70 para nivel 2 y 500 para nivel 5) y recompensas de monedas/empleados/expansión; también dice que subir de nivel restaura energía de empleados a cuatro horas. La Wiki comunitaria presenta otra curva con nivel 2 en 1.250 GP, nivel 5 en 20.000 GP y hasta 65+ niveles, además de ingredientes extra por nivel desde el nivel 5 (dos desde el 65). **No deben fusionarse**: la publicación oficial demuestra que hubo reajuste de GP en mayo de 2010, por lo que las tablas representan snapshots/builds diferentes o transcripciones no equivalentes.  
Fuentes:
- https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
- https://restaurantcity.fandom.com/wiki/Level_%28Restaurant%29

### Awards permanentes

La Wiki conserva familias de tres tiers. Ejemplos estructurados en el CSV:
- Maestría de recetas: Classy Cook (1 receta nivel 10), Culinary Artist (5), Gourmet Chef (20).
- Limpieza de platos: Head Waiter (50), Plate Prince (500), Washing Machine (2.000).
- Reparación de baños: Plumb Role (20), Pipe Dreams (200), Drain Fame (1.000).
- Reparación de arcades/slot machines: Fixer (20), Repairman (200), Master Mechanic (1.000).
- Visitas: Tourist (100), Familiar Face (1.000), Socialite (10.000).
- Ayuda a vecinos: A Friend Indeed (50), Search and Rescue (250), Aide of Honor (1.000).
- Intercambios: Barter Buddy (50), Sales Sage (100), Trading Expert (5.000).
- Regalos: Charitable Chum (50), Generous Gifter (500), Santa Claus (5.000).
- Gasto de monedas: Spending Spree (2.000), Shopaholic (20.000), Big Spender (200.000).
- Calificar restaurantes ajenos: Estate Agent (100), Evaluation Expert (1.000), Restaurant Critic (10.000).
- Compra de objetos exteriores: DIY Expert (10), Exterior Decorator (200), Grand Architect (500).

La Wiki no aporta en las páginas consultadas la fecha exacta de introducción de cada award ni el build en que estuvieron disponibles. Los umbrales son **reportados por fuente comunitaria**, no confirmados por Playfish en los posts recuperados. Tampoco se encontró evidencia suficiente para asignar premios adicionales a cada award; no se codifican recompensas no documentadas.

Fuentes:
- https://restaurantcity.fandom.com/wiki/Level_%28Dish%29
- https://restaurantcity.fandom.com/wiki/Customers
- https://restaurantcity.fandom.com/wiki/Friends
- https://restaurantcity.fandom.com/wiki/Coins
- https://restaurantcity.fandom.com/wiki/Rate_Restaurant
- https://restaurantcity.fandom.com/wiki/Exterior_of_the_restaurant

### Desafíos oficiales documentados

- **Valentine 2011:** recoger Heart Candies y desbloquear etapas Bronze/Silver/Gold para obtener la receta Strawberry Romance. La newsletter ofrecía un Heart Candy inicial. No se recuperó el conteo requerido por etapa.
- **Fairytale 2011:** un reto para revertir la transformación de clientes en ranas; otro desbloqueaba Sleeping Princess al dominar Apple Tartin y la transformaba al dominar Princely Fruit Confit.
- **Ireland 2011:** tokens temáticos de España e Irlanda recompensaban Serrano Ham Display e Irish Stew Stove (7% más rápido).
- **Pets Café 2011:** Paw Tokens se obtenían y regalaban entre amigos; por primera vez Playfish dijo que se podían ganar recompensas de desafío por decorar.
- **Maggie Show 2011:** cooking adventure para montar el programa; Sunny Kitchen Stove gratis como recompensa, 3% más rápida que una estufa normal.
- **RC Noir 2011:** cooking adventure narrativa contra Mafia King; Playfish anuncia una recompensa grande de coins, sin cantidad publicada en el post.
- **Recipe Madness / Cookbooks 2011:** trofeos Bronze Tommy, Silver Maggie y Gold Maggie ligados a completar suficientes recetas a tiempo; las recetas dominadas daban boosts de coins, GP o popularity al servirse; completar un cookbook daba +50% velocidad de movimiento a waiters.
- **Ultimate BBQ Party 2011** y **Lounge Bar Competition 2010:** concursos externos de diseño con premios Cooking Cash/Playfish Cash. Se mantienen separados de los logros internos.

Fuentes oficiales:
- https://officialrestaurantcity.wordpress.com/2011/02/09/its-a-fairytale-romance/
- https://officialrestaurantcity.wordpress.com/2011/02/15/my-perfect-valentine-might-be-over-but-the-fun-goes-on/
- https://officialrestaurantcity.wordpress.com/2011/03/08/now-were-in-ireland/
- https://officialrestaurantcity.wordpress.com/tag/challenges/
- https://officialrestaurantcity.wordpress.com/author/dbolland/page/3/
- https://officialrestaurantcity.wordpress.com/2011/09/16/introducing-new-cookbooks-in-restaurant-city-d/
- https://officialrestaurantcity.wordpress.com/2011/08/31/announced-the-winners-of-restaurant-citys-ultimate-bbq-party-competition-d/
- https://officialrestaurantcity.wordpress.com/2010/07/26/announcing-the-lounge-bar-competition-results/

## Limitaciones y conflictos

- No se recuperó el contenido de FAQs del foro Playfish enlazadas por los posts oficiales; allí podían estar las cantidades exactas de tokens, tareas, contadores y recompensas.
- No se recuperó un inventario exhaustivo de Awards ni capturas de la pantalla de premios.
- La progresión de GP de Gamezebo y Wiki difiere sustancialmente; el post oficial del 31-05-2010 confirma un reajuste, pero no permite asignar cada tabla a una build exacta.
- La tabla Wiki de niveles contiene recompensas de ingredientes y desbloqueos de nivel posteriores, pero no está fechada por snapshot exacto.
- Los posts oficiales no publican la cantidad exacta de monedas del reto Mafia King, umbrales de Heart/Paw/country tokens, ni todos los premios de cada reto semanal.
- Las competencias de diseño y los feeds de trofeos tienen destinatarios y monedas distintas; no deben implementarse como una única recompensa de logro.
- No hay evidencia suficiente para afirmar que existiera un sistema genérico de misiones permanentes/daily/weekly como el modelo moderno del schema SQL. Los desafíos oficiales recuperados fueron específicos de campañas/semanas.

## Resultado de la estructuración

- CSV: 45 registros, 14 columnas.
- El CSV distingue awards comunitarios de desafíos/concursos documentados por Playfish.
- Valores no publicados se dejan explícitamente desconocidos.
- No se rellenan las recompensas individuales de awards cuando las fuentes no las indican.
- El esquema SQL de misiones/logros existente se conserva como diseño moderno, no como evidencia del sistema original.

## Próximos pendientes globales

1. Recuperar snapshots de Awards, pantalla de GP y ventanas de retos.
2. Recuperar FAQs del foro Playfish o copias archivadas con pasos y contadores.
3. Determinar build/fecha de las curvas de GP y de cada familia de awards.
4. Completar el catálogo de retos 2009–2012 desde newsletters, fan page y archivos comunitarios.
5. No implementar cifras o contadores provisionales como reglas históricas por defecto.
