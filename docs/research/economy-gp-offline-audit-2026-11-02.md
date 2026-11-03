# Auditoría histórica: economía, monedas, Gourmet Points e ingresos offline

**Fecha:** 2026-11-02  
**Alcance:** cliente Facebook clásico, 2009–2012.  
**CSV:** `database/mechanics/economy_gp_offline_historical.csv`

## 1. Conclusión ejecutiva

La economía del juego no fue estática. La evidencia oficial muestra, como mínimo, tres estados históricos:

1. **2009–principios de 2010:** monedas por servicio, visitas, árboles, basura y uso de arcades; las máquinas arcade se describían inicialmente como recompensas por uso.
2. **10 de febrero de 2010:** Playfish anunció un límite de hasta 7.000 monedas obtenibles en modo offline, sujeto a eficiencia y popularidad.
3. **31 de mayo de 2010:** Playfish introdujo turnos seleccionables de hasta 24 horas, confirmó que las máquinas acumulan monedas offline y añadió un bonus por volver a tiempo. También anunció aumentos de GP para varias acciones, manteniendo la recompensa por plato basada en el nivel de la receta.

No debe existir una sola fórmula que mezcle el límite offline de febrero, los turnos de mayo y las máquinas con acumulación temporizada.

## 2. Monedas: ingresos por acción

### 2.1 Servicio de platos

La Wiki Coins afirma que, cuando el cliente termina el plato y el camarero retira la vajilla, se obtienen **2 monedas**, sin importar el nivel del plato. La Wiki de clientes coincide con ese importe. Gamezebo también informa 2 monedas constantes por plato.

Estado: **corroborado por fuentes secundarias/comunitarias**. No se encontró una fórmula oficial que contradiga el valor.

### 2.2 Limpieza de basura

La Wiki Trash indica 1 moneda y 1 GP por cada basura retirada, tanto manualmente como por el janitor. Gamezebo confirma 1 moneda por pieza. La Wiki añade que el Soaring Crystal puede convertir basura en cristales que otorgan 3–4 monedas y 1 GP; esa bonificación queda fuera del CSV base hasta una auditoría específica del objeto.

Estado: 1 moneda por basura **corroborado**; GP y modificador de cristal **comunitarios/provisionales**.

### 2.3 Visitas a vecinos

Gamezebo registra esta secuencia diaria de monedas por visitar restaurantes vecinos:
- 1.º: 500
- 2.º: 100
- 3.º al 5.º: 50 cada uno
- 6.º en adelante: 15 cada uno

La guía indica que Gourmet Street no da esa recompensa de visita. La Wiki Friends describe otro subsistema: ayudar a vecinos con catástrofes. No se deben confundir.

Estado: **provisional** (guía secundaria).

### 2.4 Ayuda ante catástrofes

La Wiki Friends actual informa, por vecino ayudado una vez cada 24 horas:
- Primer y segundo vecino: 500 monedas + 100 GP cada uno.
- Tercero al quinto: 250 monedas + 100 GP cada uno.
- Sexto y posteriores: 50 monedas + 50 GP cada uno.

Es una tabla de ayuda con acciones de rescate (oso, pingüinos, fuego, fuga de agua, hongos, zorrillos), no el pago simple por visitar.

Estado: **provisional**, pendiente de capturas o fuentes primarias. La secuencia de visita de Gamezebo y la de ayuda de Wiki son distintas y no constituyen necesariamente un conflicto.

### 2.5 Árboles, jardines, arcades y pozos

- Gamezebo dice que al hacer clic en árboles pueden aparecer monedas, sin indicar una distribución fija.
- Regar el jardín de un vecino puede dar monedas aleatorias; la Wiki Coins especifica parcelas con menos de seis horas de riego restante.
- Playfish anunció en diciembre de 2009 que Crazy Planets Pinball y Deep Sea Arcade entregaban 1 moneda por uso de cliente.
- El Wishing Well, desbloqueado a nivel 55 según el anuncio, entregaba 1 moneda por uso.

Estado: el valor de 1 moneda por uso de las máquinas y del Wishing Well es **confirmado por anuncio primario**; árboles y riego permanecen provisionales.

## 3. Gourmet Points: recompensa por platos

Se identificaron dos tablas incompatibles:

| Nivel de plato | Gamezebo | Wiki actual |
|---:|---:|---:|
| 1 | 1,0 GP | 2,5 GP |
| 2 | 1,2 GP | 2,8 GP |
| 3 | 1,4 GP | 3,1 GP |
| 4 | 1,6 GP | 3,4 GP |
| 5 | 1,8 GP | 3,7 GP |
| 6 | 2,0 GP | 4,0 GP |
| 7 | 2,2 GP | 4,3 GP |
| 8 | 2,4 GP | 4,6 GP |
| 9 | 2,6 GP | 4,9 GP |
| 10 | 2,8 GP | 5,5 GP |

