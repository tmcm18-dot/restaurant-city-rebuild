# Registro de recuperación de investigación conversacional

**Fecha de corte:** 2026-11-02  
**Repositorio:** `tmcm18-dot/restaurant-city-rebuild`  
**Rama auditada:** `main`  
**Propósito:** recuperar y consolidar investigaciones desarrolladas en conversaciones que todavía no tienen un expediente histórico verificable en el repositorio.

## 1. Criterio de recuperación

Este documento no convierte automáticamente los hallazgos conversacionales en hechos confirmados. Cada bloque debe pasar por estas etapas:

1. Recuperar el resumen y los datos de la investigación anterior.
2. Identificar las fuentes originales y resolver las referencias de conversación a URLs concretas.
3. Contrastar los datos, versiones, fechas y posibles contradicciones.
4. Crear o actualizar archivos estructurados y un informe Markdown.
5. Validar formato, claves, relaciones y cobertura.
6. Subir los archivos a GitHub y comprobar el árbol, los SHA de blobs y los commits.

Estados utilizados:

- **Registrado:** el tema y los hallazgos principales están preservados en este registro; no equivale a verificación documental.
- **Pendiente de fuentes:** faltan URLs, capturas, versiones o contraste suficiente para convertir los hallazgos en evidencia citable.
- **Pendiente de estructurar:** requiere CSV u otro archivo de datos normalizado.
- **En GitHub:** existe un archivo específico y su contenido fue comprobado en la rama auditada.

## 2. Resultado de la auditoría de la rama main

La auditoría del árbol recursivo confirmó la existencia, entre otros, de:

- Catálogo y auditorías de recetas Starter, Main, Dessert y Drink.
- Registro de ingredientes, relaciones receta-ingrediente, niveles de platos y reglas de disponibilidad.
- Registro de eventos y accesos especiales.
- Inventario preliminar de mecánicas.
- Documentación histórica, fuentes, recuperación y comparación de versiones.
- Esquemas SQL de economía/progresión, empleados/clientes, sistemas sociales, inventario, construcción, simulación y otros subsistemas.

La existencia de un esquema SQL no demuestra que las reglas históricas del juego estén verificadas. Los esquemas son modelos de reconstrucción y deben mantenerse separados de los datos históricos.

## 3. Investigaciones conversacionales pendientes de consolidación

| ID | Bloque | Hallazgos conservados en la conversación | Estado |
|---|---|---|---|
| REC-01 | Mejoras y niveles de recetas | Requisitos de nivel 10 por receta, discrepancias GP, prerequisitos, boosts de dominio y Cookbooks. | CSV e informe creados; requisitos individuales parciales; GP por fuente disputados |
| REC-02 | Estaciones especiales | Sushi Bar, Gourmet BBQ Grill, Pizzeria, Coffee Bar, Lounge Bar, Smoothie Station, Candy Shop, Karaoke Bar y Bowling Alley; desbloqueos, cadenas de recetas y recompensas. | Registrado; pendiente de fuentes y CSV |
| REC-03 | Objetos funcionales | Máquinas expendedoras, escaleras mecánicas, estufas, arcades, objetos de evento y bonificaciones de velocidad, popularidad o ingresos. | Registrado; pendiente de fuentes y CSV |
| REC-04 | Ingresos pasivos de objetos | Retro Arcade, Crazy Planets Pinball, Arcadion, Run Out Arcade, Trick or Treat Monster House, Dr Pepper Vending Machine y mediciones comunitarias de tragamonedas y otros objetos. | Consolidación inicial en CSV/informe; pendiente ampliar inventario objeto por objeto y vigencias |
| REC-05 | Jardines y producción | Parcelas, semillas, riego, crecimiento, cosecha, ingredientes cultivables y desbloqueos por nivel. | CSV e informe creados; discrepancias de riego, pool y evolución de recompensas diarias documentadas |
| REC-06 | Economía social | Visitas a vecinos, recompensas, riego de jardines ajenos, recolección de basura, intercambios, regalos y cajas misteriosas. | Visitas, ayuda, basura, riego, intercambio, regalos y cajas registrados en los expedientes de economía y jardín; topes y versiones pendientes |
| REC-07 | Empleados y energía | Contratación, máximo reportado de empleados, roles Chef/Waiter/Janitor, estados de energía, alimentos, descanso y regalos de energía. | Informe y CSV creados; pendiente ampliar regalos de energía y verificar parámetros por build |
| REC-08 | Descanso y camas | Gamezebo registra recuperación 3x; Wiki Worker Energy aproximadamente 5 segundos recuperados por segundo; Playfish anunció la eliminación del descanso el 2010-05-31 y redefinió las camas como bonificaciones de velocidad de trabajo. | Informe y CSV creados; diferencia 3x/5x sigue abierta para el sistema anterior |
| REC-09 | Clientes y servicio | Llegada, selección de asiento, pedido, cocina, entrega, consumo, retiro de platos, abandono, baños y arcades durante la espera. | Informe y CSV creados; discrepancias de arcade y baños abiertas |
| REC-10 | Tiempos de servicio | Mediciones comunitarias de 2009: cocinar 16 s, comer 27 s, espera 11 s, acciones de camarero y desplazamiento. | Informe y CSV creados; medidas identificadas como experimento comunitario de 2009, build exacta pendiente |
| REC-11 | Popularidad | Diferencia entre +/−0,01 y +/−0,1 por cliente; cambios mientras el jugador está conectado; límite reportado de 50 y objeto especial que podría ampliarlo. | Informe y CSV creados; +/−0,01 Gamezebo frente a +/−0,1 Wiki, aún disputado |
| REC-12 | Economía y Gourmet Points | 2 monedas por plato completado y retirado; GP por nivel de plato; GP por dominio; progresión del restaurante; ingresos offline. | CSV e informe creados; deltas de GP por plato y mejora siguen disputados |
| REC-13 | Progresión de GP | Wiki y Gamezebo muestran escalas distintas de GP por nivel de plato y por mejora de receta. | Discrepancia registrada; pendiente de CSV por fuente |
| REC-14 | Ingresos offline | Se reporta acumulación de ingresos durante desconexión, pero no hay fórmula confirmada, límites ni reglas de energía verificadas. | Anuncios oficiales confirman tope offline de 7.000 monedas en febrero 2010 y máquinas acumulando offline desde mayo 2010; fórmula total pendiente |
| REC-15 | Premios, logros, desafíos y progresión | Awards por hitos acumulativos; niveles por Gourmet Points; desafíos temporales, cookbook mastery y concursos comunitarios con recompensas distintas. | CSV e informe creados; thresholds comunitarios, curvas GP incompatibles y FAQs de foro pendientes; no equivale al sistema moderno de misiones del schema |

## 4. Datos concretos recuperados para guiar la verificación

### 4.1 Recetas y mejoras

Se conservaron estos ejemplos de requisitos reportados para el nivel 10:

