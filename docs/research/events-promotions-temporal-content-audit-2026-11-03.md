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


## 14. Segunda ampliación por archivos mensuales y etiquetas (2026-11-03)

Se amplió el CSV de 37 a 61 registros (+24 IDs nuevos), sin duplicar claves. Se recuperaron publicaciones oficiales de enero-junio y septiembre-octubre de 2010, febrero-abril de 2011 y febrero-abril de 2012.

### Hallazgos nuevos
- Enero-febrero 2010: Pirates update con tres recetas limitadas y fechas de aprendizaje separadas (9, 16 y 23 de febrero); Gangster City cross-promotion y layouts guardables; Year of the Tiger/Valentine preparation con Lovely Steak y Sweet Heart Mousse limitadas.
- Abril-junio 2010: secuencia japonesa Hanami/Zen/Sushi y Mystery Crates sociales; segunda parte de Alice in Wonderland con Eat Me/High Tea y Pet Cheshire Cat como premio de dominio; llegada de Mystery Boxes y expiración de objetos seleccionados; actualización Hollywood/Glitz and Glamour.
- Septiembre-octubre 2010: Arabian Nights, Under the Tuscan Sun, Paris/Coffee Bar, Garden Cafe y Oktoberfest; además, Gothic Nightclub como actualización de preparación para Halloween. Se registraron ventanas exactas solo cuando el post las proporciona.
- Febrero-abril 2011: Venice/Pizzeria launch, Airport Week con fecha límite de dominio de Pizzeria al 12 de abril, y transición de Playfish Cash a monedas específicas por juego el 19 de abril.
- Febrero-abril 2012: Theatre Gala, Weather Week, Spring Break, Sugar Shack, Geek Week, April Fools, Space Adventure y Trouble Makers. Las recompensas o nombres de recetas que solo aparecen en imágenes no se inventaron.

### Reglas y correcciones de interpretación
- Se conserva la diferencia entre fecha de publicación, fecha de disponibilidad de tienda y fecha límite para dominar una receta.
- La actualización de Mystery Boxes de junio de 2010 no recibe una fecha de cierre inventada; sí se anotan los objetos que abandonaban la tienda el 13 o 15 de junio.
- Mystery Crates: ocho ítems son un snapshot del post, ya que la fuente dice que el contenido podía variar.
- April Fools se publicó el 26 de marzo; no se fecha el lanzamiento el 1 de abril.
- Los temas semanales de 2012 se incorporan porque el archivo oficial los presenta como actualizaciones semanales, pero no se les atribuyen recompensas o fechas de expiración que el texto no detalla.
- La fecha límite Pizzeria del 12 de abril de 2011 se documenta en Airport Week; First Class Meal permanece como Sunday Special separado.

### Fuentes oficiales nuevas
- Pirates (19 ene. 2010): https://officialrestaurantcity.wordpress.com/2010/01/19/ahoy-mateys-yaargh/
- Gangster City (26 ene. 2010): https://officialrestaurantcity.wordpress.com/2010/01/26/here%C2%B4s-an-offer-you-can%C2%B4t-refuse/
- Year of the Tiger (2 feb. 2010): https://officialrestaurantcity.wordpress.com/2010/02/02/it%C2%B4s-the-year-of-the-tiger/
- Japanese/Sushi and Mystery Crates (21 abr. 2010): https://officialrestaurantcity.wordpress.com/2010/04/21/its-sushi-time/
- Alice in Wonderland part 2 (10 may. 2010): https://officialrestaurantcity.wordpress.com/2010/05/10/down-the-rabbit-hole/
- Mystery Boxes / shop clearance (8 jun. 2010): https://officialrestaurantcity.wordpress.com/2010/06/08/oh-the-possibilities/
- Hollywood update (29 jun. 2010): https://officialrestaurantcity.wordpress.com/2010/06/29/when-i-grow-up-i-wanna-be-famous/
- Archivo septiembre 2010 (Arabian Nights, Tuscany, Paris, Garden Cafe, Oktoberfest): https://officialrestaurantcity.wordpress.com/2010/09/
- Halloween tag / Gothic update (6 oct. 2010): https://officialrestaurantcity.wordpress.com/tag/halloween/
- Venice/Pizzeria, Airport Week y Pets Cafe: https://officialrestaurantcity.wordpress.com/category/weekly-updates/
- Cambio de moneda (19 abr. 2011): https://officialrestaurantcity.wordpress.com/category/special-features/
- Archivo principal 2012: https://officialrestaurantcity.wordpress.com/

### Estado de cobertura
El CSV alcanza 61 registros. La cobertura mensual sigue sin ser demostrablemente exhaustiva: faltan meses completos de 2009, 2010, 2011 y 2012, además de entradas archivadas solo en fan page/foros, imágenes no transcritas, newsletters y algunos Sunday Specials. No se declara el bloque completo.


## 15. Tercera ampliación por archivos de agosto de 2010 y julio-octubre de 2011 (2026-11-03)

El CSV pasó de 61 a **75 registros** (+14 IDs). Se añadieron contenidos de Under the Sea (2010), Bowling Alley y Bazaar (agosto 2010), la secuencia brasileña/australiana/camping/jungla/mall (julio-agosto 2011), Maggie Show, Cookbooks, Future Past, Candy Shop, Haunted House y Dark Forest (septiembre-octubre 2011).

