# Phase 2 / Block 33 — Aforo, capacidad y gestión de colas

## Objetivo
Representar capacidad operativa, admisión de clientes, espera en cola y asignación de asientos/mesas, reutilizando visitas, estaciones, reservas de recursos y navegación existentes.

## Estado de evidencia
El esquema es una **propuesta de reconstrucción moderna**. No se incorporan valores históricos de aforo, cantidad de mesas, plazas por mesa, tamaño de grupos, prioridad de cola, límites de espera ni políticas de admisión sin evidencia primaria asociada a una versión concreta.

El código comunitario inspeccionado contiene estados de visita, estaciones de servicio, nodos de navegación y reservas genéricas de recursos. Esto respalda que el modelo técnico puede reutilizar esos conceptos; no demuestra por sí solo que cada regla de este bloque existiera en el juego original.

## Modelo añadido

- `restaurant_capacity_profiles`: configuración versionada de capacidad y admisión, con límites opcionales y reglas explícitas.
- `restaurant_session_capacity_profiles`: fija qué perfil se aplicó a una sesión y conserva una instantánea.
- `customer_queue_entries`: una entrada opcional por visita, con estado, cola, posición orientativa y marcas temporales.
- `customer_queue_events`: historial auditable de cambios de posición y estado.
- `customer_queue_seating_links`: enlaza una entrada de cola con una reserva existente y, opcionalmente, una estación de mesa.
- `restaurant_capacity_observations`: snapshots de ocupación, espera, disponibilidad y rechazos.

## Reutilización de estructuras existentes

- `customer_visits`: registro canónico de la visita NPC.
- `actor_reservations`: bloqueo autoritativo de recursos `seat`/`table`; no se crea otro sistema de reservas.
- `service_stations`: referencia a estaciones existentes, incluidas las clasificadas como `table`.
- `navigation_nodes`: referencia a nodos de navegación existentes, incluidos los de tipo `seat`.
- `customer_service_outcomes`: fuente para reconciliar tiempos de espera y resultados de servicio.
- `restaurant_floors`, `restaurant_tiles`, `placed_items` y `placed_item_cells`: geometría y ocupación espacial ya modeladas.

No se duplican muebles, mesas, visitas, trabajos de servicio ni rutas.

## Reglas e invariantes

1. La ocupación efectiva debe derivarse de visitas activas y reservas vigentes del servidor, no de contadores enviados por el cliente.
2. Una posición de cola es un dato mutable de ordenación; la identidad estable es la entrada de cola.
3. La actualización de posiciones debe serializarse por cola/sesión para evitar posiciones duplicadas o saltos de turno.
4. Una reserva de asiento o mesa debe ser compatible con la sesión, el actor y la estación correspondiente.
5. El enlace de asiento no reemplaza a `actor_reservations`; esta última conserva el bloqueo del recurso.
6. No asumir que cada NPC ocupa una plaza, que toda mesa admite clientes o que el tamaño de mesa se conoce.
7. El tiempo de espera se calcula con marcas temporales autoritativas y se reconcilia con el resultado de servicio.
8. Política de admisión, prioridades, grupos, aforo y tiempos límite quedan sin definir hasta contar con evidencia versionada.

## Dependencias inspeccionadas

- `phase-2-player-restaurant-state.sql`: `restaurants`, `restaurant_floors`, `restaurant_tiles`, `placed_items`, `placed_item_cells`, `restaurant_sessions`, `customer_visits`.
- `phase-2-mechanics-and-service.sql`: `navigation_nodes`, `actor_reservations`, `service_stations`, `service_jobs`, `placement_checks`.
- `phase-2-customer-lifecycle-service-popularity.sql`: `customer_service_outcomes` y métricas de servicio.
- `phase-2-customer-acquisition-attraction.sql`: atribución de llegada separada de admisión y espera.

## Validación pendiente

- DDL no ejecutado en PostgreSQL.
- Verificar orden de migraciones y todas las claves foráneas en la base consolidada.
- Probar concurrencia en admisión, actualización de cola y reserva/liberación de asientos.
- Definir tratamiento de interrupciones, desconexiones, visitas abandonadas y sesiones cerradas.
- No hay lógica runtime, simulación de colas, UI de espera ni pruebas de integración implementadas.

## Archivo SQL
`database/schema/phase-2-restaurant-capacity-queues-seating.sql`
