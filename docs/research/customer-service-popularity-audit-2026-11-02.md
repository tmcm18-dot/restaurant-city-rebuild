# Auditoría histórica: clientes, ciclo de servicio y popularidad

**Fecha:** 2026-11-02  
**Repositorio:** `tmcm18-dot/restaurant-city-rebuild`  
**CSV:** `database/mechanics/customers_service_popularity_historical.csv`  
**Alcance:** cliente clásico de Facebook, con mediciones experimentales fechadas en mayo y julio de 2009 y documentación posterior de la Wiki/Gamezebo.

## 1. Conclusión ejecutiva

La secuencia general de atención puede reconstruirse con bastante consistencia: llegada, búsqueda de asiento, espera, servicio, consumo, limpieza de plato, posible uso del baño y salida. Sin embargo, hay discrepancias importantes sobre la puntuación de popularidad, el efecto del baño y el comportamiento de clientes que utilizan arcades.

No existe base suficiente para imponer una sola cifra de popularidad o una única secuencia de arcade para todas las versiones. Los hallazgos se guardan separados por fuente, fecha y estado.

## 2. Fuentes consultadas

### 2.1 Gamezebo — Restaurant City Walkthrough

URL: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

La guía describe:
- popularidad +0,01 por cliente feliz y -0,01 por cliente infeliz;
- popularidad sin cambios mientras el jugador está fuera del juego;
- clientes que pueden esperar en arcades/pinball si no hay asiento;
- uso de baños a partir del nivel 8;
- arcades que mantienen ocupados a clientes que esperan una mesa;
- recomendación de distribución de mesas, sillas, cocina y personal.

La guía es secundaria y contiene una mezcla de mecánicas de diferentes momentos de evolución. Sus datos no deben considerarse especificación oficial del servidor.

### 2.2 Restaurant City Wiki — Customers

URL: https://restaurantcity.fandom.com/wiki/Customers

La página describe:
- NPCs que pueden usar avatares de amigos o personajes aleatorios;
- salida por exceso de basura;
- espera en la puerta cuando no hay sillas;
- uso de sillas de espera sin mesa;
- espera ante mesas sucias;
- salida por impaciencia si no reciben servicio;
- recompensa de 2 monedas al retirar el plato sucio;
- posible necesidad de baño después del nivel 8;
- +0,1 por cliente satisfecho y -0,1 por cliente insatisfecho;
- falta de baño sin penalización de popularidad.

Es una fuente comunitaria. Su escala de popularidad discrepa con Gamezebo y con otra página de la misma Wiki.

### 2.3 Steelowl — By the numbers, 8 de mayo de 2009

URL: https://steelowl.wordpress.com/2009/05/08/restaurant-city-by-the-numbers/

El autor dice haber realizado pruebas cronometradas con empleados en felicidad máxima (80–100%). Registra:
- cocinar: 16 segundos;
- comer: 27 segundos;
- espera máxima sentado: 11 segundos;
- acción de servicio: 2 segundos;
- retirar plato: 2 segundos;
- caminar cuatro pasos: 3 segundos.

A partir de estos valores calcula una capacidad aproximada de tres mesas por cocinero y seis por camarero en una distribución compacta. Son estimaciones de rendimiento de 2009, no límites internos confirmados del juego.

### 2.4 Steelowl — Customer Flow, 18 de mayo de 2009

URL: https://steelowl.wordpress.com/2009/05/18/resturant-city-customer-flow/

El autor explica que:
- los clientes que tardan demasiado en llegar a una silla retrasan el inicio de cocina y generan una cola;
- los clientes sentados pueden abandonar si el servicio tarda;
- las sillas de espera pueden reducir la salida inmediata de clientes insatisfechos;
- recomienda aproximadamente una silla de espera por cocinero;
- según sus pruebas, los usuarios de arcade abandonan sin sentarse ni comer y no generan calificación, convirtiendo una posible evaluación negativa en neutral;
- los baños pueden colocarse lejos porque se usan después de comer;
- los lavabos son descritos como principalmente estéticos, sin ganancia neta.

Esta fuente es un análisis comunitario contemporáneo. Algunas observaciones contradicen la guía Gamezebo.

### 2.5 Steelowl — Popularity does not equal efficiency, 4 de septiembre de 2009

URL: https://steelowl.wordpress.com/2009/09/04/restaurant-city-popularity-does-not-equal-efficiency/

El autor separa popularidad de eficiencia económica y propone una tasa basada en clientes felices por unidad de tiempo menos clientes infelices por unidad de tiempo. Describe cómo las sillas de espera y las arcades pueden reducir o retrasar calificaciones negativas. Es un análisis de comportamiento, no una fórmula de código oficial.

### 2.6 Steelowl — 50 Popularity and No Toilets, 11 de julio de 2009

URL: https://steelowl.wordpress.com/2009/07/11/restaurant-city-50-popularity-and-no-toilets/

La prueba afirma que los clientes que necesitan un baño reciben la recompensa completa si hay un baño disponible; si no lo hay, no suman popularidad, pero tampoco la restan. El autor desarrolla cálculos con baños y arcades. Es una observación experimental que debe contrastarse con el comportamiento de versiones posteriores.

### 2.7 Restaurant City Wiki — Popularity

URL: https://restaurantcity.fandom.com/wiki/Popularity

La página describe una popularidad base creciente con niveles y bonificaciones de objetos. Afirma +0,1 por cliente satisfecho y -0,1 por cliente insatisfecho; además dice que usar un baño suma otros 0,1. Esto contradice tanto la página Customers como la guía Gamezebo en distintos aspectos.

## 3. Discrepancias que no deben resolverse por intuición

