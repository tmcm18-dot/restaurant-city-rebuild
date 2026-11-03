# Etapa 5 — Bloque 5.4: paciencia, colas, grupos y preferencias

**Fecha:** 2026-11-03  
**Estado:** implementado y validado en core y API/PostgreSQL  
**Core:** [workflow 41709851568](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41709851568), **44 pruebas aprobadas**.  
**API/PostgreSQL:** [workflow 41709851276](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41709851276), conclusión `success`.

## Implementación

- El restaurante configura `customerPatienceTicks` y `queueCapacity`; ambos tienen valores por defecto explícitamente provisionales.
- La admisión rechaza nuevos clientes cuando se alcanza la capacidad de espera, independientemente de la capacidad total del local.
- Los clientes esperando reciben posición de cola, ticks de espera y contador de paciencia.
- La paciencia baja por tick mientras el cliente permanece en estado `waiting`; al agotarse, el cliente pasa a `rejected` con causa `patience_expired`.
- Al sentarse, el cliente sale de la cola y deja de consumir paciencia.
- `admitCustomerGroup` crea una llegada de grupo atómica, con ID compartido, tamaño, índice de miembro y preferencias.
- `assignCustomerGroupToAvailableTable` reserva en una misma mesa tantos asientos explícitos como miembros tenga el grupo, calcula rutas y evita duplicar reservas.
- Las preferencias admiten cocina preferida, etiquetas deseadas/no deseadas e ingredientes evitados.
- `evaluateCustomerRecipePreference` genera una puntuación explicable; una receta que contiene ingredientes evitados es rechazada antes de crear la orden.
- La API expone admisión de grupos y asignación de grupo a mesa; el test PostgreSQL comprueba que ambos miembros llegan y quedan sentados con asientos distintos.

## Validación

- Core: sintaxis PASS; **44 pruebas aprobadas, 0 fallidas**.
- API/PostgreSQL: test de grupo vía API PASS; migraciones, persistencia JSONB, comandos, eventos y validación general PASS.
- Runs finales: 41709851568 y 41709851276, ambos con conclusión `success`.

## Límites

- La paciencia, tamaño de grupo, capacidad de cola y pesos de preferencias son parámetros de reconstrucción, no constantes históricas verificadas.
- La evaluación de preferencias no pretende replicar el algoritmo de satisfacción original.
- No se implementaron aún afinidades sociales entre amigos, visitas recurrentes, grupos con preferencias individuales divergentes ni dispersión de un grupo al sentarse.
- El renderer y el cliente todavía no visualizan la cola ni los grupos desde la API.

## Archivos principales

- `reconstruction/core/src/engine.mjs`
- `reconstruction/core/test/customer-behavior.test.mjs`
- `reconstruction/core/test/customer-groups.test.mjs`
- `reconstruction/core/test/customer-preferences.test.mjs`
- `reconstruction/server/src/server.mjs`
- `reconstruction/server/test/server.test.mjs`
