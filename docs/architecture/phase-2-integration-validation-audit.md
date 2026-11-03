# Phase 2 / Block 36 — Auditoría de integración y validación de esquema

## Estado
Artefactos de auditoría creados. No ejecutados: no se dispone de una instancia PostgreSQL conectada en esta sesión. La Etapa 2 sigue abierta y no debe marcarse como terminada.

## Hallazgo de infraestructura
Se inspeccionó la raíz del repositorio: contiene `README.md`, `database/` y `docs/`. En `database/` existen directorios de contenido, construcción, eventos, objetos, mecánicas, recetas y estaciones, pero no se encontró `database/migrations/` ni `database/tests/`. Los esquemas de `database/schema/` son archivos DDL de diseño, no una secuencia de migraciones ejecutada.

## Artefactos
- `database/schema/phase-2-integration-integrity-audit.sql`: auditoría de solo lectura para comprobar presencia de las tablas nuevas y dependencias, índices de concurrencia, claves foráneas, checks e índices.
- Este documento: alcance, prerequisitos y criterios de aceptación.

## Alcance auditado
Se comprueban las estructuras nuevas de los bloques 34 y 35 y sus dependencias críticas:
- Grupos de visitas, miembros, asignaciones de mesa y eventos de rotación.
- Liquidaciones de cuenta y líneas de pedidos.
- Reservas de recursos, estaciones, visitas, pedidos, eventos financieros y propinas.

## Orden mínimo de aplicación
1. Base de contenido y versiones (`phase-2-content-model-v2.sql`).
2. Estado de jugador/restaurante y geometría (`phase-2-player-restaurant-state.sql`).
3. Economía/progresión (`phase-2-economy-progression.sql`).
4. Mecánicas/servicio y empleados/clientes.
5. Inventario, simulación y sistemas analíticos requeridos por las FK.
6. Bloques de adquisición, ciclo de clientes, feedback, identidad, colas/capacidad y popularidad.
7. Bloque 34 (mesas/grupos/rotación).
8. Bloque 35 (liquidación y conciliación).
9. Ejecutar el SQL de auditoría y las pruebas transaccionales.

El orden definitivo debe extraerse de todas las FK reales y convertirse en migraciones versionadas; esta lista es una secuencia de dependencias de alto nivel, no una garantía de orden ejecutable.

## Criterios de aceptación de la Etapa 2
- Todos los DDL aplican desde una base limpia en PostgreSQL en un orden reproducible.
- Ninguna FK apunta a una tabla inexistente y todas las constraints quedan validadas.
- Índices únicos parciales protegen las asignaciones/reservas concurrentes.
- Las transacciones de asignación, split, liberación, cobro y devolución son idempotentes.
- Las relaciones visita/sesión/restaurante/estación/pedido/finanzas se prueban con fixtures.
- No hay tablas, índices ni ledgers duplicados entre bloques.
- Se registra una salida de pruebas reproducible, versión de PostgreSQL y hash de cada migración.
- Los datos históricos y los campos propuestos siguen distinguidos; ningún valor inventado se siembra como hecho.

## Bloqueo actual
No se puede afirmar que la Etapa 2 esté cumplimentada porque:
1. No se ejecutaron los DDL en PostgreSQL.
2. No existe aún un directorio de migraciones ni una suite de integración visible en el repositorio.
3. No se han validado las restricciones entre todos los bloques ni las transacciones concurrentes.
4. El SQL de auditoría también requiere una base ya migrada para poder ejecutarse.

## Siguiente acción técnica necesaria
Preparar una instancia PostgreSQL limpia, crear migraciones ordenadas y ejecutar toda la suite. Después corregir errores, volver a aplicar desde cero y guardar logs de validación en el repositorio. Hasta entonces, el estado correcto es **diseño documental avanzado, validación de base pendiente**.
