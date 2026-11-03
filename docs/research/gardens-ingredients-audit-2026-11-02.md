# Auditoría histórica: jardines, cultivos y obtención de ingredientes

**Fecha:** 2026-11-02  
**Alcance:** Restaurant City clásico para Facebook, 2009–2012.  
**CSV:** `database/mechanics/gardens_ingredients_historical.csv`

## 1. Conclusión

El jardín es un sistema de producción pasiva por parcelas. El jugador paga por plantar, debe mantener el riego, espera 48 horas de crecimiento efectivo y cosecha un ingrediente aleatorio. No selecciona el cultivo. Una parcela seca pausa el crecimiento; una planta parcialmente crecida no muere. Una planta madura permanece disponible para cosechar.

El sistema de nueve parcelas se desbloquea progresivamente según nivel. El primer terreno aparece en nivel 6.

## 2. Parcelas y desbloqueos

Gamezebo registra esta secuencia:
- Nivel 6: parcela 1.
- Nivel 13: parcela 2.
- Nivel 18: parcela 3.
- Nivel 22: parcela 4.
- Nivel 24: parcela 5.
- Nivel 26: parcela 6.
- Nivel 28: parcela 7.
- Nivel 30: parcela 8.
- Nivel 32: parcela 9.

El total de nueve parcelas también aparece en guías comunitarias y Wiki. La secuencia exacta se clasifica como secundaria, no como fuente primaria.

## 3. Plantación, riego y crecimiento

- Coste de plantación: 2.000 monedas por parcela.
- El ingrediente que crecerá es aleatorio.
- Tiempo de crecimiento: 48 horas de tiempo efectivamente regado.
- La parcela seca suspende el crecimiento; no se pierde el progreso.
- Las plantas no se marchitan ni mueren.
- Al completar el crecimiento, la planta presenta un efecto brillante y puede cosecharse.
- Cada cosecha entrega un ingrediente.

### Discrepancia del riego

Gamezebo indica que cada clic agrega 3 horas de riego, con un máximo de tres clics (9 horas). La Wiki actual dice que cada clic agrega nueve horas (máximo nueve), lo que es ambiguo y puede ser una redacción imprecisa. Las dos afirmaciones se mantienen separadas. El modelo provisional más coherente con la guía detallada es 3 horas por clic y 9 horas máximas, pero no se eleva a regla histórica universal sin captura de build.

Gamezebo enumera seis etapas visuales con tiempos restantes de 48:00, 38:24, 28:48, 19:12, 9:36 y cosecha. Son intervalos visuales reportados por la guía, no prueba de seis estados internos de servidor.

## 4. Ingredientes cultivables

La lista actual de Garden Plots enumera 16:
Basil, Bayleaf, Coriander, Coffee Beans, Garlic, Ginger, Mint, Oregano, Saffron, Sugar, Tea Leaves, Vanilla, Wasabi, Lemon, Raspberry y Blackberry.

Guías más antiguas enumeran un subconjunto de 13 y no incluyen Lemon, Raspberry ni Blackberry. Es probable que el pool haya cambiado conforme se añadieron ingredientes. No se debe aplicar la lista de 16 a la build inicial de 2009.

## 5. Fuentes alternativas de ingredientes

La Wiki Ingredients enumera:
1. Recompensa diaria por racha de juego: hasta cinco ingredientes aleatorios por día, con ciclo progresivo que se reinicia al faltar un día.
2. Primera visita a cada vecino nuevo: un ingrediente.
3. Food Quiz diario: un ingrediente aleatorio por respuesta correcta.
4. Intercambio de ingredientes entre vecinos.
5. Mercado diario: tres ingredientes aleatorios por monedas; también ofrece catálogo por Cooking Cash.
6. Jardín desde nivel 6.
7. Gourmet King: posibilidad de compartir ingredientes con amigos; el jugador que comparte no reclama su propio ingrediente.
8. Mystery Crates descubiertas por amigos al visitar el restaurante.
9. Regalos gratuitos a amigos: hasta 20 destinatarios por día, con una lista rotativa de ingredientes.
10. Desde 2011, solicitudes de ingredientes a amigos; la Wiki dice que podía recibirse un regalo y una solicitud aceptada por amigo al día.
11. Like a la página de Facebook: un ingrediente diario adicional según la Wiki.
12. Freebies publicados en la fan page y en foros oficiales.
13. Recompensa por subir de nivel: uno o dos ingredientes según nivel y versión.

Estas vías son principalmente evidencia comunitaria. Las promociones/freebies son variables por evento y no deben simularse como una recompensa diaria fija sin fecha.

## 6. Discrepancias de racha diaria

- Wiki actual: 1, 2, 3, 4 y 5 ingredientes según días consecutivos; hasta cinco.
- FAQ española antigua: 1, 2 y hasta 3 ingredientes.
- Wiki afirma que perder un día reinicia la racha.

Probable evolución de la mecánica, pero no se ha localizado el anuncio primario ni la fecha exacta del cambio. Registrar ambos snapshots.

## 7. Mercado de ingredientes

La Wiki actual indica tres ingredientes aleatorios por día, con precios de 2.800 a 5.400 monedas; todos los ingredientes también podrían comprarse con Cooking Cash (4–8, con descuentos ocasionales a 1).

