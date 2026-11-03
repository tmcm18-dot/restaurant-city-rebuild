# Inventario preliminar de mecánicas

Este inventario reúne sistemas reportados en fuentes secundarias y comunitarias. Cada mecánica debe vincularse a una versión y evidencia antes de convertirse en requisito definitivo.

| Sistema | Elementos a investigar | Estado |
|---|---|---|
| Economía | monedas, ingresos, gastos, precios y recompensas | Provisional |
| Gourmet Points | obtención, progresión y desbloqueos | Provisional |
| Approval Rating | cálculo, variaciones y efectos | Parcial: deltas +/−0,01 y +/−0,1 en conflicto; popularidad y eficiencia separadas; baños/arcades pendientes |
| Empleados | chef, waiter, janitor, bartender; contratación y asignación | Parcial: contratación, roles principales y cambio de energía 2010 documentados; bartender y parámetros por build pendientes |
| Energía/turnos | disponibilidad, pausas y recuperación | Parcial: sistema antiguo y eliminación oficial del descanso el 2010-05-31 documentados; tasa 3x/5x y turnos posteriores pendientes |
| Menú | selección de platos y capacidad de servicio | Parcial: flujo de servicio y abandono documentados; capacidad derivada de empleados no normativa |
| Cocina | tiempos, colas, preparación y calidad | Parcial: mediciones comunitarias 2009 registradas; parámetros de build y límites reales pendientes |
| Recetas | ingredientes, niveles de mejora y desbloqueos | Provisional |
| Mercado | compra e intercambio de ingredientes | Provisional |
| Regalos/vecinos | visitas, interacciones y límites | Provisional |
| Jardín | parcelas, cultivo, cosecha e ingredientes | Provisional |
| Food Quiz | preguntas, respuestas y recompensas | Provisional |
| Gourmet King | competencia, puntuación y premios | Provisional |
| Decoración | colocación, rotación, espacio y efectos | Provisional |
| Premios | logros, hitos y recompensas | Provisional |
| Eventos | contenido temporal y campañas | Pendiente de versionado |
| Arcade | minijuegos y recompensas | Provisional |
| Ganancias offline | acumulación, límites y cálculo | Provisional |
| Cámara/álbum | captura y publicación social | Provisional |

## Preguntas técnicas por sistema

- ¿Qué estado se guarda en servidor y qué estado se calcula en cliente?
- ¿Qué límites existen por sesión, jugador o día?
- ¿Qué reglas cambian entre 2009, 2010, 2011 y 2012?
- ¿Qué ocurre en desconexión, cierre del juego o visita de vecinos?
- ¿Qué datos pueden recuperarse de archivos y cuáles solo de evidencia visual?


## Investigación de clientes, servicio y popularidad

Expediente: [`customer-service-popularity-audit-2026-11-02.md`](../research/customer-service-popularity-audit-2026-11-02.md). Datos estructurados: [`customers_service_popularity_historical.csv`](../../database/mechanics/customers_service_popularity_historical.csv).

Estado: parcial. Las discrepancias de popularidad (+/-0,01 Gamezebo frente a +/-0,1 Wiki), baños y comportamiento de clientes arcade permanecen abiertas. Los tiempos son mediciones comunitarias fechadas en mayo de 2009, no constantes universales.