### Hallazgos destacados
- **Under the Sea (31 may. 2010):** Seafood Platter y Softshell Crab Roll eran recetas limitadas; Oyster Farm daba 400 monedas cada cuatro horas. La misma publicación documenta la reforma de turnos/energía, ya registrada en su expediente mecánico.
- **Bowling Alley (10 ago. 2010):** se desbloqueaba gratis al dominar PFC Family Bucket; otras tres recetas abrían funciones adicionales (retorno de entrega, carril extra y estantes). Ingreso anunciado: 500 monedas cada cuatro horas.
- **Bazaar (24 ago. 2010):** actualización temática del bazar oriental y cambio de interfaz; se conservan las recetas y objetos nombrados sin inferir expiraciones.
- **Julio-agosto 2011:** Brazilian BBQ, Jungle, Australia, Camping y Luxury Mall. La aventura Camping ofrecía 250.000 monedas; Bacon-Wrapped Asparagus desbloqueaba un Escalator que aceleraba waiters 20%.
- **Septiembre-octubre 2011:** Maggie Show incluía cámaras coleccionables y una estufa +3% como recompensa de desafío. El 16 de septiembre se lanzó Cookbooks: boosts al servir recetas dominadas y +50% velocidad de camareros al completar un libro. En octubre se lanzó Candy Shop gratis, con progresión por recetas; siguieron Future Past, Haunted House y Dark Forest.

### Criterios
- El lanzamiento de Cookbooks se separa de Recipe Madness, que ya tenía una fila para el evento de desafíos/rotación diaria.
- Dark Forest se añade como evento distinto de la fila previa de retorno de Bleu Vampire Steak: registra el contexto semanal y la promoción de Black Forest Cake en fan page.
- No se asignan fechas exactas de cierre a items descritos como limitados cuando el post no las declara.
- El registro de Under the Sea no duplica la mecánica de energía: solo la enlaza y registra el contenido temporal/estacional.

### Fuentes oficiales nuevas
- Under the Sea (31 may. 2010): https://officialrestaurantcity.wordpress.com/2010/05/31/under-the-sea/
- Bowling tag / Shake Rattle and Bowl (10 ago. 2010): https://officialrestaurantcity.wordpress.com/tag/bowling/
- How Bazaar (24 ago. 2010): https://officialrestaurantcity.wordpress.com/2010/08/24/how-bazaar/
- Archive July-August 2011, including Brazilian BBQ, Jungle, Australia, Camping and Luxury Mall: https://officialrestaurantcity.wordpress.com/author/dbolland/page/3/
- Maggie Show (6 sep. 2011): https://officialrestaurantcity.wordpress.com/2011/09/06/its-the-maggie-show/
- Cookbooks launch (16 sep. 2011): https://officialrestaurantcity.wordpress.com/2011/09/16/introducing-new-cookbooks-in-restaurant-city-d/
- October 2011 archive, including Future Past, Candy Shop, Haunted House and Dark Forest: https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/

### Estado de cobertura
75 registros; bloque todavía parcial. Faltan meses completos de los cuatro años, fan-page/foro/newsletter, y transcripción de imágenes y FAQs. Los anuncios recuperados no demuestran por sí solos un calendario exhaustivo de todas las actualizaciones.


## 16. Cuarta ampliación: diciembre de 2009, febrero-marzo de 2010 y enero-abril de 2012/2011 (2026-11-03)

El CSV pasó de 75 a **80 registros** (+5 IDs únicos).

### Hallazgos nuevos
- **1 dic. 2009:** Holiday update con cuatro recetas limitadas (Latkas, Festive Glazed Ham, Mince Pie, Eggnog), ingredientes Raisins/Orange y expansión de espacio exterior. Las recetas debían aprenderse antes del 5 ene. 2010. Es un grupo distinto de las recetas anunciadas el 8 y 22 de diciembre.
- **16 feb. 2010:** Fairy Tale weekly theme. La publicación confirma la temática y el horario de lanzamiento semanal (miércoles a medianoche GMT); no se transcribieron nombres o expiraciones de objetos no visibles en el texto.
- **16 mar. 2010:** New York theme con Giant Pretzel y Pastrami Sandwich como limited dishes, sin fecha final explícita; se anunció además la conversión de Playfish Cash a monedas.
- **28 abr. 2011:** Smoothie Station gratuita al hablar con el visitante Joe; desafíos de limpieza/decoración y Smoked Salmon Platter. Bean and Mushroom Noodles permanece en su registro Sunday Special separado.
- **18 ene. 2012:** Viking-style week, con recetas auténticas, catálogo y desafíos; no se transcriben premios específicos ausentes del texto.

### Fuentes oficiales nuevas
- Holiday update (1 dic. 2009): https://officialrestaurantcity.wordpress.com/2009/12/01/let-the-festivities-begin/
- Fairy Tale (16 feb. 2010): https://officialrestaurantcity.wordpress.com/2010/02/16/its-a-fairy-tale/
- New York (16 mar. 2010): https://officialrestaurantcity.wordpress.com/2010/03/16/new-york-new-york/
- Smoothie Station (28 abr. 2011) y Viking week (18 ene. 2012): https://officialrestaurantcity.wordpress.com/author/chorna/

### Estado de cobertura
80 registros. La recuperación por meses continúa parcial: se han encontrado meses sin revisión exhaustiva y publicaciones de fan page/foros/newsletters que no están íntegramente preservadas en el blog.


## 17. Quinta ampliación: junio de 2010, agosto de 2011 y enero de 2012 (2026-11-03)

El CSV pasó de 80 a **84 registros** (+4 IDs). Además se enriqueció la fila de Bowling Alley con dos recetas de campeonato mencionadas en la actualización Bazaar de agosto de 2010.