- Garlic and Butter Prawns: 10 Prawn, 10 Garlic, 10 Lemon, 10 Butter.
- Miso Soup: 10 Seaweed, 10 Beans, 10 Tofu, 10 Water.
- Chili con Carne: 10 Chili, 10 Beans, 10 Rice.
- Yakibuta Ramen: 10 Noodles, 10 Pork, 10 Onion.
- Tiramisu: 10 Egg, 10 Cream, 10 Coffee Beans.
- Fritto Misto: 10 Lamb, 10 Lobster, 10 Carrot, 10 Mushroom.
- Cafe Viennois: 20 Coffee Beans, 10 Sugar, 10 Cream.
- Rainbow Sushi: 20 Tuna, 10 Rice.
- Texas Barbecued Brisket: 20 Beef, 10 Sugar, 10 BBQ Sauce.
- Key Lime Pie: 10 Lime, Egg, Milk, Cream (cantidades individuales por confirmar).
- Carolina Pulled Pork: 10 Pepper, 10 Salt, 10 Pork, 10 Cabbage.
- Full English: 10 Bacon, 10 Sausage, 10 Egg, 10 Mushroom.
- Mapo Tofu: 10 Tofu, 10 Rice, 10 Chili.
- Coco Colada: 10 Pineapple, 10 Coconut, 10 Cherry.
- Kiwi Twist: 10 Kiwi, 10 Sugar, 10 Lime, 10 Mint.
- Pink Lemonade: 10 Strawberry, 10 Lemon, 10 Lime.
- Frappe Mocha: 10 Coffee Beans, 10 Ice, 10 Chocolate, 10 Cream.

Estos datos son una cola de cotejo, no un catálogo de requisitos validado. Deben guardarse con fuente, versión, nivel, unidad y estado. No asumir que todos los niveles intermedios requieren diez unidades.

### 4.2 Estaciones especiales

Hallazgos conversacionales que requieren expediente individual:

- **Sushi Bar:** desbloqueo reportado al dominar Salmon Sashimi; ocho platos; ingreso reportado de 400 monedas cada 4 horas.
- **Gourmet BBQ Grill:** asociado al dominio de Ultimate Potato Salad; varias cadenas de recetas y recompensas.
- **Pizzeria:** cadenas de Pizza Vegetariana, Fritto Misto y Tartufo; Pizza Prosciutto e Funghi limitada en 2011.
- **Coffee Bar:** introducido en septiembre de 2010; desbloqueos asociados a recetas y máquinas de café; bonificaciones de velocidad y propinas.
- **Lounge Bar:** asociado a Coco Colada; recetas que desbloquean asientos, dispensadores y bonificaciones.
- **Smoothie Station:** estación gratuita reportada con diez recetas y recompensas por dominio.
- **Candy Shop:** anuncio oficial reportado en octubre de 2011; ingresos periódicos y recompensas de recetas.
- **Karaoke Bar:** diez recetas reportadas y período limitado de aprendizaje.
- **Bowling Alley:** anuncio oficial reportado en agosto de 2010; desbloqueo tras dominar P.F.C. Family Bucket e ingreso periódico reportado.

No asumir que todas las estaciones tenían el mismo método de adquisición ni que todas las recompensas estuvieron disponibles durante todo el período 2009–2012.

### 4.3 Objetos e ingresos pasivos

Se conservaron como referencias de investigación:

- Fuentes oficiales reportadas: Retro Arcade Machine (30 monedas cada 15 minutos), Crazy Planets Pinball (80 cada hora), Arcadion (1.000 cada 4 horas), Run Out Arcade (1.800 cada 4 horas), Trick or Treat Monster House (1.000 cada 4 horas) y Dr Pepper Vending Machine (300 cada 4 horas).
- Mediciones comunitarias reportadas: Slot Machine (400/4 h), Lucky 7 Slot Machine (600/4 h), Wishing Well (500/4 h), Oyster Farm (400/4 h), Pet Society Claw Machine (600/4 h), Toy Egg Machine (700/4 h), Dance Arcade (850/4 h), Neon Sushi Bar (1.500/4 h), Piñata (300/1 h) y otros.

Las cifras comunitarias no deben promoverse a confirmadas sin corroboración. Los objetos con ingresos periódicos deben distinguirse de las máquinas que entregan monedas por uso y se rompen tras cierto número de usos; podrían representar modos, objetos o versiones diferentes.

### 4.4 Jardines y economía social

Datos reportados para cotejo:

- Primera parcela en nivel 6; hasta nueve parcelas, con desbloqueos reportados en niveles 6, 13, 18, 22, 24, 26, 28, 30 y 32.
- Costo reportado de 2.000 monedas por semilla.
- Crecimiento reportado de 48 horas efectivamente regadas.
- Diferencia entre fuentes sobre duración agregada por riego: 3 horas frente a 9 horas.
- Se reportan cosechas de un ingrediente y pausas del crecimiento cuando la parcela queda seca.
- Otras fuentes de ingredientes reportadas: ingreso diario consecutivo, quiz, visitas iniciales a vecinos, mercado diario, intercambios y Gourmet King.
- Visitas, recolección de basura, riego de jardines vecinos y clics en árboles aparecen como fuentes de monedas.

Las cantidades, límites diarios, horarios de reinicio y tablas de desbloqueo requieren fuente individual y versionado.

### 4.5 Empleados y energía

Datos reportados para cotejo:

- Máximo de nueve empleados y desbloqueos progresivos por nivel.
- Roles principales: Chef, Waiter y Janitor.
- Energía inicial reportada: cuatro horas.
- Estados de energía y umbrales descritos por Gamezebo.
- Alimentos estándar reportados: Water 25%, Apple 50%, Banana 75%, Sandwich 100%; los tiempos y precios deben verificarse por versión.
- Descanso: discrepancia 3x frente a aproximadamente 5x.
- Camas especiales: aceleración reportada de hasta 25%, fórmula de aplicación pendiente.
- Regalos sociales de energía: límite reportado de veinte amigos por día.

### 4.6 Clientes, servicio y economía

Datos reportados para cotejo:

- Ciclo de cliente: llegada, asiento, pedido, preparación, entrega, consumo, retiro de plato y salida.
- Recompensa reportada: dos monedas por plato completado y plato retirado, independientemente del nivel del plato.
- Popularidad: discrepancia entre +/−0,01 y +/−0,1 por cliente satisfecho/insatisfecho.
- GP por nivel de plato: tabla de Wiki y escala Gamezebo no coinciden.
- GP por mejora de receta: tabla de Wiki y Gamezebo difieren por un factor aparente de diez en varios niveles; requiere comprobar unidades, versión y transcripción.
- Ingresos offline: existencia reportada, fórmula y límites desconocidos.

## 5. Fuentes y trazabilidad

En las conversaciones anteriores se utilizaron identificadores de resultados de búsqueda y páginas abiertas, por ejemplo referencias internas con prefijos `turn...`. Esos identificadores no son URLs permanentes ni pueden funcionar como citas dentro de este repositorio.

Antes de cerrar cada bloque se debe recuperar la URL canónica, título, autor/editor, fecha de publicación o captura, fecha de consulta y tipo de fuente:

- Primaria: anuncio o publicación oficial de Playfish/EA.
- Preservación: archivo o copia con procedencia identificable.
- Secundaria: guía contemporánea, prensa o documentación de terceros.
- Comunitaria: Wiki, foro, blog o medición de jugadores.
- Experimental: prueba directa de cliente/build, con versión y procedimiento.
- Inferida: deducción que debe mantenerse separada de los hechos observados.

No atribuir una cifra a una build concreta sin evidencia.

## 6. Orden recomendado de consolidación

1. Empleados, energía, descanso y camas.
2. Clientes, ciclo de servicio y popularidad.
3. Economía, monedas, GP e ingresos offline.
4. Jardines, cultivos y economía social.
5. Estaciones especiales y cadenas de desbloqueo.
6. Objetos funcionales e ingresos pasivos.
7. Requisitos de mejora de recetas y reconciliación de niveles.

## 7. Regla de cierre

Un bloque solo puede marcarse como **completo** cuando:

- Existe informe Markdown con metodología, fuentes y discrepancias.
- Existen CSV cuando hay datos tabulares.
- Las filas tienen claves estables y estados de verificación.
- Los archivos pasan controles de formato, duplicados y campos obligatorios.
- El commit de GitHub fue creado y el árbol de `main` confirma los archivos y sus tamaños/SHA.

Hasta entonces, el estado debe permanecer como pendiente o parcial.


## 8. Actualización de consolidación: empleados y energía

Se incorporaron y verificaron en `main`:

- `database/mechanics/employees_energy_historical.csv`
- `docs/research/employee-energy-audit-2026-11-02.md`

El anuncio oficial Playfish del 2010-05-31 resuelve la aparente contradicción temporal: elimina el descanso y la alimentación, introduce aperturas de hasta 24 horas y convierte las camas en bonificaciones de velocidad de trabajo (cama roja +0,5%, cama de jengibre +1%, no acumulables). La discrepancia entre la tasa antigua 3x (Gamezebo) y aproximadamente 5x (Wiki) permanece abierta.

El CSV separa el sistema anterior del cambio de 2010 y mantiene provisionales los valores de guías secundarias/comunitarias. No se ha declarado el bloque completamente cerrado: faltan capturas o prueba de cliente para resolver la tasa 3x/5x, verificar el cambio posterior de turnos y ampliar la evidencia sobre regalos de energía.


## 9. Actualización de consolidación: clientes, servicio y popularidad

Se incorporaron y verificaron en `main`:

- `database/mechanics/customers_service_popularity_historical.csv`
- `docs/research/customer-service-popularity-audit-2026-11-02.md`

El CSV conserva 30 hallazgos, cada uno con URL, tipo de fuente, alcance temporal y estado. Se documentaron las discrepancias:
- popularidad +/−0,01 (Gamezebo) frente a +/−0,1 (Wiki);
- recompensa/penalización asociada a uso de baños;
- clientes que usan arcades y luego esperan asiento frente a clientes que abandonan sin comer ni puntuar.

Los tiempos de 16 s cocina, 27 s consumo, 11 s espera sentado, 2 s servicio, 2 s limpieza y 3 s por cuatro pasos se atribuyen expresamente a pruebas comunitarias publicadas el 2009-05-08. Las capacidades de 3 mesas por cocinero y 6 por camarero son cálculos derivados, no límites rígidos.

El bloque queda **parcialmente consolidado**, no cerrado. Faltan prueba de cliente o capturas comparables, historial de revisiones Wiki y evidencia primaria para resolver los deltas de popularidad, baños y arcades.


## 10. Actualización de consolidación: economía, GP e ingresos offline

Se incorporaron y verificaron en `main`:

- `database/mechanics/economy_gp_offline_historical.csv`
- `docs/research/economy-gp-offline-audit-2026-11-02.md`

El expediente registra 52 hallazgos estructurados. Fuentes primarias Playfish confirman:
- hasta 7.000 monedas en modo offline (anuncio del 2010-02-10, condicionado por eficiencia y popularidad);
- máquinas arcade con capacidad y temporizador fijo, que acumulan monedas offline (2010-05-31);
- turnos seleccionables de hasta 24 horas y bonus por regresar a tiempo;
- Oyster Farm con 400 monedas cada 4 horas;
- Crazy Planets Pinball y Deep Sea Arcade daban una moneda por uso en el anuncio de diciembre de 2009;
- Wishing Well entregaba una moneda por uso.

Las tablas de GP por plato y GP por mejora difieren entre Gamezebo y Wiki. Se conservaron como disputadas. La visita simple a vecinos y la ayuda a catástrofes se modelaron como acciones diferentes.

El bloque queda **parcialmente consolidado**. Falta verificar la fórmula total de ingresos offline, los topes posteriores a mayo de 2010, las recompensas diarias por acciones sociales y las tablas GP por build.


## 11. Actualización de consolidación: jardines, cultivos e ingredientes

Se incorporaron y verificaron:
- `database/mechanics/gardens_ingredients_historical.csv`
- `docs/research/gardens-ingredients-audit-2026-11-02.md`

El CSV contiene 40 hallazgos. Se registraron desbloqueos de nueve parcelas (niveles 6, 13, 18, 22, 24, 26, 28, 30 y 32), coste de 2.000 monedas por semilla, 48 horas de crecimiento regado, pausa por sequía y cosecha aleatoria de un ingrediente.

Discrepancias conservadas:
- Gamezebo: 3 horas por clic de riego, hasta 9 horas; Wiki actual: redacción que puede leerse como 9 horas por clic.
- Racha diaria: FAQ antigua hasta 3 ingredientes; Wiki actual hasta 5.
- Mercado: rangos 2.800–5.400 y 3.000–5.500 monedas según fuente.
- Pool de cultivos: guía antigua de 13 ingredientes y lista Wiki actual de 16.

El bloque queda **parcialmente consolidado**. Faltan capturas de builds para fechar las evoluciones del jardín, el algoritmo de cultivo y las probabilidades de cada ingrediente, y los premios exactos de los hitos de cosecha.


## 9. Actualización de consolidación: Food Quiz y Gourmet King

Se incorporaron y verificaron en `main`:

- `database/mechanics/food_quiz_gourmet_king_historical.csv`
- `docs/research/food-quiz-gourmet-king-audit-2026-11-02.md`

Food Quiz: pregunta diaria, tres opciones, diez segundos y un ingrediente aleatorio por respuesta correcta. El banco comunitario preservado por la Wiki se mantiene separado por secciones/ediciones y no se toma como dump del servidor.

El anuncio oficial Playfish del 2009-12-01 confirma que Gourmet King es una mecánica social: el descubridor publica el premio en el feed y no reclama su propia publicación; obtiene recompensas al seguir publicaciones de amigos. La frecuencia de aparición y la caducidad exacta de los posts siguen sin fuente primaria.

Estado: CSV e informe creados; falta catálogo fechado completo de preguntas/recompensas y evidencia de spawn/cooldown.


## 12. Actualización de consolidación: eventos, promociones y contenido temporal

Se incorporaron:
- `database/events/events_promotions_historical.csv`
- `docs/research/events-promotions-temporal-content-audit-2026-11-03.md`

El CSV contiene 37 registros respaldados por anuncios oficiales de Playfish. Incluye recetas con fecha límite de aprendizaje, objetos estacionales, Easter Hunt, Halloween Mystery Boxes, Good Spirits, Heart Candies, recompensas por dominio, Sunday Specials, concursos externos y promoción de cierre.

Regla histórica importante: varias recetas temporales debían aprenderse al menos a nivel 1 antes de la fecha límite; una vez aprendidas podían mejorarse después. Por tanto, el vencimiento del evento no equivale a eliminar una receta ya aprendida.

Se documentan ventanas confirmadas: Corn on the Cob/Apple Pie (hasta 2009-12-01); recetas navideñas (hasta 2010-01-05); recetas de Pascua 2010 (hasta 2010-04-26); Halloween Mystery Boxes (2010-10-26 a 2010-11-16); Good Spirits (2010-11-04 a 2010-11-09); Heart Candy challenge de San Valentín 2011 (umbrales y cierre desconocidos).

Estado: **parcial**. El archivo no cubre exhaustivamente los eventos 2009–2012. Pendientes: Navidad 2010/2011, San Patricio, Año Nuevo, todos los Sunday Specials, campañas newsletter/fan page y fechas de cierre faltantes. Los concursos externos se mantienen separados de las misiones internas.


## 13. Ampliación de eventos por mes y etiquetas (2026-11-03)

Se amplió `database/events/events_promotions_historical.csv` de 23 a **37 registros** con 14 IDs nuevos. Se revisaron etiquetas y archivos oficiales de Playfish para noviembre/diciembre 2010, enero/marzo/abril 2011, septiembre–noviembre 2011 y diciembre 2011.

