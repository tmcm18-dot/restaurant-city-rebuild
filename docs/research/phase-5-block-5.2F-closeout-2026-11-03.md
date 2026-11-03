# Etapa 5 — Bloque 5.2-F: salida física y persistencia del ciclo de visita

**Fecha:** 2026-11-03  
**Estado:** implementado y validado en core y API/PostgreSQL  
**Validación de dominio:** [workflow 41707451987](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41707451987), 35 pruebas aprobadas.  
**Validación API/PostgreSQL:** [workflow 41708213066](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41708213066), conclusión `success`.

## Implementación

- Se puede configurar una celda de salida mientras el restaurante está cerrado; el destino debe estar dentro del local y libre de mobiliario.
- Al completar el pago, el cliente libera inmediatamente su asiento y, si hay salida configurada, pasa a `leaving` con ruta A* hacia la salida.
- El movimiento por ticks completa el estado `departed` al llegar a la salida.
- Los clientes que salen permanecen activos para la regla de cierre: no se puede cerrar el restaurante hasta que terminen la salida.
- La navegación de clientes considera posiciones de empleados como obstáculos, tanto al planificar como durante el movimiento y la salida.
- La API expone comandos para configurar la salida, asignar mesa, contratar empleados, asignar destinos, encolar tareas y despachar tareas.
- La prueba de integración con PostgreSQL cubre reserva de asiento, orden, preparación, servicio, pago, salida, finalización de tarea de empleado, cierre, idempotencia y recuperación tras reiniciar el servidor.
- El JSONB conserva los nuevos estados de clientes, empleados, tareas, rutas y salida sin requerir una migración de columnas para cada nuevo campo.

## Validación

- Core: sintaxis y suite completa PASS; 35 pruebas aprobadas, 0 fallidas.
- API/PostgreSQL: esquema limpio, migraciones, comandos idempotentes, concurrencia, recibos/eventos, cierre del ciclo y recuperación tras reinicio PASS.
- El test de API registra 19 comandos aceptados/eventos y 20 recibos al incluir un intento de cierre rechazado; esa diferencia es intencional y queda auditada.

## Límites

- La entrada y salida son puntos configurados dentro de la grilla, no una reconstrucción verificada de las puertas o límites de mapa históricos.
- La salida es movimiento ortogonal dentro del restaurante; no modela todavía una transición a escena exterior.
- El flujo API está probado, pero el cliente web todavía no ofrece una interfaz conectada a estos comandos.
- Los parámetros de velocidad y las reglas de navegación siguen siendo propuestas de reconstrucción.

## Archivos principales

- `reconstruction/core/src/engine.mjs`
- `reconstruction/core/test/customer-exit.test.mjs`
- `reconstruction/server/src/server.mjs`
- `reconstruction/server/test/server.test.mjs`