### Hallazgos nuevos
- **14 jun. 2010:** lanzamiento de Lounge Bar. Coco Colada desbloqueaba la estación; Russian Cappuccino, Strawberry Heaven y Tropical Sunrise añadían asiento, empleado y snacks respectivamente.
- **23 jun. 2010:** Saturday Night Fever, con bebidas que ampliaban las funciones del Lounge Bar, Football Stove, Foosball Table (1.700 monedas/4 h) y ventanas de salida de tienda el 27 o 29 de junio.
- **31 ago. 2011:** RC Noir, con desafíos vinculados al Lounge Bar, figurines exclusivos, cooking adventure contra Mafia King y Safe Cracking Arcade.
- **Eco Week (enero 2012):** el post del 18 de enero sobre Viking week recuerda Eco Week como tema anterior. Se añade como registro con mes aproximado y fecha exacta desconocida; no se le atribuyen recompensas no documentadas.
- **Bowling Alley:** la actualización Bazaar también describe Split Pin Taco Meal y Breakfast Meal Deal como recetas de campeonato que desbloqueaban bolas de campeonato, un empleado adicional, pinos de campeonato y +1 GP por cliente. Se amplió la fila existente, sin crear duplicado.

### Fuentes oficiales nuevas
- Lounge Bar launch (14 jun. 2010): https://officialrestaurantcity.wordpress.com/2010/06/14/lounging-around/
- Saturday Night Fever (23 jun. 2010): https://officialrestaurantcity.wordpress.com/2010/06/23/saturday-night-fever/
- RC Noir (31 ago. 2011): https://officialrestaurantcity.wordpress.com/2011/08/31/
- Eco Week, citada como tema anterior a Viking week: https://officialrestaurantcity.wordpress.com/author/chorna/
- Bowling champion meals (24 ago. 2010): https://officialrestaurantcity.wordpress.com/2010/08/24/how-bazaar/

### Estado de cobertura
84 registros. Se mantiene parcial: faltan fechas precisas de Eco Week y cobertura completa de meses con publicaciones no indexadas o preservadas fuera del blog.


## 18. Sexta ampliación: archivos mensuales julio 2010, mayo-julio 2011 y enero-febrero 2012 (2026-11-03)

El CSV pasó de 84 a **101 registros únicos** (+17 IDs). Esta pasada usó archivos mensuales oficiales, no solo resultados de búsqueda.

### Hallazgos nuevos
- **Julio 2010:** Still Got That Groove Thang (tema 60s y Magic Box items con una semana restante); All For One and One For All (Three Musketeers/Versailles), retorno de Magic Boxes por tres días desde el 30 de julio y ampliación a cuatro layouts guardados.
- **Mayo 2011:** Eco Hero Week; Cooking School Week (Jamie Oliver Farfalle Carbonara/Pasta Maker, Moe y Veg Station); College Life Week (Study Shot, Orange Brownies, Study Sandwich Sunday Special y arcades de monedas).
- **Junio 2011:** dos semanas de Grecia (A Feast of Epic Proportions y Greek Getaway, con Panos Kebab Stove desbloqueable); Stars and Stripes para el 4 de julio, con misterio funcional de arcade.
- **Julio 2011:** Texas Gourmet BBQ; The Wizard Returns, primera Cooking Adventure, Golden Squash, Time Twister y Witch's Brew Sunday Special.
- **Enero 2012:** Decorating Heaven/DIY, Eco Week (fechada oficialmente el 12 de enero) y Steam Pop.
- **Febrero 2012:** Korean Dynasty, Tailgate Party y Zoo Week.
- Se crearon filas independientes para Study Sandwich y Witch's Brew como Sunday Specials de 24 horas. No se les asignó fecha de domingo cuando el post solo dice “Sunday”.

### Fuentes oficiales
- Archivo julio 2010: https://officialrestaurantcity.wordpress.com/2010/07/
- Archivo mayo 2011: https://officialrestaurantcity.wordpress.com/2011/05/
- Archivo junio 2011: https://officialrestaurantcity.wordpress.com/2011/06/
- Archivo julio 2011: https://officialrestaurantcity.wordpress.com/2011/07/
- Archivo enero 2012: https://officialrestaurantcity.wordpress.com/2012/01/
- Archivo febrero 2012: https://officialrestaurantcity.wordpress.com/2012/02/

### Corrección de registro previo
La fila existente EVT-2012-ECO-WEEK se corrigió de mes aproximado a fecha exacta 2012-01-12 según el archivo mensual oficial. No se creó una segunda fila.

### Estado
101 registros únicos. Cobertura sigue parcial porque faltan otros meses y canales.


## 19. Séptima ampliación: enero-mayo de 2010 y enero de 2011 (2026-11-03)

El CSV pasó de 101 a **109 registros** (+8 IDs únicos), y se amplió el registro existente de Chinese New Year para reflejar la primera publicación de las recetas de Asia el 25 de enero de 2011.