Nuevos temas estructurados: Candy Factory, Christmas Toyshop, Winter Wonderland/Karaoke, desafío Miami Resort de Lt Sugar Cane, Ireland Euro Trip, aniversario de dos años, Garden of Hope (campaña solidaria Japón), Amsterdam tokens/Euro Mystery Box, Recipe Madness y rotación diaria de boutique, Spicy Quest, Swiss Holiday Getaway, Countdown to 2012 y tres Sunday Specials con nombre (Pomegranate Juice, First Class Meal, Bean and Mushroom Noodles).

No se encontró confirmación de que Ireland week fuera un evento St Patrick; no se le asignó esa etiqueta. Las fechas de First Class Meal y Bean and Mushroom Noodles se derivan del domingo de la semana anunciada y están marcadas como calculadas.

El estado del bloque sigue **parcial**: faltan campañas y recetas temporales por recuperar y no se ha demostrado cobertura exhaustiva de 2009–2012.


## 14. Ampliación de eventos y contenido temporal: segunda pasada (2026-11-03)

Se actualizó el expediente de eventos de 37 a 61 registros (+24 IDs), sin duplicar claves existentes. La nueva pasada incorporó Pirates 2010 con recetas limitadas y fechas de aprendizaje; Gangster City cross-promotion/layouts; Year of the Tiger y recetas de preparación de San Valentín; Japanese theme/Mystery Crates; Alice in Wonderland part two; Mystery Boxes y clearance; Hollywood/Glitz and Glamour; Arabian Nights, Under the Tuscan Sun, Paris/Coffee Bar, Garden Cafe, Oktoberfest y Gothic/Halloween 2010; Venice/Pizzeria, Airport Week y transición monetaria Playfish Cash/Cooking Cash en 2011; Theatre, Weather Week, Spring Break, Sugar Shack, Geek Week, April Fools, Space Adventure y Trouble Makers en 2012.

Las fechas de expiración, disponibilidad o unlock solo se fijaron cuando el post las declara. Las fechas calculadas por semana o calendario están señaladas. Las recompensas presentes únicamente en imágenes o páginas externas no transcritas permanecen sin especificar.

Estado: parcial. El archivo oficial aún no fue revisado de forma exhaustiva mes por mes para todos los años, y las campañas de fan page, newsletters, foros y posts con imágenes no transcritas siguen pendientes.


## 15. Tercera ampliación de eventos y contenido temporal (2026-11-03)

El CSV de eventos se amplió de 61 a **75 registros** (+14 IDs únicos). Nuevos datos: Under the Sea y recetas limitadas (2010); Bowling Alley con desbloqueo por dominio e ingreso cada cuatro horas; Bazaar; semanas Brazilian BBQ, Jungle, Australia, Camping y Luxury Mall (2011); Maggie Show; lanzamiento de Cookbooks; Future Past; lanzamiento de Candy Shop; Haunted House y Dark Forest.

Se mantuvieron separados el lanzamiento de Cookbooks y Recipe Madness; la semana Dark Forest y el retorno de Bleu Vampire Steak; y la mecánica de energía del contenido temporal de Under the Sea. Las fechas de cierre no se inventaron cuando la fuente no las declara.

Estado: parcial; no se ha probado cobertura mensual exhaustiva de 2009–2012.


## 16. Cuarta ampliación de eventos (2026-11-03)

El CSV pasó de 75 a **80 registros** (+5 IDs únicos). Se añadieron Holiday limited dishes del 1 dic. 2009; Fairy Tale (feb. 2010); New York y sus dos recetas limitadas (mar. 2010); lanzamiento gratuito de Smoothie Station (abr. 2011); y Viking week (ene. 2012). Las fechas de cierre no indicadas se mantienen desconocidas y Bean and Mushroom Noodles continúa separado como Sunday Special.

Estado: parcial; no se ha demostrado cobertura completa de los meses ni de canales externos al blog oficial.


## 17. Quinta ampliación de eventos (2026-11-03)

El CSV pasó de 80 a **84 registros** (+4 IDs). Se añadieron Lounge Bar launch y Saturday Night Fever (junio 2010), RC Noir (agosto 2011) y Eco Week (enero 2012, mes aproximado y fecha exacta desconocida). La fila de Bowling Alley existente se amplió con sus dos champion meals y sus desbloqueos, sin duplicar el registro.

Estado: parcial; se preservan explícitamente fechas aproximadas o desconocidas.


## 18. Sexta ampliación de eventos (2026-11-03)

Se revisaron directamente los archivos mensuales de julio 2010, mayo-julio 2011 y enero-febrero 2012. Hallazgos: 60s/Magic Boxes y Three Musketeers (2010); Eco Hero, Cooking School, College Life, dos semanas de Grecia, Stars and Stripes, Texas BBQ y Wizard Returns (2011); DIY, Eco Week, Steam Pop, Korean Dynasty, Tailgate Party y Zoo (2012). Se añadieron Sunday Specials Study Sandwich y Witch's Brew como registros separados de 24 horas sin inventar fecha dominical.

La fecha de Eco Week 2012 se corrigió a 12 de enero a partir del archivo oficial, actualizando la fila existente y sin duplicarla.

Estado: parcial; se deben revisar los meses restantes y canales externos al blog.


## 19. Séptima ampliación de eventos (2026-11-03)

Se amplió el CSV de 101 a **109 registros** (+8 IDs únicos): Valentine functional preview, Vegas Baby/Gourmet King update, Mexican Week, Alice part one, Wedding Week, Under the Sea part two, Ice Bar Lounge y Miami Yacht Party/clearance. La fila Chinese New Year existente se amplió para incluir la primera publicación de las cuatro recetas de Asia el 25 de enero de 2011 y su continuación del 1 de febrero, sin duplicar el conjunto de recetas.

Estado: parcial; faltan meses y canales externos.


## 20. Octava ampliación de eventos (2026-11-03)

El CSV pasó de 109 a **111 registros** (+2 IDs): Daily login Mystery Gifts y Love Overload/Valentine's Day. La fila Japanese theme/Mystery Crates se amplió a 7–27 de abril de 2010, respaldada por el post del 27 de abril que dice que Japón llevaba tres semanas.

Estado: parcial.


## 21. Novena ampliación de eventos (2026-11-03)

El CSV pasó de 111 a **122 registros** (+11 IDs): Ingredients Feed y Drinks Menu launch (2009); Autumn/Thanksgiving limited dishes (2009); Victorian Christmas y Celebrity New Years (2010); Tutti Frutti (2011); Restaurant of the Year competition, Patisserie Week, Cozy Family Feast, Hearty Lamb Stew Sunday Special e Igloo Land (2011). La fila Halloween 2009 se amplió con la segunda actualización del 28 de octubre, sin duplicar.

Estado: parcial.


## 22. Décima ampliación de eventos (2026-11-03)

El CSV pasó de 122 a **126 registros** (+4 IDs): photo sharing feature (jun. 2009), Transylvania Halloween (oct. 2010), Trick or Treat final week (oct. 2010) y School of Wizardry (nov. 2010). También se amplió Gothic Nightclub con los efectos funcionales y recetas descritos por la publicación oficial.

Se mantuvieron separados Gothic, Transylvania, Trick or Treat y Halloween Mystery Boxes para no fusionar actualizaciones distintas dentro de una misma campaña.

Estado: parcial; quedan tags y Sunday Specials por contrastar.


## 23. Undécima ampliación de eventos (2026-11-03)

