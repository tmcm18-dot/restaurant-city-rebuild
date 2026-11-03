# Etapa 5 — Bloque 5.2-B: movimiento de clientes por ticks

**Estado:** implementación y validación automatizada completadas.

## Alcance implementado

- Cada cliente admitido recibe una posición inicial libre y determinista, seleccionada por recorrido de grilla.
- El estado de cada cliente incorpora posición, destino, ruta, estado de movimiento y causa de bloqueo.
- `setCustomerDestination` valida cliente, estado, límites y existencia de una ruta antes de aceptar el comando.
- Las rutas reutilizan A* ortogonal y evitan huellas de mobiliario y posiciones ocupadas por otros clientes.
- `advanceSimulation` avanza el reloj tick a tick y mueve cada cliente activo como máximo una celda por tick.
- La ruta planificada se conserva entre ticks para evitar oscilaciones por recalcular caminos equivalentes; se vuelve a planificar si el siguiente paso queda bloqueado.
- Al llegar, el cliente vuelve al estado `waiting`; si la ruta deja de ser viable, el movimiento se detiene con estado `blocked`.
- Los clientes sentados no pueden recibir órdenes de movimiento.
- El estado ampliado continúa dentro del objeto persistido JSONB que ya utiliza el runtime API.

## Pruebas automatizadas

Se añadieron seis pruebas para:

1. Asignación de posiciones iniciales distintas.
2. Avance de una celda por tick y llegada al destino.
3. Desvío de mobiliario y comprobación en cada tick de que no se atraviesan sus celdas.
4. Rechazo de destinos inaccesibles sin alterar el estado original.
5. Rechazo de movimiento de clientes sentados y de destinos fuera de límites.
6. Rechazo de admisión cuando no existe ninguna celda libre de aparición.

## Parámetros y fidelidad histórica

El avance de una celda por tick, el punto de aparición y el orden de actualización son reglas provisionales de esta reconstrucción. No se presentan como valores ni comportamiento confirmados del Restaurant City original. La simulación todavía no incluye velocidad variable, animación, colisiones suaves, pathfinding de empleados ni asignación automática de mesas.

## Validación

- Workflow final de núcleo: [run 41702127838](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41702127838) — `success`.
- Validación de sintaxis: `success`.
- Suite completa: 25 pruebas aprobadas, 0 fallos; incluye la aserción por tick de que el cliente nunca atraviesa el footprint del mobiliario.
- Workflow previo de implementación: [run 41701995543](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41701995543) — `success`.

## Archivos principales

- `reconstruction/core/src/engine.mjs` — estado de agentes, destinos y avance por ticks.
- `reconstruction/core/test/movement.test.mjs` — pruebas de movimiento.
- `reconstruction/core/package.json` — sintaxis del nuevo conjunto de pruebas.

## Pendiente para cerrar el bloque 5.2

- Integrar navegación de clientes con la asignación de mesas y el ciclo de visita.
- Implementar agentes empleados, tareas y desplazamiento.
- Resolver prioridades y conflictos de múltiples agentes en espacios estrechos.
- Añadir persistencia/versionado explícito del estado de movimiento y pruebas de recuperación del runtime API.
- Reemplazar los parámetros provisionales por valores históricos solo cuando exista evidencia verificable.