### Hallazgos nuevos
- **29 ene. 2010:** adelanto de San Valentín con Magical Cupid Statue y Chocolate Fountain, ambos funcionales y generadores de corazones.
- **23 feb. 2010:** Las Vegas week; Chocolate Dream y Lobster Salad son permanentes; Roulette Stove era limitado hasta el 6 de abril (+15% cocina). El post fija el cambio del horario de actualización a jueves 00:00 GMT y un límite de cinco reclamaciones diarias de Gourmet King. También retira Corn on the Cob, Roast Turkey, Gold Heart y Red Heart del pool de Gourmet King, no del menú general.
- **27 abr. 2010:** Mexican week/Cinco de Mayo; Mexican Flan y Tostadas limitadas, Beef Enchiladas permanente; Tortilla Stove (+12%) y Cactus Dispenser (+10% bebidas).
- **5 may. 2010:** Alice in Wonderland part one; Tea Cakes Selection limitada; Drink Me permanente y con efecto de encoger clientes al nivel 10; Pocketwatch Stove +22%.
- **18 may. 2010:** Wedding Week; Canapes y Slice of Happiness limitadas; regalo de Sugar a amigos durante siete días desde el 18 de mayo.
- **25 may. 2010:** Under the Sea part two, con Tasty Chili Crabs permanente y premio de Special Collection; Garlic and Butter Prawns descrita como disponible “por un tiempo”; Treasure Chest para seguir premios de colección.
- **Enero 2011:** Ice Bar Lounge (5 ene.) y Miami Yacht Party/clearance (11 ene.). La oferta Captain's Super Stove llegaba a +28% combinando tres partes, con ventana jueves-sábado; la liquidación afectaba a más de 400 artículos.
- **Reconciliación Asia/CNY 2011:** la publicación del 25 de enero inicia la progresión de Stinky Tofu, Tom Yun Kung, Nasi Lemak y Chicken Adobe; el post del 1 de febrero la presenta dentro del tema Chinese New Year. Se conserva una sola fila de evento con rango 25 ene.–1 feb., sin duplicar las mismas cuatro recetas.

### Fuentes oficiales nuevas
- Enero 2010: https://officialrestaurantcity.wordpress.com/2010/01/
- Febrero 2010: https://officialrestaurantcity.wordpress.com/2010/02/
- Abril 2010: https://officialrestaurantcity.wordpress.com/2010/04/
- Mayo 2010: https://officialrestaurantcity.wordpress.com/2010/05/
- Enero 2011: https://officialrestaurantcity.wordpress.com/2011/01/

### Estado
109 registros. Cobertura todavía parcial: faltan meses del blog y canales de distribución externos, y algunos artículos solo se describen mediante imágenes.


## 20. Octava ampliación: Valentine, Mystery Gifts y cobertura de Japón 2010 (2026-11-03)

El CSV pasó de 109 a **111 registros** (+2 IDs). También se amplió el rango de la fila Japanese theme/Mystery Crates desde el 7 al 27 de abril, ya que el archivo oficial del 27 de abril afirma que Japón llevaba tres semanas en el juego antes de Mexican Week.

### Hallazgos nuevos
- **8 feb. 2010:** promoción de dos Mystery Gifts para quienes jugaran cada día durante esa semana. La publicación no identifica los regalos ni detalla la forma exacta de reclamarlos; se conserva esa incertidumbre.
- **10 feb. 2010:** Love Overload/Valentine's Day. Valentine Cake debía aprenderse antes del 1 de marzo; Love Potion antes del 9 de marzo. La misma publicación eleva el máximo de ingresos offline a 7.000 monedas y modifica el pool de Gourmet King; se separan conceptualmente estas mecánicas de la disponibilidad de recetas.
- **Japón abril 2010:** Hanami empieza el 7 de abril; el post del 27 de abril dice que el tema japonés había durado tres semanas. La fila existente se amplió, sin crear un segundo registro del mismo ciclo.

### Fuentes oficiales
- Mystery Gifts, Love Overload y Fairy Tale: https://officialrestaurantcity.wordpress.com/2010/02/
- Hanami/Japanese theme: https://officialrestaurantcity.wordpress.com/2010/04/
- Mexican Week confirma tres semanas previas de Japón: https://officialrestaurantcity.wordpress.com/2010/04/

### Estado
111 registros. Cobertura mensual todavía parcial; faltan entradas de meses y publicaciones no preservadas o solo accesibles por foros/newsletters.


## 21. Novena ampliación: archivos de julio-noviembre 2009, diciembre 2010 y septiembre-noviembre 2011 (2026-11-03)

El CSV pasó de 111 a **122 registros** (+11 IDs únicos). Además se amplió la fila Halloween 2009 para incluir la segunda actualización oficial del 28 de octubre.

### Hallazgos nuevos
- **Julio 2009:** Ingredients Feed, nueva función social para avisar a amigos qué ingredientes se desean intercambiar; lanzamiento del menú de bebidas tras votación de jugadores.
- **Noviembre 2009:** Autumn/Thanksgiving con Roast Turkey y Pilgrim's Harvest, ambas recetas limitadas hasta el 1 de diciembre a medianoche.
- **Halloween 2009:** el 28 de octubre Playfish anunció una segunda tanda de objetos de Halloween; se añadió esa fecha al registro existente, sin duplicar la campaña.
- **Diciembre 2010:** Victorian Christmas (22 dic.) y Celebrity New Years (29 dic.) son dos temas semanales distintos, separados de Toyshop y Winter Wonderland.
- **Septiembre 2011:** Tutti Frutti Week; el post también anuncia Lemon como ingrediente cultivable permanente y una Maggie figurine que aumenta popularidad.
- **Noviembre 2011:** Restaurant of the Year competition con cierre 20 nov. 18:00 GMT; Patisserie Week; Cozy Family Feast y Hearty Lamb Stew Sunday Special de 24h; Igloo Land.
- Se mantuvo Hearty Lamb Stew como fila Sunday Special separada, sin inventar la fecha del domingo.

### Fuentes oficiales
- Julio 2009: https://officialrestaurantcity.wordpress.com/2009/07/
- Noviembre 2009: https://officialrestaurantcity.wordpress.com/2009/11/
- Octubre 2009 Halloween update: https://officialrestaurantcity.wordpress.com/2009/10/
- Diciembre 2010: https://officialrestaurantcity.wordpress.com/2010/12/
- Septiembre 2011: https://officialrestaurantcity.wordpress.com/2011/09/
- Noviembre 2011: https://officialrestaurantcity.wordpress.com/2011/11/