Se amplió el CSV de 126 a **128 registros** (+2 IDs): segunda tanda de recetas navideñas (15 dic. 2009) y Outer Space week (23 mar. 2010). La fila Easter 2010 se enriqueció con la promoción cruzada Hotel City. Los plazos distintos de las tres recetas espaciales y la expiración de Ray Gun Stove/UFO Grill quedaron diferenciados.

Estado: parcial.


## 24. Duodécima ampliación de eventos (2026-11-03)

Se añadió Facebook sixth birthday free Chocolate (5 feb. 2010) y se ampliaron las filas existentes Gangster City, Fairy Tale y Year of the Tiger con recetas limitadas, fechas de unlock y extensión del turno de empleados a cuatro horas. No se creó un tercer plato de Gangster City porque el texto disponible solo permite identificar dos.

Estado: parcial.


## 25. Precisión de la secuencia japonesa de 2010 (2026-11-03)

Se enriqueció la fila existente Japanese theme/Mystery Crates con los cinco platos permanentes identificados en los posts de 7 y 21 de abril, los dos clientes simultáneos del Sushi Bar, los ocho Royal Dishes de nivel 10, el unlock gratuito al nivel 10 de Salmon Sashimi y el snapshot variable de ocho objetos de Mystery Crates. No se duplicó la campaña japonesa.


## 26. Decimotercera ampliación de eventos (2026-11-03)

Se añadieron Festive Decorating Competition (2009), Lounge Bar Competition (2010; cierre de inscripción desconocido) y Fairytale challenge/frog bridge (15 feb. 2011). Se mantuvieron diferenciados los concursos externos de las promociones de tienda y de las campañas de recetas.

Estado: parcial por condiciones de foros y detalles de imágenes aún no recuperados.


## 27. Decimocuarta ampliación de eventos (2026-11-03)

Se añadieron Italy Euro Trip week y dos Sunday Specials de marzo de 2011: Dutch Apple Berry Pie (domingo 20, fecha derivada) y Spaghetti Aglio e Olio (domingo 27, fecha derivada). El post del 22 de marzo identifica ambos platos y su relación temporal con la semana anterior/actual.

Estado: parcial.


## 28. Cierre de la pasada del blog oficial (2026-11-03)

Se completó la revisión de los archivos mensuales visibles del blog oficial entre junio de 2009 y mayo de 2012 (36 meses: 7 meses de 2009, 12 de 2010, 12 de 2011 y 5 de 2012) y la contrastación de etiquetas temáticas relevantes. Octubre 2010 se contrastó por etiquetas Halloween/Trick or Treat, ya que el archivo mensual no fue recuperable directamente.

Resultado final de esta pasada: 135 registros únicos en el CSV. La pasada del blog oficial queda cerrada. El bloque global continúa parcial por imágenes no transcritas, newsletters, FAQs/foros, fan page y promociones efímeras sin archivo completo.


## 29. Ciclo de recuperación externa: fan page, newsletters y FAQs (2026-11-03)

El CSV pasó de 135 a **141 registros** (+6 IDs). Se añadieron promociones contemporáneas AOL: Chocolate (25 ene. 2010), Pumpkin + 500 coins (4 mar.), Salmon (20 abr., 24h), Wasabi (9 may., 24h), Sugar para Drink Me (10 may., ~20h), y la tanda Transylvania (13–14 oct.; Goth Club Waiter, Almond, 5.000 coins, Chili, Garlic, 9.000 coins). El regalo Ham del 8 mar. 2011 se incorporó a la fila Ireland existente. La ronda de seis regalos del 29 mar. 2010 ya estaba registrada y no se duplicó.

Se documentó el newsletter semanal The Restaurant City Times, la evidencia oficial de ingredientes Sunday Special enviados por email, la Heart Candy gratis de Valentine y la FAQ española comunitaria. Los enlaces a foros oficiales existen en posts de Playfish pero no se recuperan actualmente; la FAQ comunitaria no se trata como fuente primaria.

Estado: parcial; no hay corpus de newsletters ni archivo completo de FAQs/challenges.


## 30. Cierre del ciclo de recuperación externa (2026-11-03)

Se contrastó la FAQ comunitaria española con Gamezebo y la página comunitaria Wiki Ingredients. Esta última preserva un snapshot al 8 abr. 2012 (101 ingredientes) y enumera fan page, freebies del foro, regalos de vecinos, crates y demás vías de obtención. Su racha de hasta cinco ingredientes y frecuencia de freebies son datos de ese snapshot comunitario; no se generalizan a builds anteriores y se mantiene la discrepancia con guías antiguas de tres ingredientes.

Se hizo una última búsqueda pública en AOL, Playfish, Gamezebo, Fandom, newsletters y foros. No apareció corpus verificable de correos ni archivos completos de los FAQs oficiales. Los enlaces a foro Playfish están documentados, pero no se pudieron recuperar.

Ciclo externo cerrado por agotamiento de fuentes públicas recuperables; el bloque global permanece parcial, sin afirmar que el catálogo de regalos/eventos sea exhaustivo.


## 31. Primera pasada de catálogo visual, objetos funcionales y recompensas (2026-11-03)

Se creó `database/items/item_catalog_historical.csv` y el expediente `docs/research/item-catalog-visual-assets-audit-2026-11-03.md`. La extracción reúne objetos nombrados en publicaciones oficiales Playfish 2009–2011: estufas y dispensadores con bonificaciones de velocidad, baños, objetos de paciencia/popularidad, estaciones, arcades con ingreso temporizado, decoraciones, regalos y recompensas por recetas/desafíos. Se documentaron fuentes oficiales por fila y se separaron adquisición y función. No se copiaron imágenes protegidas ni se afirmó recuperación de SWF/BIN.

Estado: parcial. La extracción no cubre todos los posts visuales ni todo el catálogo de 2009–2012. El post de despedida de mayo de 2012 contiene imágenes de collectible, vintage items y decoraciones que todavía no fueron transcritas; los nombres de figurines de Mystery Boxes y muchos objetos visibles en imágenes permanecen pendientes.


### Ampliación de la primera pasada visual (2026-11-03)

El catálogo se amplió con objetos de Mystery Boxes de junio de 2010 y un catálogo de Halloween 2010 con muebles Ghost Train, Ghost Train Stove (+22%), Spooky Organ (1.500 coins/6h), Halloween Arcade Machine (750 coins/6h; un día), Halloween Banquet Table (seis asientos y +1 segundo de paciencia), decoraciones, regalos y elementos funcionales. Se incorporaron también objetos de la publicación del 8 de junio de 2010: Dark Magic Water Tile, artículos retirados de tienda y exclusividades de cajas. El CSV quedó en 104 filas, 11 columnas, 0 filas mal formadas, 0 IDs vacíos y 0 duplicados.

Se intentaron recuperar las láminas visuales de Goodbye Party (2012), Trouble Makers (2012) y Space Adventure (2012). Las imágenes redirigen a una ruta WordPress inaccesible (error 500) y no pudieron descargarse; por tanto se documentó la existencia de las láminas, sin inferir sus nombres ni adjuntar assets. El catálogo visual general sigue parcial.


### Segunda ampliación del catálogo visual y funcional (2026-11-03)