### 3.1 Valor por cliente satisfecho/insatisfecho

| Fuente | Cliente satisfecho | Cliente insatisfecho |
|---|---:|---:|
| Gamezebo | +0,01 | -0,01 |
| Wiki Customers | +0,1 | -0,1 |
| Wiki Popularity | +0,1 | -0,1 |

La Wiki repite el valor 0,1 en dos páginas, pero esas páginas no son fuentes independientes. Gamezebo conserva 0,01. No se dispone de un log del cliente/servidor ni una captura de HUD con cambios unitarios suficientes para decidir si hubo una actualización de escala o un error de transcripción.

**Decisión documental:** conservar ambas escalas como disputadas. No convertir a porcentaje ni asumir que una es un decimal desplazado.

### 3.2 Baños y popularidad

| Fuente | Efecto de no tener baño | Efecto de usar baño |
|---|---|---|
| Wiki Customers | No resta popularidad | No otorga extra |
| Wiki Popularity | No lo explica igual | +0,1 adicional |
| Steelowl, julio 2009 | No suma ni resta para ese cliente | Recompensa completa |

La prueba de julio 2009 respalda una distinción entre cliente con necesidad de baño y cliente sin esa necesidad. La Wiki Customers parece describir una regla diferente o resumida. Se mantiene el conflicto abierto y fechado.

### 3.3 Arcades

| Fuente | Comportamiento reportado |
|---|---|
| Gamezebo | Cliente espera/permanece entretenido hasta que se libera asiento |
| Steelowl, 18-05-2009 | Cliente juega y luego se retira sin comer ni calificar |

No se debe programar una única secuencia de arcade a partir de estos testimonios. Es posible que el comportamiento dependiera del tipo de máquina, del estado de ocupación, del diseño de la sala o de una actualización.

### 3.4 Popularidad y actividad offline

Gamezebo afirma que la popularidad solo cambia cuando el jugador está dentro del juego y que conserva su valor al volver. No se localizó confirmación primaria independiente. Se conserva como provisional.

## 4. Modelo de ciclo de servicio para reconstrucción

La secuencia provisional más compatible con las fuentes es:

1. Cliente NPC entra.
2. Evalúa condiciones inmediatas (basura excesiva, accesibilidad, sillas).
3. Si no hay asiento, puede esperar en la entrada o usar una silla sin mesa.
4. Si encuentra silla y mesa limpia, se sienta.
5. Espera el servicio; puede abandonar si la demora excede su tolerancia.
6. Chef prepara el plato; waiter lo entrega.
7. Cliente consume el plato.
8. Se genera un plato usado que debe retirarse.
9. Se evalúa la satisfacción; la puntuación exacta permanece disputada.
10. Algunos clientes de nivel 8+ pueden requerir baño.
11. Cliente abandona el local.

No se afirma que todos los clientes recorran exactamente todos los estados. La necesidad de baño es condicional y las arcades pueden desviar el flujo.

## 5. Tiempos experimentales de 2009

Los tiempos de Steelowl deben conservarse con el contexto de prueba:

| Acción | Tiempo |
|---|---:|
| Cocinar | 16 s |
| Comer | 27 s |
| Espera máxima sentado | 11 s |
| Servicio | 2 s |
| Retirar plato | 2 s |
| Caminar cuatro pasos | 3 s |

El autor deriva:
- alrededor de 3 mesas por cocinero;
- alrededor de 6 mesas por camarero en distribución compacta;
- una silla de espera por cocinero como recomendación de customer flow.

No son valores oficiales ni deben usarse como límites rígidos. El rendimiento cambia con la distribución, la distancia y la felicidad/energía del empleado.

## 6. Datos estructurados

El CSV contiene 30 registros con:
- ID estable;
- subsistema y campo;
- valor y unidad;
- alcance temporal/versional;
- tipo de fuente y URL;
- estado de verificación;
- notas para impedir interpretaciones incorrectas.

Estados disputados explícitos:
- popularidad ±0,01 vs ±0,1;
- efecto de baños;
- comportamiento de arcades.

## 7. Pendientes de investigación

1. Encontrar anuncios oficiales Playfish/EA que describan cambios de popularidad, baños y clientes.
2. Recuperar capturas de HUD antes y después de una única visita feliz/infeliz para medir el delta real.
3. Buscar historial de revisiones de las páginas Customers y Popularity para fechar cambios y posibles correcciones.
4. Identificar build exacta usada en las pruebas Steelowl de mayo/julio/septiembre 2009.
5. Comprobar con una build preservada el comportamiento de cliente arcade en estados con y sin sillas libres.
6. Confirmar si el cliente de baño otorga GP/monedas/popularidad adicionales o simplemente evita una penalización.
7. Verificar el efecto real de sinks y baños sucios/rotos.

## 8. Fuentes

1. Gamezebo, Restaurant City Walkthrough: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
2. Restaurant City Wiki, Customers: https://restaurantcity.fandom.com/wiki/Customers
3. Restaurant City Wiki, Popularity: https://restaurantcity.fandom.com/wiki/Popularity
4. Steelowl, By the numbers, 2009-05-08: https://steelowl.wordpress.com/2009/05/08/restaurant-city-by-the-numbers/
5. Steelowl, Customer Flow, 2009-05-18: https://steelowl.wordpress.com/2009/05/18/resturant-city-customer-flow/
6. Steelowl, Popularity does not equal efficiency, 2009-09-04: https://steelowl.wordpress.com/2009/09/04/restaurant-city-popularity-does-not-equal-efficiency/
7. Steelowl, 50 Popularity and No Toilets, 2009-07-11: https://steelowl.wordpress.com/2009/07/11/restaurant-city-50-popularity-and-no-toilets/