### Estado
122 registros. El archivo oficial de 2009 comienza en junio y se inspeccionaron junio-agosto para distinguir lanzamientos permanentes de promociones temporales. La cobertura general del bloque sigue parcial porque todavía hay posts mensuales, tags, imágenes y fuentes de comunidad por revisar.


## 22. Décima ampliación: foto social 2009 y temas de Halloween 2010 (2026-11-03)

El CSV pasó de 122 a **126 registros** (+4 IDs). Se amplió además el detalle de Gothic Nightclub (6 oct. 2010).

### Hallazgos nuevos
- **29 jun. 2009:** lanzamiento de la función para fotografiar restaurantes y publicar las imágenes en Facebook.
- **6 oct. 2010:** se amplió el registro Gothic Nightclub con Figsaw Game (1.200 monedas/6 h), Sadacocoa Well (servicio de bebidas 20% más rápido en la oferta de sábado a lunes) y las recetas Coffee Bar Blood Orange Juice/Millionaire Shortbread.
- **13 oct. 2010:** Transylvania Halloween theme, separado del Gothic Nightclub y del cierre de Halloween.
- **26 oct. 2010:** Trick or Treat final Halloween week; Halloween Arcade (750 monedas/6 h) solo viernes por 24 h; Spooky Organ (1.500 monedas/6 h) sábado-lunes; recetas ganadoras del Boo-licious contest. Mystery Boxes siguen en su fila propia para no duplicar el ciclo de colección.
- **3 nov. 2010:** Magic, Mystery and Mayhem / School of Wizardry; Mirror of Gluttony (1.500 monedas/4 h, se rompe tras 15 usos).

### Fuentes oficiales
- Photo feature (29 jun. 2009): https://officialrestaurantcity.wordpress.com/2009/06/
- Halloween tag archive (Gothic, Transylvania, Trick or Treat): https://officialrestaurantcity.wordpress.com/tag/halloween/
- Trick or Treat (26 oct. 2010): https://officialrestaurantcity.wordpress.com/tag/trick-or-treat/
- Magic Mystery and Mayhem (3 nov. 2010): https://officialrestaurantcity.wordpress.com/tag/restaurant-city-blog/

### Estado
126 registros; la cobertura del archivo oficial mejora, pero el bloque no se declara completo hasta revisar tags temáticos y verificar que no falten ventanas de recetas, Sunday Specials o promociones de canales externos.


## 23. Undécima ampliación: segunda tanda navideña 2009 y Outer Space 2010 (2026-11-03)

El CSV pasó de 126 a **128 registros** (+2 IDs únicos). Se amplió también la fila Easter 2010 para anotar la promoción cruzada de Hotel City incluida en el mismo post.