El catálogo pasó a **146 registros**. Se incorporaron objetos oficiales de Under The Sea (Oyster Farm, Pet Sea Horse, Seashell Drink Dispenser, Mini Rock Geyser, Fish Band, etc.), Hollywood (Red Marble Toilet, DJ Arcade Machine, Fireworks Stand, Football Wall TV, Washington Monument y upgrades del Lounge Bar), Toyshop/Candy Factory (Arcadion, Cooktommus Prime Stove, Toil O Tron, Vintage Rocket Ride, Run Out Arcade, Candy Maker, Super Sweet Candy Dispenser, Bubble Gum Stove, Shrink Ray TV), Valentine/Chinese New Year (Kung Fu Master, Exquisite Centerpiece Bridge, Frog Bridge, Sleeping Princess) y 2011 (Escalator, Vault Door, Safe Cracking Arcade, Detective Tommy, Victorian Wall Clock, Tragic Rendezvous Gazebo, Haunted Gramophone, Weapon Merchant, Golden Cutlery Display y Kiddy Copter Arcade).

Se corrigieron y enriquecieron los efectos de Chocolate Fountain y Magical Cupid Statue a partir del post oficial del 29 de enero de 2010. Los efectos no publicados permanecen parciales; no se inventaron valores para objetos cuyo post solo muestra imagen o los llama funcionales.

Estado: parcial. La evidencia textual de objetos funcionales está mucho mejor cubierta, pero la transcripción de imágenes y el catálogo completo de tienda/coleccionables siguen sin cobertura demostrable.


### Tercera pasada y control de clasificación del catálogo (2026-11-03)

El CSV alcanzó **175 filas**. Se incorporaron Crazy Planets Pinball y Deep Sea Arcade (1 coin por uso), Mirror of Gluttony (1.500/4h y rotura cada 15 usos), Magic Broom (+1 janitor; solo basura; 48h), Magic Staircase (+1 popularidad), Hamster Wheel Arcade, Wurst and Sauerkraut Stall (850/4h) y Frau Drink Dispenser (+5%). Se añadieron artículos funcionales y decorativos de Tuscany y Arabian Nights: Italian Brass Stove (+15%), Pot-Washer (10% más rápido limpiando), Fruit Press Dispenser (+12%), Dazzling Oasis (+1 popularidad), Arabic Stove (+1%) y Well Dispenser (+1%).

Se corrigió una clasificación: la publicación oficial de Arabian Nights dice que Sands of Time y Clothes Line no son funcionales; Sands of Time se cambió a decoración y se evitó convertir texto promocional en efecto de juego. Elephant y Camel se describen como atracciones con posibilidad de paseos, sin efecto numérico. Oyster Farm se consolidó en una sola fila con su ingreso oficial de 400 coins/4h y ventana de tienda hasta el 13 jun. 2010.

El expediente incluye las limitaciones de imágenes no recuperables de 2012 y mantiene el estado global del catálogo como parcial.


### Cuarta pasada: nombres de objetos decorativos (2026-11-03)

El catálogo pasó a **219 registros**. Se transcribieron captions/nombres oficiales de los catálogos Garden Cafe, Paris Bistro y Tuscany: techos/tiles/puertas/ventanas de invernadero, arbustos, árboles, canteros, fuentes, carteles, sillas/mesas, estanterías, mostradores, lámparas, jarrones y figuras. Se corrigió la URL del post Space Adventure 2012 al enlace de archivo que conserva el blog (`/2012/04/10/8433/`). Los registros son metadatos de objetos mencionados; no constituyen recuperación de assets binarios ni de sus IDs internos.


## Investigación de construcción y distribución del restaurante (2026-11-03)

Se añadieron tres archivos de datos históricos:
- `database/construction/interior_dimensions_historical.csv`: 26 filas con dimensiones por nivel reportadas por Gamezebo y Restaurant City Wiki, mantenidas como series separadas.
- `database/construction/outdoor_expansions_historical.csv`: 14 filas con nivel de desbloqueo, tamaño y precio reportados por ambas fuentes.
- `database/construction/construction_placement_rules_historical.csv`: 29 reglas/observaciones sobre editor, colocación, superficies, ampliación exterior, accesibilidad, rutas, rotación, stacking y evidencia visual.

Hallazgos primarios Playfish:
- 1 dic. 2009: introducción de la expansión exterior comprable; su tamaño depende del nivel. Los objetos Outdoor Only no se podían usar dentro y el piso exterior aún no admitía tiles.
- 13 ene. 2010: la expansión exterior ya admite tiling.
- 26 ene. 2010: hasta tres diseños guardados; slot 2 en nivel 10 y slot 3 en nivel 20. Los nuevos objetos Gangster de esa semana eran stackable; los bloques antiguos recibirían soporte después.
- 2 feb. 2010: acción para mover todos los objetos a inventario de una vez.
- 29 ene. 2010: Magical Cupid Statue podía girarse para mirar hacia el restaurante desde ambos lados. Esto no demuestra rotación universal de todos los objetos.

Gamezebo describe el editor Redecorate, tienda/inventario por categorías, drag-and-drop, aplicación global del suelo y wallpaper, decoración exterior, botón Empty Restaurant y estrategias de distribución. Sus capturas RC_41–RC_45 permiten observar el piso cuadriculado en perspectiva isométrica, entradas, paredes, ventanas, distribución tipo isla y pasillos en zig-zag. No permiten recuperar dimensiones de huellas ni coordenadas exactas.

Discrepancias principales:
- Tamaño interior: Gamezebo informa 7x7 inicial y 18x18 en nivel 31, además de 8x8 en nivel 3, 13x13 en nivel 10 y 15x15 en nivel 13. La Wiki presenta una secuencia detallada distinta: 7x7 nivel 1, 8x7 nivel 3, 8x8 nivel 4 y 18x18 nivel 27. No se unifican las series.
- Expansión exterior: Gamezebo la sitúa en niveles 20,25,30,35,40,45,50; Wiki en 10,15,20,25,30,40,50. La tabla de precios también difiere en el nivel 14x14: 150.000 vs 165.000 monedas.
- Rotación: solo se confirma oficialmente la capacidad de girar el Magical Cupid Statue. No se recuperó un control universal ni incrementos de 90 grados.
- Stacking: se confirma para el lote nuevo de enero de 2010, pero no se recuperan alturas, pares compatibles ni reglas de colisión.

Estado: **parcial**. Se cerró la pasada de fuentes públicas recuperables sobre construcción y distribución, pero no la especificación completa del editor original. Pendientes: build ejecutable posterior, coordenadas/pivotes/huellas de objetos, geometría de paredes y puertas, colisiones, rotación universal, límites de stacking y confirmación de las tablas de expansión por versión.


## 32. Investigación de estaciones especiales y cadenas de desbloqueo (2026-11-03)

Se creó `database/stations/special_stations_unlocks_historical.csv` para nueve estaciones: Sushi Bar, Gourmet BBQ Grill, Pizzeria, Coffee Bar, Lounge Bar, Smoothie Station, Candy Shop, Karaoke Bar y Bowling Alley. La auditoría `special-stations-unlock-chains-audit-2026-11-03.md` distingue requisitos de adquisición, rol operativo, capacidad, progresión, recompensas y ventanas temporales.

Fuentes oficiales Playfish confirman desbloqueos por receta para Sushi Bar, Lounge Bar, Coffee Bar, Bowling Alley y Pizzeria; el Smoothie Station se obtiene gratis hablando con Joe; Candy Shop se anunció gratis para todos. Karaoke Bar y Gourmet BBQ Grill tienen partes documentadas, pero sus triggers iniciales no se recuperaron en fuente primaria. Las cadenas completas de varias estaciones proceden de Wiki comunitaria y no se elevan a hechos oficiales.

Se conservó el archivo existente `database/recipes/smoothie_station.csv` sin duplicar sus diez recetas. Se añadió una especificación moderna de datos/validación en `phase-2-special-stations-progression.md`.