La FAQ española registra precios aleatorios de 3.000 a 5.500 monedas. Guías más antiguas ofrecen rangos aproximados de 2.000 a 5.000 y advierten que eventos podían subir el precio.

El CSV conserva rangos separados por fuente y snapshot. No se debe codificar un único precio fijo.

## 8. Interacción entre vecinos

- Visitar un vecino por primera vez: ingrediente aleatorio.
- Intercambiar: una unidad por otra; no es un regalo.
- Ingredientes bloqueados pueden requerir aprobación.
- Enviar regalos gratuitos es una función diferente del intercambio.
- Regar una parcela ajena puede generar monedas aleatorias; la Wiki Coins especifica parcelas con menos de seis horas de tiempo regado restante.
- Regar la parcela propia no está documentado como recompensa de monedas.

## 9. Logros de cosecha

La Wiki Garden Plots enumera tres hitos asociados a cosechar:
- 10 plantas.
- 50 plantas.
- 200 plantas.

No se encontró en el texto de la fuente el premio exacto de cada logro. Se registra el umbral, no una recompensa inventada.

## 10. Decisiones para la reconstrucción

1. Cada parcela debe guardar estado: locked, empty, planted, growing, dry, mature, harvested.
2. El progreso de crecimiento debe acumular solo tiempo efectivamente regado.
3. El tipo de ingrediente se asigna aleatoriamente al plantar o al cosechar, según el comportamiento observable; la evidencia disponible solo confirma que el jugador no lo conoce hasta la cosecha.
4. El crecimiento no se pierde al secarse.
5. Una planta madura no se degrada.
6. El costo de semilla se representa como 2.000 monedas en el snapshot de referencia, parametrizable por versión.
7. El pool de ingredientes cultivables debe ser versionado.
8. El riego de parcelas ajenas debe tener una condición de recompensa separada de la gestión del propio jardín.
9. Las fuentes diarias, quiz, mercado, regalos, intercambio, freebies y recompensas de nivel son sistemas separados; no consolidarlos en un solo contador de jardín.

## 11. Pendientes

- Capturas del jardín en builds concretas para validar niveles de desbloqueo y riego por clic.
- Fecha exacta en que el pool creció de 13 a 16 o más ingredientes.
- Fecha exacta del cambio de recompensa diaria de tres a cinco ingredientes.
- Evidencia primaria del límite de 20 regalos diarios y de solicitudes dobles desde 2011.
- Valores exactos de las recompensas de los tres logros de cosecha.
- Confirmar si había límites de cosecha/inventario o bloqueos por capacidad.
- Identificar el algoritmo de selección aleatoria y probabilidades por ingrediente/rareza.

## 11A. Evidencia fechada de evolución del pool

El archivo oficial de Playfish publicó el 28 de septiembre de 2011 que Lemon pasaba a poder cultivarse en el jardín como característica permanente. Esto permite fechar al menos una ampliación concreta del conjunto de cultivos: Lemon no debe incluirse automáticamente en una lista atribuida a la primera versión del jardín de 2009. La publicación también explica el mecanismo práctico de plantar una semilla comprada con monedas y esperar a ver si crece un limón.

Fuente: Playfish, archivo de autoría del blog oficial, entrada “Colors, colors, EVERYWHERE!”, 2011-09-28, https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/ (líneas 232–247 de la página archivada).

La publicación oficial es evidencia primaria para la fecha de incorporación de Lemon, pero no demuestra por sí sola la fecha de incorporación de Raspberry o Blackberry ni la composición completa del pool de cosecha en cada build.

## 12. Fuentes

1. Gamezebo, Restaurant City Walkthrough: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
2. Restaurant City Wiki, Garden Plots: https://restaurantcity.fandom.com/wiki/Garden_Plots
3. Restaurant City Wiki, Ingredients: https://restaurantcity.fandom.com/wiki/Ingredients
4. Restaurant City Wiki, Daily Food Quiz: https://restaurantcity.fandom.com/wiki/Daily_Food_Quiz
5. Restaurant City Wiki, Coins: https://restaurantcity.fandom.com/wiki/Coins
6. Restaurant City Wiki, Friends: https://restaurantcity.fandom.com/wiki/Friends
7. FAQ Restaurant City en Español: https://es-restaurantcity.blogspot.com/p/preguntas-frecuentes-de-restaurant-city.html
8. Gameyum, 7 Ways to Get Restaurant City Ingredients: https://www.gameyum.com/other-food-games/66531-cooking-in-restaurant-city-where-to-get-your-ingredients/
9. Funvinyldecals, New development on Restaurant City! Planting!?, 2009-08-29: https://funvinyldecals.wordpress.com/2009/08/29/new-development-on-restaurant-city-planting/
10. Playfish Official Blog, Random Thoughts From Random Street, 2010-02-07: https://officialrestaurantcity.wordpress.com/2010/02/07/random-thoughts-from-random-street/
11. Yahoo/Associated Press, Restaurant City Tips and Cheats, 2009-12-29: https://finance.yahoo.com/news/2009-12-29-restaurant-city-tips-and-cheats-getting-started-guide.html
