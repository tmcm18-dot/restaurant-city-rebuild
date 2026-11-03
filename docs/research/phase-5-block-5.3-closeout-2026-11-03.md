# Etapa 5 — Bloque 5.3: estaciones de cocina y colas de preparación

**Fecha:** 2026-11-03  
**Estado:** implementado y validado en core y API/PostgreSQL  
**Core:** [workflow 41708923423](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41708923423), 38 pruebas aprobadas.  
**API/PostgreSQL:** [workflow 41708870405](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41708870405), conclusión `success`.

## Implementación

- El mobiliario puede declararse como estación de cocina con `category: "station"`, `stationType` y `stationCapacity`.
- Cada estación mantiene los IDs de órdenes activas y limita los trabajos simultáneos a su capacidad.
- Las órdenes registran el tipo de estación requerido.
- `startPreparation` conserva el inicio directo y comprueba capacidad disponible antes de consumir ingredientes.
- `queuePreparation` encola explícitamente una orden para el tipo de estación requerido.
- `advanceStationQueues` despacha por FIFO/ID en cada tick, asigna la primera estación compatible con capacidad libre y consume ingredientes al iniciar.
- Las reservas de ingredientes consideran las órdenes que ya están en cola para evitar sobreasignación del inventario.
- Cuando la preparación llega a `ready`, la estación libera automáticamente su slot y puede comenzar otra orden en el mismo tick.
- La API expone `QUEUE_PREPARATION`; los datos de cola, estación y orden se guardan en el estado JSONB existente.

## Validación

- Core: sintaxis PASS; **38 pruebas aprobadas, 0 fallidas**.
- Casos nuevos: capacidad limitada, rechazo de estación ocupada sin consumo de stock, liberación al completar, tipo de estación incompatible, despacho FIFO y consumo al inicio.
- API/PostgreSQL: la prueba de integración configura una estación, encola una orden, verifica la reserva, avanza ticks, comprueba la liberación y valida persistencia/reinicio. Todos los pasos del workflow finalizaron en `success`.

## Límites

- Los tipos de estación y capacidades son datos configurados/provisionales, no equivalencias históricas demostradas para cada mueble.
- La cola asigna órdenes a estaciones, pero todavía no reserva automáticamente un empleado cocinero para cada orden.
- No se implementaron aún recetas multiestación, preparación paralela por etapas, averías ni mejoras de estación.
- Los tiempos de preparación siguen siendo parámetros del perfil y no se atribuyen a una versión histórica concreta.

## Archivos principales

- `reconstruction/core/src/engine.mjs`
- `reconstruction/core/test/stations.test.mjs`
- `reconstruction/server/src/server.mjs`
- `reconstruction/server/test/server.test.mjs`