Estado: pasada de fuentes públicas recuperables cerrada; ciclo **PARCIAL** por FAQs de foros no recuperados, triggers de Karaoke/BBQ sin confirmar, capturas faltantes y cadenas secundarias sin corroboración de build.


## Investigación de sistema social y multijugador (2026-11-03)

Expediente: social-multiplayer-historical-audit-2026-11-03.md. Datos: social_multiplayer_historical.csv.

Se documentan 27 interacciones del cliente Facebook: amigos como empleados, visitas y primera visita, marcador New!, ayuda a vecinos, riego, limpieza, intercambio uno-a-uno con secure trade, solicitud de ingrediente por feed, regalos de comida y objetos, mensajes, feed de hitos, Gourmet King compartible, Random Street, Rating Guide, fotos a álbum, Good Spirits y campaña Bounty. Gourmet Edition iOS se mantiene separada: Community Menu público, pero trade/regalos solo con amigos Facebook y hasta cinco ingredientes por trade (preview secundario de 2011).

No se duplicaron recompensas de visitas/ayuda ya registradas en economy_gp_offline_historical.csv. phase-2-social-systems.sql sigue siendo diseño moderno, no evidencia histórica.

Estado: pasada de fuentes públicas recuperables completada; ciclo PARCIAL por FAQs de foro, límites exactos, algoritmos de rating/ranking y diferencias completas entre builds no recuperadas.


## Investigación de avatar, identidad y personalización (2026-11-03)

Se creó database/identity/avatar_personalization_historical.csv con 22 registros y el expediente docs/research/avatar-identity-personalization-audit-2026-11-03.md.

La fuente primaria de lanzamiento de Playfish (28-04-2009) confirma compra de ropa para el avatar y posibilidades amplias de personalización. Gamezebo describe la creación inicial (piel, cabello, atuendo), rotación de vista, captura del avatar al álbum de Facebook y cámara de restaurante. Playfish documentó prendas temáticas Bellboy (marzo 2010), New York (marzo 2010), Prankster Tiki Mask mediante Gourmet King y Bowling/PFC/Hawaiian (agosto 2010). Una noticia contemporánea registra RC Polo Shirt a 2.300 monedas o gratis al completar un turno (junio 2010).

Se distinguieron avatar del jugador, empleado-amigo, uniforme, rol funcional, cliente y NPC. Playfish confirmó el 30-03-2010 que la ropa de los clientes podía seleccionarse aleatoriamente entre disfraces asociados a objetos de cambio de vestuario colocados en el restaurante. El panel Uniform, vestuario predeterminado por género y clientes que pueden ser avatares de amigos/NPC se conservan como datos comunitarios de Wiki. Una reseña iOS de agosto 2011 observó pocas plantillas y ausencia de editor completo; se separa del cliente Facebook.

Fuentes principales: https://playfish.wordpress.com/2009/04/28/cook-up-a-storm-with-restaurant-city/ ; https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/ ; https://officialrestaurantcity.wordpress.com/2010/03/30/do-you-need-an-eggsplanation/ ; https://officialrestaurantcity.wordpress.com/2010/03/16/new-york-new-york/ ; https://officialrestaurantcity.wordpress.com/tag/bowling/ ; https://ca.sports.yahoo.com/news/2010-06-03-restaurant-city-celebrates-new-hours-with-a-limited-edition-rc-p.html ; https://sports.yahoo.com/2011-08-25-restaurant-city-gourmet-edition-ios-preview.html ; https://restaurantcity.fandom.com/wiki/Employee ; https://restaurantcity.fandom.com/wiki/Customers .

Estado: pasada de fuentes públicas recuperables cerrada; ciclo PARCIAL. Faltan catálogo completo de ropa/peinados/accesorios, precios y ventanas de todos los artículos, reglas exactas de uniformes, build ejecutable tardía, IDs/capas de assets y evolución por versión. No implementar un editor supuestamente exacto a partir de campos no documentados.


## Investigación de comunicación interna, correo y notificaciones (2026-11-03)

Se creó database/communication/communication_mail_notifications_historical.csv con 23 registros y docs/research/communication-mail-notifications-audit-2026-11-03.md.

Se separan: (1) buzón interno del juego con mensajes de vecinos, solicitudes de intercambio, quiz diario y newsletter; (2) newsletter externa semanal por email de Playfish; (3) Facebook Requests/Home/feed; (4) blog y foro oficiales. Gamezebo documenta el sobre y buzón rojo, contador de no leídos, lectura/respuesta, envío de mensajes desde el restaurante vecino, restricción en fullscreen, entrega de quiz, solicitudes de trade y newsletter semanal The Restaurant City Times. Playfish anunció el rediseño de newsletters el 2010-02-02. Publicaciones oficiales de 2011 confirman el email semanal externo, el regalo Heart Candy de San Valentín y el envío de ingredientes del Sunday Special. La copia archivada del anuncio del equipo del 2010-08-11 describe la aceptación de regalos dentro del juego, deduplicación entre Facebook Requests y buzón, actualización directa de inventario y ausencia de mail confirmatorio. Yahoo documenta el sistema inicial de regalos a cuatro amigos el 2009-10-10; no se unifica con el límite posterior de hasta 20 de Gamezebo.

Fuentes: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/ ; https://officialrestaurantcity.wordpress.com/2010/02/02/it%C2%B4s-the-year-of-the-tiger/ ; https://officialrestaurantcity.wordpress.com/2011/02/09/its-a-fairytale-romance/ ; https://officialrestaurantcity.wordpress.com/2011/03/29/time-flies-when-youre-having-fun/ ; https://officialrestaurantcity.wordpress.com/author/chorna/ ; https://rcbofbfb.blogspot.com/ ; https://ca.sports.yahoo.com/news/2009-10-10-restaurant-city-update-gift-food-to-friends.html ; https://doi.org/10.1177/1555412015595924 .

Estado: pasada de fuentes públicas recuperables cerrada; ciclo PARCIAL por falta de emails originales, capturas completas, build ejecutable y especificación de notificaciones/ventanas emergentes. No hay evidencia suficiente para afirmar un centro de notificaciones push configurable en el cliente Facebook.


## Investigación de audio, música y controles de interfaz (2026-11-03)

Se creó `database/audio/audio_music_interface_historical.csv` con 21 registros y `docs/research/audio-music-interface-controls-audit-2026-11-03.md`.

Gamezebo documenta cinco controles del cliente Facebook: sonidos, música, calidad de imagen, pantalla completa/ventana y Save. La carpeta azul contiene acceso al reproductor musical. La guía describe música predeterminada gratuita y cuatro pistas de pago (Pineapple Overture, My Irish Heart, Delicate Spring y Fiesta Brothers), a 4.000 monedas cada una; permite previsualizarlas, poseer varias y reproducir una por vez con cambio manual. Los visitantes escuchan la pista del restaurante anfitrión salvo que tengan desactivado su sonido.

Playfish confirma el 19-01-2010 un rediseño más ancho y bajo, reubicación de botones y la posibilidad de comprar música sin poseer reproductor. Playfish confirma el 02-03-2010 que Music Note genera notas visuales sin sonido y que DJ Stove acelera la cocción 5%.

Se mantiene sin inferir la semántica del botón Save, presets de calidad gráfica, volumen por canal, autosave, persistencia de preferencias, assets originales, formatos de audio ni catálogo completo por versión. Gourmet Edition iOS se conserva separada; la guía consultada no documenta controles de música/sonido y esto no prueba su inexistencia.

