# Phase 2 / Block 34 — Gestión de mesas, asignación de grupos y rotación de asientos

## Estado
Diseño documental guardado. DDL no ejecutado en PostgreSQL; no existe implementación runtime derivada de este bloque.

## Objetivo y límites
Modelar la asignación de una mesa a un conjunto explícito y opcional de visitas NPC, registrar cambios de composición y medir la ocupación/rotación a partir de eventos. No se afirma que el Restaurant City original tuviera grupos persistentes, reservas de mesas, limpieza obligatoria ni reglas específicas de rotación.

## Dependencias verificadas
Se recuperaron de `main` y revisaron los esquemas:
- `database/schema/phase-2-restaurant-capacity-queues-seating.sql` — SHA `6420d3a0daaf7f0c7fbce19956a988c6e5e74f18`.
- `database/schema/phase-2-mechanics-and-service.sql` — SHA `9f63d148feea114eb1e76b29de6c086f784b52b4`.
- `database/schema/phase-2-player-restaurant-state.sql` — SHA `fb27dbe751d1167a89a756f2a470f97d3e4a7f0d`.
- `database/schema/phase-2-customer-lifecycle-service-popularity.sql` — SHA `8d1eed08dad2ace4ee0b072b3e7c3e930750f31c`.

## Modelo existente reutilizado
- `customer_visits`: identidad canónica de cada visita NPC.
- `customer_queue_entries`: estado/orden de espera, una entrada por visita.
- `customer_queue_seating_links`: vínculo simple entre una entrada y una reserva.
- `actor_reservations`: bloqueo exclusivo de recursos `seat`, `table`, `station`, etc.; conserva su índice único parcial para reservas activas.
- `service_stations`: referencia a estaciones de tipo `table`.
- `customer_service_outcomes`: resultados de servicio, sin duplicarlos.
- `service_jobs`: trabajo operativo existente, sin añadir un segundo sistema de servicio.

## Estructuras añadidas
| Tabla | Función |
|---|---|
| `customer_seating_groups` | Grupo explícito y opcional dentro de una sesión. |
| `customer_seating_group_members` | Historial de pertenencia de visitas a grupos. |
| `restaurant_table_assignments` | Asignación de un grupo a una estación/mesa y a su reserva de recurso. |
| `restaurant_table_turnover_events` | Registro auditable de cambios de ocupación y liberación. |

## Decisiones de integridad
1. Una visita puede pertenecer a un solo grupo activo; los cambios cierran la pertenencia previa y registran la nueva.
2. El tamaño del grupo se calcula desde miembros activos en un instante. No se fija capacidad de mesa ni tamaño histórico de grupo.
3. La exclusividad de mesa continúa dependiendo de `actor_reservations`; la asignación debe apuntar a una reserva que bloquee la misma mesa.
4. `customer_queue_seating_links` sigue siendo un enlace individual. No se duplica una reserva para cada miembro del mismo grupo.
5. La asignación activa por grupo y por estación se limita mediante índices parciales.
6. Los eventos permiten calcular intervalos de ocupación/rotación, pero no imponen fases históricas de limpieza ni reasignación automática.
7. Reglas de transición, ownership de estación/sesión, actor group mapping y liberación atómica necesitan validación transaccional en servicio o constraints/triggers adicionales.

## Evidencia y cautelas históricas
La inspección de código comunitario 0.9.143a permite estudiar navegación, estaciones y comportamiento de actores, pero no prueba un sistema de party grouping persistente ni métricas históricas de turnover. Este bloque es una extensión de reconstrucción moderna y queda marcado como propuesta. No inventa cantidades, tiempos, prioridades, aforo o capacidades.

## Validación pendiente
- Ejecutar DDL en PostgreSQL en el orden de migraciones real.
- Verificar referencias y restricciones entre restaurante, sesión, estación, visita y reserva.
- Probar asignación concurrente de una mesa, splits/transferencias de grupos, cancelación y liberación idempotente.
- Añadir pruebas de transición de estados y reconciliación entre asignación y `actor_reservations`.
- No integrar con popularidad, demanda ni recompensas sin reglas versionadas y evidencia.

## Próximo trabajo
Continuar con el bloque 35 después de revisar el inventario de estructuras existentes para no repetir modelos de limpieza, estaciones, personal, tareas o servicio.
