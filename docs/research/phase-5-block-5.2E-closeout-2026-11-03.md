# Etapa 5 — Bloque 5.2-E: coordinación de tareas multiagente

**Fecha:** 2026-11-03  
**Estado:** implementado y validado  
**Commit validado:** `0712cd6e922012c5bab52a1dfdd9399631b21cf8`  
**Workflow:** [Phase 4 reconstruction core — run 41706963312](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41706963312)

## Implementación

- `queueEmployeeTask` registra tareas con tipo, rol requerido, destino, prioridad y duración en ticks.
- La cola valida roles admitidos, límites del restaurante y destinos que no estén ocupados por mobiliario.
- `dispatchEmployeeTasks` asigna tareas pendientes a empleados ociosos del rol requerido.
- El orden de asignación es determinista: prioridad descendente, ID de tarea ascendente y empleados por ID ascendente.
- Las tareas asignadas reservan su celda de destino para evitar doble asignación.
- El empleado navega hacia el destino evitando mobiliario, clientes y otros empleados.
- Al llegar, el empleado entra en estado de trabajo; la duración se descuenta por ticks y la tarea se completa automáticamente.
- Al completar, el empleado vuelve a estar disponible para una nueva asignación.
- La operación de despacho es un comando idempotente del mismo motor de dominio.

## Validación

- Sintaxis: PASS.
- Suite completa: **33 pruebas aprobadas, 0 fallidas**.
- Prueba de integración: dos roles distintos reciben tareas compatibles, las reservas son exclusivas, los agentes llegan y completan sus tareas, y ambos regresan al estado ocioso.
- Workflow final run 41706963312: conclusión `success`.

## Límites

- Las tareas son una abstracción genérica; todavía no están conectadas a pedidos, estaciones de cocina, servicio de mesas ni limpieza real.
- Prioridades, roles y duración son parámetros provisionales.
- No se modelan aún deadlocks complejos, turnos, fatiga, energía, preferencias ni comportamiento histórico de empleados.
- La coordinación multiagente básica queda validada, pero 5.2 permanece abierto hasta integrar salida física del cliente y el ciclo completo de visita.

## Archivos

- `reconstruction/core/src/engine.mjs`
- `reconstruction/core/test/employee-tasks.test.mjs`
- `reconstruction/core/package.json`
