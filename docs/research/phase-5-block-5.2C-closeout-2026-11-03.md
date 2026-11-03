# Etapa 5 — Bloque 5.2-C: asignación de mesas y ciclo de llegada

**Fecha:** 2026-11-03  
**Estado:** implementado y validado en CI  
**Commit validado:** `d09573a7aea311cea7fa48a7642d8bea9b4ad07b`  
**Workflow:** [Phase 4 reconstruction core — run 41706028142](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41706028142)

## Implementación

- El mobiliario de categoría `table` puede declarar asientos explícitos mediante `seats`, cada uno con una clave y un desplazamiento de celda de acceso respecto del origen de la mesa.
- La colocación valida que los accesos estén dentro del restaurante y fuera de la huella de la mesa; las claves de asiento no pueden repetirse en una misma mesa.
- `assignCustomerToAvailableTable` selecciona determinísticamente la primera mesa/asiento libre, reserva el asiento y calcula una ruta A* hasta la celda de acceso.
- Los asientos reservados por clientes en tránsito también se consideran ocupados.
- El movimiento por ticks cambia al cliente a `seated` al alcanzar el acceso reservado.
- Si la ruta queda bloqueada y no puede recuperarse, se libera la reserva y el cliente vuelve a `waiting` con causa de bloqueo.
- `settleCustomer` libera la reserva cuando termina el ciclo de pago; un cliente no puede apropiarse por el camino legado de un asiento ya reservado.
- Las definiciones de asientos se suministran explícitamente; no se inventan número de sillas, posiciones ni geometrías históricas.

## Validación

GitHub Actions ejecutó la suite completa del núcleo:
- Sintaxis: PASS.
- Pruebas: **28 aprobadas, 0 fallidas**.
- Casos nuevos: reserva de asiento, exclusión por ocupación, ruta hasta acceso, llegada y transición a sentado, ciclo de pedido/preparación/servicio/pago, liberación de asiento y validación geométrica de acceso.
- El run final 41706028142 terminó con conclusión `success`.

Los runs anteriores 41705862226 y 41705994602 detectaron defectos de transición al llegar y de liberación de asiento. Ambos se corrigieron antes del run final satisfactorio; no se consideran validaciones exitosas.

## Límites

- Es una política de reconstrucción independiente, no una afirmación sobre el algoritmo original de Playfish.
- La velocidad de una celda por tick sigue siendo provisional.
- El cliente visual todavía no consume este nuevo comando de asignación desde la API; la integración cliente/API forma parte del bloque 5.1.
- No se implementó todavía la llegada automática desde una entrada exterior ni el ciclo físico de salida.
- El bloque 5.2 continúa abierto: quedan navegación de empleados y coordinación multiagente.

## Archivos

- `reconstruction/core/src/engine.mjs`
- `reconstruction/core/test/tables.test.mjs`
- `reconstruction/core/package.json`
