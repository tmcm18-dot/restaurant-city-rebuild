# Etapa 2 — octavo bloque: empleados, cocineros, camareros y clientes

**Estado:** diseño publicado; pendiente de integración y validación en PostgreSQL.  
**Fecha:** 2026-11-02.  
**Dependencias:** bloques 2, 3 y 4; complementa el bloque 7.

## Objetivo

Modelar el ciclo de vida y comportamiento de los empleados y clientes durante una sesión del restaurante: contratación, roles, habilidades si existen, turnos, trabajo, atención, paciencia, satisfacción y propinas.

## 1. Reutilización del modelo previo

Los bloques anteriores ya definen:
- `employees` y `employee_roles_v2`: empleados y roles base.
- `employee_level`, `movement_speed`, `current_state` y asignación espacial.
- `customer_visits` y `customer_orders`: visitas y pedidos.
- `actor_state_definitions`, `actor_state_transitions` y `actor_state_history`: estados y transiciones.
- `service_jobs` y `service_job_events`: tareas de servicio.
- `restaurant_financial_events`, `wallet_transactions` y `progression_events`: efectos económicos y progresión.

Este bloque amplía esos registros. No crea una segunda tabla de empleados, clientes, pedidos ni trabajos de servicio.

## 2. Roles de empleados

`employee_role_versions` vincula los roles existentes con una versión concreta y sus reglas. Permite conservar diferencias entre builds sin modificar el identificador base del rol.

Los nombres de roles y sus deberes exactos deben contrastarse con el cliente y las fuentes históricas. No se presupone que todas las versiones tengan los mismos roles.

## 3. Habilidades y progresión de empleados

- `employee_skill_definitions`: catálogo de habilidades versionado.
- `employee_skill_progress`: nivel y experiencia de cada empleado en cada habilidad.
- `employee_performance_events`: historial de acciones y resultados.

La estructura permite implementar habilidades o mejoras si se demuestra que existían. No se presupone que el juego original tuviera un sistema de experiencia individual para cada empleado.

## 4. Contratación, despido y turnos

`employee_employment_records` registra ofertas, contratación, suspensión, despido, renuncia y finalización de la relación laboral. Guarda el costo y las condiciones como snapshot, sin inventar salarios.

`employee_schedule_profiles` permite horarios configurables. `employee_work_sessions` vincula la actividad del empleado con una sesión real del restaurante.

La lógica debe impedir dos contratos activos incompatibles y mantener coherentes el estado de `employees`, el inventario de personal y los movimientos financieros. Esas reglas requieren transacciones o validadores adicionales.

## 5. Comportamiento de cocineros y camareros

El comportamiento se compone con:
- perfiles de rol;
- estados y transiciones del bloque 3;
- navegación y reservas de recursos;
- estaciones de servicio del restaurante;
- trabajos de servicio y sus eventos.

Ejemplo de flujo configurable: recibir tarea, desplazarse a estación, preparar o recoger pedido, completar trabajo y volver a una posición válida. La secuencia exacta debe obtenerse del código/capturas de cada versión, no fijarse como universal.

## 6. Tipos y comportamiento de clientes

- `customer_archetypes`: perfiles de comportamiento y preferencias por versión.
- `customer_spawn_profiles`: reglas de llegada y pesos de aparición.
- `customer_visit_behavior`: snapshot de paciencia, preferencias y estado de una visita.
- `customer_satisfaction_events`: cambios por eventos durante la atención.

Se conserva la identidad de cada visita en `customer_visits`; la extensión guarda sus características y evolución.

## 7. Paciencia, satisfacción y propinas

Paciencia y satisfacción se registran como valores separados. Los eventos explican qué provocó un cambio: espera, pedido, demora, servicio, error o salida. Los rangos y fórmulas se mantienen configurables y versionados.

`customer_tips` vincula la propina con la visita, el empleado cuando sea posible y los registros económicos correspondientes. Una propina debe contabilizarse exactamente una vez.

No se cargaron fórmulas de satisfacción, porcentajes de propina ni tiempos de paciencia sin evidencia.

## 8. Integridad y pruebas requeridas

1. Contratar y despedir empleados sin dejar contratos activos inconsistentes.
2. Compatibilidad entre empleado, rol y versión del juego.
3. Habilidades válidas para el rol, con progreso no negativo.
4. Sesiones laborales y sesiones del restaurante coherentes.
5. Estados válidos de cocinero/camarero y transiciones permitidas.
6. Clientes que abandonan por espera o completan la atención.
7. Satisfacción dentro del rango permitido y eventos reproducibles.
8. Propinas vinculadas a un movimiento económico único.
9. Repetición de eventos sin duplicar XP, ingresos o recompensas.

## 9. Límites históricos

Pendiente de verificar por build:
- lista completa de roles y empleados contratables;
- precios, salarios, condiciones y límites de contratación;
- si los empleados tenían niveles o habilidades independientes;
- velocidades, animaciones y prioridades de tareas;
- número y tipos de clientes;
- reglas de llegada, paciencia, satisfacción y propinas;
- impacto de decoración, empleados y servicio en la visita;
- diferencias de comportamiento entre 2009 y 2012.

## 10. Archivos y aceptación

- SQL: `database/schema/phase-2-employees-customers-ai.sql`
- Documento: `docs/architecture/phase-2-employees-customers-ai.md`

Criterios de aceptación documental:
- roles y reglas por versión;
- contratación, ciclo laboral y turnos;
- habilidades configurables sin asumir que existían;
- perfiles y aparición de clientes;
- paciencia, satisfacción y propinas;
- conexión con navegación, servicio y economía.

**Pendiente:** integrar el SQL con los bloques anteriores, validar restricciones y ejecutar pruebas en PostgreSQL. Este bloque no cierra la etapa 2.
