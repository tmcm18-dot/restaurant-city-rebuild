# Cierre 5.3-C — asignación y desplazamiento de cocineros a estaciones

**Fecha:** 2026-11-03  
**Estado:** CERRADO en alcance funcional provisional y validado.  
**Commit validado:** `2bef6e8df412945b8c1a1a7100e9985be52a6271`

## Implementación

- Las definiciones de mobiliario de categoría `station` pueden declarar `workAccess: {x,y}`, un offset relativo al origen colocado.
- La colocación rechaza accesos fuera de la grilla, dentro de la huella de la propia estación o bloqueados por otro mobiliario.
- Una orden que reserva una estación con `workAccess` pasa a `awaiting_cook`; la estación reserva su capacidad y el inventario se consume una sola vez.
- El despachador selecciona un empleado `cook` idle por ID, calcula ruta A*, reserva el destino y mueve al cocinero un tile por tick.
- La preparación y su temporizador comienzan cuando el cocinero llega al punto de trabajo, no cuando se encola la orden.
- Si la ruta no está disponible, se libera la asignación y el sistema puede reintentar en ticks posteriores.
- Al completar la preparación, se libera la estación y el cocinero vuelve a idle.
- `inspectRestaurant` expone `assignedCookId`, `cookStatus`, `stationFurnitureId` y `assignedOrderId`; el estado JSONB existente persiste la asignación y el movimiento.

Las estaciones sin `workAccess` conservan el ciclo previo de preparación automática por ticks, para compatibilidad con fixtures existentes.

## Validación

- Core: [workflow 41727849700](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727849700), **success**, 49 pruebas aprobadas, 0 fallos.
- API/PostgreSQL: [workflow 41727849440](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727849440), **success**. Prueba autenticada: contratar cocinero, colocar estación con acceso, recibir cliente, crear/encolar pedido, despachar ruta, completar preparación, liberar estación y recuperar estado después de reiniciar el servicio.

## Parámetros provisionales y límites

- Punto de acceso relativo, velocidad de una celda por tick y prioridad por ID son reglas de esta reconstrucción, no datos confirmados del juego original.
- La asignación automática requiere que cada estación que la use declare `workAccess`; no se infiere desde sprites o imágenes históricas.
- No hay todavía coordinación de dos cocineros compartiendo estaciones con accesos complejos, turnos/energía, habilidades, colas de múltiples estaciones con prioridades históricas ni animaciones de cocina.