Fuentes:
- Gamezebo: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
- Playfish 2010-01-19: https://officialrestaurantcity.wordpress.com/2010/01/19/ahoy-mateys-yaargh/
- Playfish 2010-03-02: https://officialrestaurantcity.wordpress.com/2010/03/02/rock-on/
- Gourmet Edition Gamezebo: https://www.gamezebo.com/walkthroughs/restaurant-city-gourmet-edition-walkthrough/
- Wiki de preservación (mención no verificada de sound_asset beta): https://restaurantcity.fandom.com/wiki/Help_us_archive_the_game%21

Estado: pasada de fuentes públicas recuperables cerrada; ciclo **PARCIAL** por falta de cliente ejecutable tardío, archivos de audio, capturas completas y especificación exacta de guardado, volumen, calidad y diferencias por build.

## 33. Investigación de cámara, fotografías y álbum social (2026-11-03)

Se creó `database/media/photo_capture_historical.csv` con 13 registros y `docs/research/photo-capture-social-album-audit-2026-11-03.md`.

Playfish confirma el lanzamiento de la función fotográfica el 29-06-2009: publicar imágenes del restaurante en Facebook para mostrarlas a los amigos y pedir opiniones sobre decoración/distribución. Gamezebo documenta la cámara inferior derecha, dos modos de composición (Full Room Photo y Current Screen Photo), caption, destino en Facebook Profile y álbum Restaurant City Images, gestión posterior de fotos y cámara desde avatar y calle. Sus capturas RC_67–RC_69 permiten observar el diálogo y una casilla “Add caption link” cuyo efecto sigue desconocido. Playfish confirma el 30-03-2010 que las fotos compartidas pasan a ser mayores que 720×720 píxeles, sin publicar nuevas dimensiones. Un blog de jugador fechado el 24-06-2009 menciona Photo Feed tras mantenimiento y fotos del restaurante propio, de otros restaurantes y del editor de avatar; se registra como observación comunitaria provisional, cinco días antes del anuncio oficial, sin sustituir su fecha.

El flujo de Gourmet Edition iOS no queda documentado en la reseña revisada; su estado se conserva como desconocido y no se traslada la mecánica del cliente Flash.

Estado: pasada de fuentes públicas localizadas cerrada; ciclo PARCIAL por falta de cliente ejecutable, dimensiones exactas, formato/compresión, privacidad, límites, comportamiento de la casilla y evidencia equivalente para iOS.



## 34. Investigación de mantenimiento, averías y reparaciones (2026-11-03)

Se crearon:
- `database/mechanics/maintenance_repairs_historical.csv` con 15 registros y 14 columnas.
- `docs/research/maintenance-repairs-audit-2026-11-03.md`.

Gamezebo documenta que los arcades se averían tras seis usos y los pinballs tras diez; generan una moneda por uso, mantienen ocupados a clientes que esperan asiento y pueden repararse gratis por clic o por un Janitor. La misma guía describe baños requeridos desde nivel 8, limpieza de baños y los Awards manuales Plumb Role/Pipe Dreams/Drain Fame (20/200/1.000) y Fixer/Repairman/Master Mechanic (20/200/1.000). La Wiki de Janitor confirma tareas de reparación de baños/arcades y recogida de basura. EA confirma el 30-06-2011 que el rollo Bounty limpia todo el restaurante con un clic tras cinco derrames limpiados y que un Bounty Janitor limpia 30% más rápido tras usar el rollo cinco veces.

Discrepancia: una publicación comunitaria taiwanesa contemporánea reporta diez usos para la avería de arcade, frente a seis en Gamezebo. No se resuelve sin cliente/build comparable; ambos datos permanecen separados y el umbral no se fija como constante histórica.

Estado: pasada de fuentes públicas recuperables cerrada; ciclo **PARCIAL** por falta de cliente ejecutable, reglas exactas de desgaste/reinicio, prioridades del Janitor y resolución del umbral arcade 6/10. No se infiere que las reparaciones automáticas cuenten para Awards explícitamente descritos como manuales.


## 35. Investigación de catálogo funcional y efectos de objetos (2026-11-03)

Se crearon:
- `database/items/item_functional_effects_historical.csv` con 42 registros y 13 columnas.
- `docs/research/functional-item-effects-audit-2026-11-03.md`.

La investigación usa anuncios oficiales Playfish/EA y separa efectos de cocina/bebidas, paciencia/capacidad/popularidad, ingresos/entretenimiento, sanitarios/mantenimiento y efectos visuales. Entre los valores confirmados por anuncios: Ray Gun Stove +25% cocina; Football Stove +15%; Basketball Stove +20%; Sea Shell Drink Dispenser +15%; Hypnotic Artifact +1 segundo no acumulable; Sphinx +1 segundo; Onyx Obelisk +2,5 popularidad; Washington Monument +1 sin acumulación del mismo ítem; Air Hockey 1.500 monedas/4 h; Ping Pong Table 1.000/4 h; Foosball Table 1.700/4 h; Mirror of Gluttony 1.500/4 h y rotura cada 15 usos; Kung Fu Master 100 monedas/h. Magic Broom añade una función limitada a recoger basura, no un Janitor completo.

Playfish confirma el 31-05-2010 un cambio sistémico: apertura hasta 24 h, retirada de alimentar/descansar empleados, camas como modificadores de velocidad (0,5% cama roja; 1% gingerbread, no acumulable) y máquinas con capacidad fija/tiempo de llenado que siguen generando offline. Esto no debe mezclarse con las máquinas por uso documentadas en 2009.

Estado: pasada de fuentes públicas oficiales recuperables cerrada; ciclo **PARCIAL** porque no existe catálogo exhaustivo de efectos/valores para todos los 219 objetos, faltan capacidades y tiempos de muchas máquinas y no se recuperaron builds/BIN para validar valores internos. Se conserva la separación del cliente Facebook; no se extrapola a Gourmet Edition iOS.


## 34. Estaciones funcionales y progresión por recetas (2026-11-03)

Se consolidó la auditoría docs/research/special-stations-audit-2026-11-03.md y el CSV database/items/special_stations_historical.csv (18 registros). Fuentes primarias Playfish confirman reglas específicas de Sushi Bar, Lounge Bar, Bowling Alley, Coffee Bar, Karaoke Bar, Smoothie Station, Gourmet BBQ Grill y Candy Shop; Pizzeria queda parcial. Se documentan desbloqueos por recetas, capacidad, empleados, paciencia, propinas, minijuegos y recompensas. No se completa por inferencia lo que dependía de FAQs del foro no recuperadas. El pago 900 monedas/10h de Candy Shop se conserva como dato comunitario, no oficial. Estado: fuentes públicas recuperables revisadas; catálogo global parcial.


## 35. Niveles de recetas, requisitos de ingredientes y recompensas de dominio (2026-11-03)

Se consolidó la auditoría docs/research/recipe-mastery-progression-audit-2026-11-03.md y database/recipes/recipe_mastery_progression_historical.csv (27 registros). Playfish confirma oficialmente Cookbooks (2011-09-16): cada receta dominada asigna un boost de monedas, GP o popularidad al servirla y completar un libro aumenta 50% la velocidad de los camareros. Playfish también confirma el Escalator por Bacon-Wrapped Asparagus (+20% waiter speed) y boosts de Candy Shop. 21 páginas individuales de Wiki registran requisitos de nivel 10 y efectos por receta; siguen siendo evidencia comunitaria. Gamezebo y Wiki publican escalas incompatibles de GP por plato y GP de mejora; se mantienen separadas y disputadas. No se infieren costes de niveles 2–9 ni se declara exhaustivo el catálogo. recipe_ingredients.csv sigue representando slots de aprendizaje, no costes de mejora.