Gamezebo informa un incremento de 0,2 por nivel. La Wiki informa 0,3 por nivel, aunque el paso de nivel 9 a 10 aumenta 0,6 en su tabla.

El anuncio oficial del 31 de mayo de 2010 indica que los puntos por servir un plato seguirían siendo los mismos en función del nivel del plato, mientras que se aumentaban las recompensas por otras acciones. Esto sugiere que las tablas pueden reflejar snapshots distintos, una tabla incompleta o una transcripción incorrecta; no basta para fechar con precisión el cambio de la escala de platos.

**Decisión:** conservar ambas series como disputadas. No aplicar una conversión matemática para hacerlas coincidir.

## 4. Gourmet Points: aprendizaje y mejora de recetas

Gamezebo registra:
- Aprender/avanzar a nivel 1: 25 GP.
- Nivel 2: 50 GP.
- Nivel 3: 100 GP.
- Nivel 4: 200 GP.
- Nivel 5: 300 GP.
- Nivel 6: 400 GP.
- Nivel 7: 500 GP.
- Nivel 8: 600 GP.
- Nivel 9: 700 GP.
- Nivel 10: 800 GP.

La Wiki actual registra una escala diez veces mayor: 250, 500, 1.000, 2.000, 3.000, 4.000, 5.000, 6.000, 7.000 y 8.000 GP. El anuncio oficial de mayo 2010 confirma que se aumentaron los GP por mejorar platos, pero no publica una tabla numérica en el texto.

**Decisión:** ambas escalas se registran como disputadas/versionadas; no se elige una como universal.

## 5. GP por acciones sociales y basura

Playfish publicó en noviembre de 2010 consejos de invitado que indican que visitar restaurantes de amigos, retirar basura y resolver problemas menores podía generar monedas y GP. La Wiki Friends detalla premios por ayuda de catástrofes, pero no es una publicación primaria.

Estado: existencia de GP por visitas/acciones sociales **corroborada a nivel general**; cuantías específicas **provisionales**.

## 6. Ganancias offline y cambios de turno

### 6.1 Límite offline de febrero 2010

En la publicación oficial Love Overload! del 10 de febrero de 2010, Playfish anuncia que el modo offline puede generar hasta 7.000 monedas. Aclara que la cantidad depende de la eficiencia y popularidad del restaurante.

Esto es un límite comunicado para aquella versión; no debe extrapolarse automáticamente al sistema posterior de turnos.

### 6.2 Turnos de mayo de 2010

En Under The Sea, 31 de mayo de 2010, Playfish anuncia:
- horarios seleccionables de hasta 24 horas;
- GP más fáciles de obtener por la jornada extendida;
- aumento de GP de acciones distintas a servir platos;
- un bonus por regresar al final del turno a tiempo;
- máquinas arcade con capacidad y tiempo de llenado fijos;
- acumulación de monedas de máquinas mientras el jugador está offline.

La publicación no fija en el texto el importe del bonus de regreso ni un tope universal de monedas para el nuevo sistema.

### 6.3 Costos de turnos de junio 2010

Un artículo secundario del 8 de junio de 2010 documenta una reducción de costos:
- 30 min: gratis
- 1 h: 100 monedas (antes 400)
- 2 h: 400 (antes 1.200)
- 4 h: 1.200 (antes 3.100)
- 6 h: 2.100 (antes 5.200)
- 8 h: 3.200 (antes 7.700)
- 12 h: 5.300 (antes 12.500)
- 24 h: 12.700 (antes 29.100)

Se registra como snapshot secundario, no tarifa oficial inmutable.

Una prueba comunitaria del 4 de junio dice que el bonus de GP podía cobrarse durante una ventana igual a la duración del turno, y reporta 2.000 GP para nivel 75. No se encontró corroboración oficial de esta fórmula ni del importe.

## 7. Ingresos pasivos por objetos

### 7.1 Confirmados por anuncios oficiales

| Objeto | Ingreso | Evidencia |
|---|---:|---|
| Oyster Farm | 400 monedas / 4 h | Playfish, 31-05-2010 |
| Arcadion | 1.000 / 4 h | Playfish, 07-12-2010 |
| Run Out Arcade | 1.800 / 4 h | Playfish, 07-12-2010 |
| Candy Maker | 1.800 / 4 h | Blog oficial, oferta limitada |
| Shrink Ray TV | 2.000 / 6 h | Blog oficial, oferta limitada |

### 7.2 Publicados en el blog oficial como consejos de invitado

