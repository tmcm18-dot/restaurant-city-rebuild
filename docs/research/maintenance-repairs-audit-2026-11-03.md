# Auditoría histórica: mantenimiento, averías y reparaciones

**Fecha:** 2026-11-03  
**Ámbito:** cliente clásico de Facebook, 2009–2012; evidencia disponible públicamente.  
**Estado del ciclo:** pasada de fuentes públicas recuperables cerrada; mecánica histórica **PARCIAL**.

## Resumen

Se documenta un subsistema de mantenimiento que conecta objetos funcionales, clientes y empleados Janitor. Los objetos de arcade y pinball pueden averiarse tras usos de clientes; los baños requieren limpieza y mantenimiento; el jugador puede intervenir manualmente y el Janitor automatiza parte del trabajo. En 2011 EA documentó una campaña Bounty que agregó limpieza masiva con un clic y un Janitor especial 30% más rápido.

No se recuperó el cliente ejecutable tardío ni una prueba directa de build. Por eso los umbrales de avería y varias reglas de limpieza siguen como datos secundarios/provisionales, no como constantes confirmadas.

## Hallazgos documentados

### 1. Arcades y pinball

Gamezebo describe que las máquinas mantienen ocupados a clientes que esperan una mesa y generan una moneda por uso. La misma guía distingue dos umbrales: arcade tras seis usos y pinball tras diez. Al romperse, aparece un efecto visual similar a electricidad; la reparación no cuesta monedas y puede hacerla el Janitor o el jugador haciendo clic sobre la máquina.

Existe una observación comunitaria contemporánea en una publicación taiwanesa que informa diez usos antes de la avería de una máquina arcade. No se puede decidir si se trata de otra versión, una familia distinta de máquina o una discrepancia de transcripción. Se mantiene como conflicto abierto; no se promedia ni se elige arbitrariamente uno de los valores.

### 2. Baños y limpieza

Gamezebo recomienda disponer de baños desde el nivel 8 y mantenerlos limpios, indicando que los clientes no los usan cuando están sucios. También recomienda aumentar la capacidad conforme crece el restaurante. La Wiki comunitaria de Janitor indica que el empleado atiende baños rotos, arcades averiados y basura; la Wiki de clientes registra la reparación manual como alternativa al empleado.

La guía Gamezebo considera el lavabo del baño decorativo y no necesario para el flujo de clientes. Esta afirmación es contextual y no debe generalizarse a todos los objetos con apariencia de lavabo: el catálogo oficial contiene objetos funcionales temáticos y la función concreta puede variar por ítem.

### 3. Intervención manual y Awards

Gamezebo documenta tres hitos para reparar baños manualmente (20, 200 y 1.000) y tres para reparar manualmente máquinas/objetos (20, 200 y 1.000). Los nombres que reproduce son Plumb Role, Pipe Dreams, Drain Fame, Fixer, Repairman y Master Mechanic.

La distinción manual es importante: las fuentes consultadas no demuestran que el trabajo automático de Janitor incremente esos contadores. No se debe atribuir ese comportamiento al empleado sin prueba adicional.

### 4. Campaña Bounty (2011)

El comunicado corporativo de EA del 30 de junio de 2011 confirma dos recompensas:
- Tras limpiar cinco derrames en el primer desafío, el jugador recibe un rollo Bounty capaz de limpiar todo el restaurante con un clic.
- Tras usar ese rollo para limpiar el restaurante cinco veces en el segundo desafío, recibe un Bounty Janitor que limpia 30% más rápido que un Janitor tradicional.

Este es el hallazgo de mayor confianza del ciclo: fuente primaria corporativa, fecha explícita y condiciones de obtención concretas.

## Matriz de evidencia y discrepancias

| Tema | Evidencia | Estado |
|---|---|---|
| Arcade se rompe tras 6 usos | Gamezebo | Provisional |
| Pinball se rompe tras 10 usos | Gamezebo | Provisional |
| Arcade tras 10 usos | Observación comunitaria contemporánea | Disputado frente a Gamezebo |
| Reparación manual por clic | Gamezebo y Wiki | Provisional/corroborado |
| Janitor repara baños y arcades y recoge basura | Wiki comunitaria; Gamezebo corrobora máquinas | Provisional |
| Reparación sin costo | Gamezebo | Provisional |
| Awards manuales 20/200/1000 | Gamezebo | Provisional |
| Bounty roll limpia todo con un clic | EA, 2011 | Confirmado |
| Bounty Janitor 30% más rápido | EA, 2011 | Confirmado |

## Datos estructurados

Se creó `database/mechanics/maintenance_repairs_historical.csv` con 15 registros y 14 columnas. Cada registro contiene sistema, objeto/acción, condición, comportamiento, interacción manual, comportamiento del personal, magnitud/unidad, fuente, estado y alcance de versión.

Los registros de premios se mantienen también en el catálogo general de Awards; este CSV agrega la semántica operativa de mantenimiento y los límites de automatización/manualidad, sin duplicar filas de Awards.

## Límites que permanecen abiertos

- No se conocen los contadores internos exactos ni si cada subfamilia de arcade comparte el mismo umbral.
- No se resolvió el conflicto de 6 frente a 10 usos para arcade.
- No se conoce si el contador de usos se reinicia al reparar, si hay desgaste parcial o si existen estados intermedios.
- No se conoce el algoritmo de prioridad/cola del Janitor cuando coinciden basura, baños y máquinas averiadas.
- No se conoce si el Janitor puede reparar objetos de eventos o máquinas especiales de ingresos pasivos.
- No se ha demostrado que las reparaciones automáticas cuenten para Awards manuales.
- No se recuperaron sprites, animaciones ni archivos originales que representen el estado averiado.
- Los detalles de Bounty se limitan a la campaña oficial de 2011; no se extrapolan a builds anteriores ni a Gourmet Edition iOS.

## Fuentes

1. Gamezebo, *Restaurant City Walkthrough*: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
2. EA, *EA Launches Procter and Gamble’s First Social Gaming Campaign in Playfish Social Game Restaurant City*, 2011-06-30: https://news.ea.com/press-releases/press-releases-details/2011/EA-Launches-Procter-and-Gambles-First-Social-Gaming-Campaign-in-Playfish-Social-Game-Restaurant-City/default.aspx
3. Restaurant City Wiki, *Janitor*: https://restaurantcity.fandom.com/wiki/Janitor
4. Restaurant City Wiki, *Customers*: https://restaurantcity.fandom.com/wiki/Customers
5. Observación comunitaria taiwanesa sobre cambios de Halloween y máquinas: https://weedyc.pixnet.net/blog/posts/25216133
6. SuperCheats, *Faster Clean and Fix*, 2011-03-03: https://www.supercheats.com/facebook/restaurant-city/76/faster-clean-and-fix/

## Decisión para reconstrucción

Modelar el mantenimiento como tareas separadas (limpiar baño, reparar baño, retirar basura, reparar arcade, reparar pinball) y admitir tanto ejecución manual como despacho a Janitor. No fijar todavía umbrales de avería en el perfil histórico canónico: mantenerlos configurables por item/build y etiquetados como provisionales. La función Bounty debe representarse como una recompensa/evento temporal de 2011, no como una capacidad base universal.