### Hallazgos nuevos
- **15 dic. 2009:** segunda tanda de recetas limitadas de Navidad: Festive Turkey, Yule Log y Festive Hot Chocolate; las tres debían aprenderse antes del 5 de enero de 2010. Se separan de la tanda del 8 de diciembre (Reindeer's Favourite, Gingerbread House y Festive Pudding).
- **23 mar. 2010:** Outer Space week. Zero Gravity Fruit (26 abr.), Meteor Crater Surprise (12 abr.) y Moon Cheese Cake (19 abr.) tenían plazos diferentes; Ray Gun Stove (+25%) y UFO Grill (+8%) salían de tienda el 22 de abril. Hypnotic Artifact añade +1 segundo de paciencia, no acumulable.
- El post Outer Space también documenta el Easter Egg Hunt; esa mecánica social sigue en su fila independiente y no se duplicó.
- El post Easter 2010 del 30 de marzo también promociona Hotel City con ropa de bellboy para avatares; se anotó como cross-promotion en la fila existente.

### Fuentes oficiales
- Gingerbread, Gingerbread, Gingerbread (15 dic. 2009): https://officialrestaurantcity.wordpress.com/2009/12/15/gingerbread-gingerbread-gingerbread-all-the-way/
- Let's Go to Outer Space (23 mar. 2010): https://officialrestaurantcity.wordpress.com/2010/03/23/lets-go-to-outer-space/
- Do You Need an Eggsplanation (30 mar. 2010): https://officialrestaurantcity.wordpress.com/2010/03/30/do-you-need-an-eggsplanation/

### Estado
128 registros; el bloque sigue parcial hasta cerrar la conciliación de los Sunday Specials, tags y referencias comunitarias.


## 24. Duodécima ampliación: corrección de recetas limitadas y regalo Facebook 2010 (2026-11-03)

El CSV pasó de 128 a **129 registros** (+1 ID). Se ampliaron tres filas existentes con detalles de recetas y plazos, sin duplicar las semanas.

### Correcciones y hallazgos
- **Gangster City (26 ene. 2010):** Ham and Cheese Sandwich debía aprenderse antes del 2 de marzo y Pad Thai antes del 9 de marzo. La fuente dice que hubo tres nuevos platos, pero en el texto disponible solo se identifican dos nombres; no se inventa el tercero.
- **Fairy Tale (16 feb. 2010):** Cosmic Bacon Orb debía aprenderse antes del 19 de febrero; Magic Potion antes del 5 de marzo; Rainbow Soup era permanente. Los artículos del tema se liberaban el 17 de febrero a medianoche GMT.
- **Year of the Tiger (2 feb. 2010):** Sweet Heart Mousse vence el 16 de febrero; Lovely Steak el 23 de febrero; Sweet Rice Cake no tiene fecha límite explícita. La actualización también extiende la jornada de los empleados de tres a cuatro horas.
- **5 feb. 2010:** regalo de Chocolate para fans de la página oficial por el sexto cumpleaños de Facebook.

### Fuente oficial
- Archivo febrero 2010: https://officialrestaurantcity.wordpress.com/2010/02/
- Gangster City post: https://officialrestaurantcity.wordpress.com/2010/01/26/here%C2%B4s-an-offer-you-can%C2%B4t-refuse/
- Fairy Tale post: https://officialrestaurantcity.wordpress.com/2010/02/16/its-a-fairy-tale/

### Estado
129 registros. Se sigue contrastando el texto de cada publicación con las filas ya existentes; las listas que solo sobreviven en imágenes se mantienen incompletas.


## 25. Ergänzung zur Japan-/Sushi-Sequenz (2026-11-03)

Es wurde die bestehende Zeile EVT-2010-JAPAN-MYSTERY-CRATES präzisiert, ohne einen neuen Event-Datensatz anzulegen. Die offiziellen Posts vom 7. und 21. April 2010 nennen:
- Hanami-Woche: Miso Soup, Sushi Selection und Green Tea als permanente Rezepte; neue Zutaten Seaweed und Salmon.
- Dritte Japan-Woche: Seaweed Salad und Salmon Handrolls als permanente Rezepte.
- Sushi Bar: gratis al alcanzar Salmon Sashimi nivel 10; permite dos clientes de pie y sirve ocho Royal Dishes, cada uno de nivel 10.
- Mystery Crates: ocho objetos posibles en ese momento, con contenido variable; sistema de hallazgo en restaurantes de amigos y doble publicación en el feed.
- Clearance de una lista de objetos navideños/estacionales hasta el 27 de abril.

Fuente principal: https://officialrestaurantcity.wordpress.com/2010/04/21/its-sushi-time/
Fuente complementaria: https://officialrestaurantcity.wordpress.com/2010/04/


## 26. Decimotercera ampliación: concursos y desafío Fairytale 2011 (2026-11-03)

El CSV pasó de 129 a **132 registros** (+3 IDs únicos).

### Hallazgos nuevos
- **9 dic. 2009:** Festive Decorating Competition, 20 ganadores; entradas hasta el 23 de diciembre a medianoche GMT; ganadores el 8 de enero de 2010. Premios: iPod Touch 8GB al primer puesto, 500 PFC segundo, 250 PFC tercero, 100 PFC puestos 4–10 y 50 PFC puestos 11–20, además de calendario y merchandising.
- **Lounge Bar Competition 2010:** anunciada como abierta el 29 de junio; resultados publicados el 26 de julio. Cuatro categorías y premios de 100–300 Playfish Cash más premios por voto comunitario. El cierre de inscripciones no se encuentra en las publicaciones revisadas y queda desconocido.
- **15 feb. 2011:** Fairytale challenge; puente que transforma clientes en ranas, reto para revertirlo, Apple Tartin desbloquea Sleeping Princess y Princely Fruit Confit la despierta/cambia el objeto. Se separa de la campaña de Valentine Heart Candies del 9 de febrero.

### Fuentes oficiales
- Festive Decorating Competition: https://officialrestaurantcity.wordpress.com/2009/12/09/introducing-our-festive-decorating-competition/
- Lounge Bar competition results: https://officialrestaurantcity.wordpress.com/2010/07/26/announcing-the-lounge-bar-competition-results/
- Lounge Bar competition announced: https://officialrestaurantcity.wordpress.com/2010/06/29/when-i-grow-up-i-wanna-be-famous/
- Fairytale challenge: https://officialrestaurantcity.wordpress.com/2011/02/15/

### Estado
132 registros. El blog oficial se ha recorrido por archivos mensuales y etiquetas relevantes, pero las condiciones completas de los concursos y desafíos que remiten a foros no están recuperadas.


## 27. Decimocuarta ampliación: Italy week y Sunday Specials de marzo 2011 (2026-11-03)

El CSV pasó de 132 a **135 registros** (+3 IDs únicos).

### Hallazgos
- **22 mar. 2011:** Italy Euro Trip week, continuación de Venice, Ireland y Amsterdam, con catálogo para completar Pizzeria y dos nuevos objetos exclusivos semanales en Euro Mystery Boxes (Plum Brother Linguini y red sports car).
- **Dutch Apple Berry Pie:** la publicación del 22 de marzo lo identifica como Sunday Special de la semana anterior; el domingo se registra como 20 de marzo, fecha derivada del calendario.
- **Spaghetti Aglio e Olio:** la misma publicación lo identifica como el Sunday Special de esa semana; el domingo se registra como 27 de marzo, fecha derivada del calendario.
- Se mantienen los dos platos de 24 horas como filas propias, sin confundirlos con el contenido semanal de Pizzeria.

### Fuente oficial
https://officialrestaurantcity.wordpress.com/2011/03/22/italy-you-stole-my-heart/


## 28. Cierre de la pasada del blog oficial (2026-11-03)

### Cobertura de archivo mensual
Se completó la pasada de archivos del blog oficial para el período visible en su índice:
- 2009: junio-diciembre (7 meses). El índice no expone entradas anteriores a junio de 2009.
- 2010: enero-diciembre (12 meses). Octubre se contrastó mediante las etiquetas Halloween/Trick or Treat porque el archivo mensual no fue recuperable directamente en esta consulta.
- 2011: enero-diciembre (12 meses).
- 2012: enero-mayo (5 meses). El último anuncio del archivo es Goodbye Party, 1 de mayo de 2012; retiro anunciado para el 29 de junio de 2012.

Total del intervalo visible revisado: **36 meses**.

### Etiquetas y colecciones temáticas contrastadas
Se contrastaron las etiquetas o archivos de: Halloween, Trick or Treat, Mystery Boxes, Limited Dishes, Challenges, Competition, Pizzeria, Euro Mystery Box, Playfish Cash, Ingredients, Bowling, Restaurant City Blog, Weekly Updates y Sunday Special en búsquedas del blog. Los tags no accesibles como páginas directas se contrastaron por resultados indexados y por sus publicaciones mensuales relacionadas.

### Resultado
- CSV: **135 registros únicos**, 11 columnas.
- No se encontraron más filas nuevas al contrastar la secuencia de Sunday Specials y las etiquetas de Pizzeria/Competition; se añadieron Italy week, Dutch Apple Berry Pie y Spaghetti Aglio e Olio.
- Se registraron eventos, recetas limitadas, promociones, campañas sociales, desafíos, concursos, lanzamientos de funciones/estaciones y rotaciones de Mystery Boxes.
- Se corrigieron duplicaciones potenciales: Asia/CNY 2011 en una sola fila; Japanese theme/Mystery Crates en una sola fila; Halloween 2009 ampliado sin segunda fila; las campañas Gothic, Transylvania, Trick or Treat y Mystery Boxes 2010 separadas por publicaciones y ventanas diferentes.

### Límites que impiden declarar completo todo el bloque
La pasada de blog oficial queda **completada**. El bloque global de eventos/promociones continúa **parcial** porque:
1. Hay catálogos y premios visibles solo en imágenes del blog que no fueron transcritos elemento por elemento.
2. Varias publicaciones enlazan FAQs, reglas de challenges y cooking adventures en foros de Playfish que no se recuperaron íntegramente.
3. Las newsletters contienen ingredientes de Sunday Specials y regalos, pero no se conserva una colección completa de newsletters.
4. Las campañas exclusivas de la fan page de Facebook y algunos regalos de 24 horas no tienen un archivo público íntegro en el blog.
5. Los posts comunitarios, concursos externos y versiones por región/build pueden añadir ventanas o condiciones que no aparecen en el anuncio oficial.

Por lo tanto, queda cerrado el subbloque solicitado de **búsqueda mensual y por etiquetas del blog oficial**, pero no se declara final la reconstrucción de todos los eventos y promociones de Restaurant City.


## 29. Ciclo de recuperación externa: newsletters, fan page y FAQs comunitarias (2026-11-03)

### A. Regalos de fan page recuperados mediante archivo contemporáneo
El CSV pasó de 135 a **141 registros** (+6 IDs). Se documentaron promociones que no estaban individualizadas:
- 25 ene. 2010: Chocolate gratis junto al lanzamiento de Chocolate Chip Cookies.
- 4 mar. 2010: Pumpkin y 500 coins para fans durante Rock Cafe; se reporta un bonus adicional por likes.
- 20–21 abr. 2010: Salmon gratis durante 24h antes de Salmon Surprise.
- 9–10 may. 2010: Wasabi gratis durante 24h para impulsar Sushi Bar/Salmon Sashimi.
- 10 may. 2010: Sugar gratis por unas 20 horas para Drink Me Potion.
- 13–14 oct. 2010: Goth Club Waiter, Almond, 5.000 coins, Chili, Garlic y 9.000 coins; una segunda oferta de Almond. Varios enlaces expiraban en 24h.
- 8 mar. 2011: el post oficial de Ireland Euro Trip también regala Ham; se añadió a la fila existente, no se creó un duplicado.
- 29 mar. 2010: la recopilación de seis regalos (Chicken, Chili, 500 coins, Chocolate Bunny, Orange y Cheese) ya estaba en el CSV; no se duplicó.

Fuentes contemporáneas:
- AOL 25 ene.: https://www.aol.com/2010/01/25/c-is-for-cookie-restaurant-city-adds-chocolate-chip-cookies-to/
- AOL 4 mar.: https://www.aol.com/2010/03/04/restaurant-citys-fan-freebies-of-the-day-500-coins-and-a-pumpk/
- AOL 20 abr.: https://www.aol.com/news/2010-04-20-restaurant-city-free-salmon-ingredient-for-tomorrows-salmon-su.html
- AOL 9 may.: https://www.aol.com/news/2010-05-09-get-free-wasabi-for-being-a-fan-of-restaurant-city.html
- AOL 10 may.: https://www.aol.com/news/2010-05-10-restaurant-city-shrink-your-customers-with-drink-me-potion-re.html
- AOL 14 oct.: https://www.aol.com/news/2010-10-14-restaurant-city-colossal-coin-giveaway-offers-14-000-coins-and.html
- Playfish official Ireland 8 mar.: https://officialrestaurantcity.wordpress.com/category/weekly-updates/

### B. Newsletter: evidencia funcional y límites de recuperación
- Gamezebo documenta que The Restaurant City Times era un newsletter semanal, visible al abrir el juego y accesible desde el mailbox; se utilizaba para recordar objetos especiales y cambios.
- Los posts oficiales del 9 feb. 2011 y 29 mar. 2011 dicen expresamente que el newsletter semanal entregaba un Heart Candy gratis y la lista de ingredientes del Sunday Special, respectivamente.
- El post oficial de Smoothie Station (28 abr. 2011) confirma que Bean and Mushroom Noodles estaba disponible solo 24h GMT el domingo y que sus ingredientes se enviaban por email.
- No se recuperó una colección verificable de emails completos ni adjuntos/listas de ingredientes. No se deben inventar recetas, ingredientes ni horarios a partir del nombre de la newsletter.

Fuentes:
- Gamezebo: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
- Official Valentine 2011: https://officialrestaurantcity.wordpress.com/2011/02/
- Official Smoothie Station: https://officialrestaurantcity.wordpress.com/author/chorna/
- Official Airport Week: https://officialrestaurantcity.wordpress.com/category/weekly-updates/

### C. FAQs y foros: material preservado
- Se localizó una FAQ española comunitaria que enlaza el foro oficial Playfish y compila mecánicas de ingredientes, quiz, Gourmet King, regalos, fan page y emails. Es una traducción/compilación de comunidad, no una FAQ primaria de Playfish.
- La FAQ indica: hasta 3 ingredientes por racha diaria; un ingrediente por quiz correcto; regalos de amigos; crates con intercambio/publicación; fan page y algunos emails; ingrediente por primera visita a cada amigo; ingredientes del mercado; mecanismos de intercambio y bloqueo.
- Gamezebo confirma de forma independiente newsletter semanal en el mailbox, quiz de 10 segundos, un ingrediente aleatorio por respuesta correcta y espera de 24h para siguiente quiz.
- La FAQ española contiene cifras/afirmaciones de otras versiones o épocas (por ejemplo, máximo de 11 empleados y popularidad 50–90). No se incorporan automáticamente a mecánicas ya auditadas y no se usan como evidencia de eventos.
- Los enlaces históricos a foros forum.playfish.com y playfi.sh de Smoothie Station, Ireland, Airport Week y challenges fueron encontrados en publicaciones oficiales, pero la apertura actual falla (cache miss/redirect no recuperable). Los detalles internos de los FAQs de esos retos permanecen no recuperados.

Fuentes:
- FAQ comunitaria española: https://es-restaurantcity.blogspot.com/p/preguntas-frecuentes-de-restaurant-city.html
- Gamezebo: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
- Official User Generated Content (20 nov. 2010): https://officialrestaurantcity.wordpress.com/category/user-generated-content/
- Official Smoothie Station/forum links: https://officialrestaurantcity.wordpress.com/author/chorna/
- Official Pizzeria/Euro Trip/forum links: https://officialrestaurantcity.wordpress.com/tag/pizzeria/

### D. Clasificación de evidencia
- Playfish official posts: primary.
- AOL Games reports from 2010: secondary contemporary reports of links published by the official fan page; the original Facebook claim endpoints are mostly dead, so mark secondary_contemporary, not primary.
- Gamezebo: secondary contemporary guide.
- Spanish FAQ: community translation/compilation, provisional for disputed mechanics.
- Forum links inaccessible today: existence of FAQ confirmed by official link, contents not recovered.

### E. Estado de este ciclo
Se recuperaron siete promociones/gifts individualizados (seis nuevas filas y un regalo añadido a una fila existente), newsletter workflow and community FAQ evidence. No newsletter email corpus or full Playfish challenge FAQ archive was recovered. Este ciclo de búsqueda externa queda documentado como **parcial con límites de archivo**, no como catálogo total de regalos ni recetas dominicales.


## 30. Cierre de búsqueda recuperable de fuentes externas (2026-11-03)

### Contraste adicional de fuentes comunitarias
La página comunitaria Restaurant City Wiki, artículo Ingredients, conserva un snapshot que declara 101 ingredientes disponibles al 8 abr. 2012 y enumera canales de obtención: hasta cinco ingredientes por racha diaria, primera visita a vecinos, quiz, mercado, jardín, Gourmet King, Mystery Crates, regalos de amigos, regalo diario por ser fan de Facebook, enlaces de fan page aproximadamente cada dos días, sección Freebies del foro Playfish y recompensas de subida de nivel. Esta información se clasifica como comunitaria y fechada; no se traslada como regla universal a builds anteriores. En particular, el máximo de cinco contradice la FAQ española/guías más antiguas que hablan de tres; se mantiene la discrepancia versionada.
Fuente: https://restaurantcity.fandom.com/wiki/Ingredients

La guía contemporánea de Gamezebo confirma The Restaurant City Times como newsletter semanal accesible desde el buzón, el quiz diario de 10 segundos y el ingrediente aleatorio por respuesta correcta.
Fuente: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

La entrada oficial User Generated Content del 20 nov. 2010 recomienda registrarse en el foro para reclamar ingredientes/monedas y usar la fan page para ingredientes gratuitos; dice que los freebies de fan page duraban 24h desde su publicación. Fuente: https://officialrestaurantcity.wordpress.com/category/user-generated-content/

### Límite de archivo
Se buscaron variantes de consultas por dominio AOL, Playfish, Gamezebo, Fandom, foros y blog oficial. Los resultados públicos recuperables repiten principalmente los regalos ya incorporados. No apareció un dump verificable de publicaciones completas de Facebook ni un corpus de newsletters. Los enlaces a foros oficiales se conservan como referencias en los posts, pero su contenido no se pudo abrir. Por tanto no se agregan recompensas hipotéticas ni se reconstruyen recetas de Sunday Special sin email/lista original.

### Cierre del ciclo
Se cierra la búsqueda externa **hasta donde llega la evidencia pública recuperable**:
- 141 filas en CSV, seis nuevas filas de regalos AOL y una ampliación del registro Ireland/Ham.
- Newsletter y canales de obtención documentados sin inventar el contenido de emails.
- FAQ comunitaria preservada con clasificación de fuente y advertencia de discrepancias.
- Referencias a FAQs de Playfish registradas, pero su contenido completo sigue no recuperado.

Estado del ciclo: **cerrado por agotamiento de fuentes públicas recuperables; no equivale a catálogo exhaustivo**. El bloque general de eventos/promociones sigue parcial por archivos privados o eliminados, newsletters originales, imágenes de catálogos y contenido de foros no recuperable.
