# Etapa 5 — Bloque 5.2-D: navegación de empleados

**Fecha:** 2026-11-03  
**Estado:** implementado y validado  
**Commit validado:** `3f717276df3ec51799a751ef1327ad0f3285bf96`  
**Workflow:** [Phase 4 reconstruction core — run 41706568349](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41706568349)

## Implementación

- El estado del restaurante incorpora una colección de empleados y un contador de IDs.
- `hireEmployee` permite contratar roles explícitos `waiter`, `cook` y `cleaner`, mientras el restaurante está cerrado.
- El spawn reutiliza la búsqueda de celdas libres y ahora evita colisiones con mobiliario, clientes y empleados ya existentes.
- `setEmployeeDestination` calcula rutas A* deterministas, bloqueando huellas de mobiliario, posiciones de clientes y otros empleados.
- `advanceEmployeeMovement` actualiza empleados por tick, en orden estable, con una celda máxima por tick; replanifica si un paso queda bloqueado y marca bloqueo cuando no hay ruta.
- El movimiento de empleados se ejecuta en el mismo avance de simulación que el de clientes.
- El lector de estado tolera sesiones JSON antiguas que todavía no contienen el array de empleados.

## Validación

- Sintaxis: PASS.
- Suite completa: **31 pruebas aprobadas, 0 fallidas**.
- Casos nuevos: roles permitidos, spawn determinista sin solapamientos, navegación por ticks, obstáculos dinámicos de clientes/empleados y rechazo de destinos inválidos.
- Workflow final: run 41706568349, conclusión `success`.

## Límites

- El movimiento es navegación, no asignación automática de tareas ni IA de empleados.
- Los roles son etiquetas funcionales provisionales; no se afirma que reproduzcan atributos históricos.
- La política de velocidad de una celda por tick sigue siendo provisional.
- Falta coordinación multiagente: reserva de destinos/estaciones, prioridad de tareas, prevención de interbloqueos y asignación de trabajo.
- El bloque 5.2 continúa abierto hasta completar coordinación y ciclo físico de salida.

## Archivos

- `reconstruction/core/src/engine.mjs`
- `reconstruction/core/test/employees.test.mjs`
- `reconstruction/core/package.json`