- Retro Arcade Machine: 30 monedas / 15 min.
- Crazy Planets Pinball: 80 monedas / 1 h.

Aunque se publicaron en el blog oficial, el artículo está firmado como consejo de usuario invitado, no como anuncio de desarrollador. Se clasifican como provisionales.

### 7.3 Mediciones comunitarias adicionales

Una prueba comunitaria de junio de 2010 enumera:
- Piñata: 300 / 1 h.
- Oyster Farm: 400 / 4 h.
- Sushi Bar: 400 / 4 h.
- Slot Machine: 400 / 4 h.
- Wishing Well: 500 / 4 h.
- Pet Society Claw Machine: 600 / 4 h.
- Deep Sea Arcade: 700 / 4 h.
- Toy Egg Machine: 700 / 4 h.
- Dance Arcade: 850 / 4 h.
- Neon Sushi Bar: 1.500 / 4 h.

La misma lista coincide con Oyster Farm en una fuente primaria, pero no valida automáticamente los otros valores. Se conservan como mediciones comunitarias.

## 8. Discrepancias y decisiones de modelado

1. **GP por plato:** Gamezebo 1,0–2,8 versus Wiki 2,5–5,5. Disputado.
2. **GP por mejora de receta:** Gamezebo 25–800 versus Wiki 250–8.000. El cambio de mayo de 2010 confirma aumento general, pero no fija la tabla exacta.
3. **Límite offline:** hasta 7.000 monedas en el anuncio de febrero 2010; máquinas offline confirmadas en mayo 2010. No se sabe si el límite de febrero siguió aplicando al ingreso de servicio tras el nuevo sistema.
4. **Visitas versus ayuda:** recompensas distintas por visitar un vecino y por resolver una catástrofe; modelar acciones separadas.
5. **Arcades:** 1 moneda por uso en 2009 y acumulación periódica con capacidad/temporizador desde mayo de 2010. No modelar ambos como un único mecanismo.
6. **Objetos de ingreso:** los ingresos temporales y los objetos limitados requieren una tabla de vigencia/evento; no son activos permanentes necesariamente.

## 9. Estructura del CSV

El CSV contiene 52 registros, cada uno con ID, sistema, campo, valor, unidad, alcance temporal, tipo de fuente, URL, estado y notas. Los datos provisionales y disputados permanecen identificados; el archivo no representa un balance económico final.

## 10. Pendientes

1. Recuperar capturas históricas de barra GP y de bonus de fin de turno.
2. Identificar fecha exacta de los cambios en las tablas GP por plato y mejora.
3. Encontrar documentación de la fórmula de eficiencia y popularidad que determina ingresos offline.
4. Verificar si el límite de 7.000 monedas se mantuvo tras el sistema de turnos de mayo 2010.
5. Reconstruir los topes diarios y recompensas de visitas y catástrofes por versión.
6. Auditar los ingresos pasivos objeto por objeto, separando producción periódica de monedas por uso de clientes.
7. Documentar si las máquinas se detenían al alcanzar capacidad máxima hasta que el jugador cobraba; Playfish sí confirma capacidad y tiempo de llenado, pero no detalla aquí el comportamiento de excedentes.

## 11. Fuentes

1. Playfish, “Love Overload!”, 2010-02-10: https://officialrestaurantcity.wordpress.com/tag/playfish-cash/
2. Playfish, “Under The Sea”, 2010-05-31: https://officialrestaurantcity.wordpress.com/2010/05/31/under-the-sea/
3. Playfish, “Let the festivities begin!”, 2009-12-01: https://officialrestaurantcity.wordpress.com/2009/12/01/let-the-festivities-begin/
4. Playfish Blog, “Top 10 Tips to Getting Started”, 2010-11-20: https://officialrestaurantcity.wordpress.com/category/user-generated-content/
5. Gamezebo, “Restaurant City Walkthrough”: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
6. Restaurant City Wiki, “Coins”: https://restaurantcity.fandom.com/wiki/Coins
7. Restaurant City Wiki, “Trash”: https://restaurantcity.fandom.com/wiki/Trash
8. Restaurant City Wiki, “Friends”: https://restaurantcity.fandom.com/wiki/Friends
9. Restaurant City Wiki, “Level (Dish)”: https://restaurantcity.fandom.com/wiki/Level_%28Dish%29
10. Restaurant City Wiki, “Level (Restaurant)”: https://restaurantcity.fandom.com/wiki/Level_%28Restaurant%29
11. Unigamesity, “Cheaper Shifts in Restaurant City”, 2010-06-08: https://www.unigamesity.com/cheaper-shifts-in-restaurant-city/
12. MIMO, “24-hour opening update test”, 2010-06-04: https://monemi65.pixnet.net/blog/posts/2026783757
