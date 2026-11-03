# Cierre de Etapa 2 — arquitectura y modelo de datos

**Fecha:** 2026-11-03  
**Estado:** CERRADA — validación estructural PostgreSQL aprobada  
**Repositorio:** `tmcm18-dot/restaurant-city-rebuild`

## Alcance del cierre

La Etapa 2 cubrió el modelo de contenido versionado, estado de jugador/restaurante, economía y progresión, mecánicas y servicio, empleados y NPC, inventario, objetos y layout, cliente-servidor, assets, UI, audio, localización, eventos, social, misiones, simulación, clientes, colas/capacidad, mesas, liquidaciones, seguridad, telemetría, accesibilidad, recuperación, observabilidad, administración, QA, releases y evolución de datos.

## Validación ejecutada

Se ejecutó el workflow de GitHub Actions sobre una instancia efímera PostgreSQL 16.15, creada desde cero. El runner aplicó los 36 archivos SQL de arquitectura en el orden definido en `database/migrations/phase-2-apply.sh`.

- [Ejecución de GitHub Actions — resultado success](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41640405528)
- Commit validado: `bb47ee3bf5d790d89161af063ac34ef4cde4bf82`
- PostgreSQL: `16.15`
- Archivos SQL aplicados: `36/36`
- Tablas en `rc2`: `365`
- Claves foráneas: `756`
- Restricciones CHECK: `946`
- Índices: `792`
- Auditoría de integridad: PASS
- Smoke tests: PASS
- Marcador final del log: `PHASE_2_POSTGRES_VALIDATION=PASS`

[Log de validación descargable como artefacto del workflow](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41640405528/artifacts/13233065988).

## Corrección encontrada durante la validación

La primera ejecución aplicó los 36 esquemas, pero el informe de auditoría falló por ordenar usando un alias dentro de una expresión. Se corrigió el `ORDER BY` en `phase-2-integration-integrity-audit.sql` y se ejecutó nuevamente todo desde una base limpia. La segunda ejecución completó auditoría y smoke tests sin errores.

La revisión también detectó definiciones duplicadas en los dos SQL del bloque 19. Se consolidó el catálogo canónico de métricas/reglas en el esquema de diagnósticos y se renombraron las muestras de métricas por servicio a `observability_service_metric_samples`, conservando el dominio de incidentes sin colisiones de nombres.

## Criterio de cierre satisfecho

- [x] Esquemas SQL versionados y almacenados en GitHub.
- [x] Orden de aplicación documentado y automatizado.
- [x] Aplicación completa desde una base PostgreSQL vacía.
- [x] Integridad referencial y constraints validadas.
- [x] Índices parciales críticos comprobados.
- [x] Auditoría de integración ejecutada.
- [x] Smoke tests ejecutados.
- [x] Log de ejecución archivado como artefacto.
- [x] Documentación de arquitectura actualizada con el resultado.

## Límites explícitos: no incluidos en este cierre

El cierre certifica **arquitectura, modelo de datos y aplicación estructural del DDL**. No certifica:
- Que todas las reglas propuestas sean mecánicas históricas del Restaurant City original.
- Que el catálogo completo de datos históricos ya esté importado.
- Que exista un servidor/runtime, interfaz, workers o servicios de negocio implementados.
- Que se hayan probado transacciones reales concurrentes entre servicios para asignación de mesas, splits de grupos, liquidaciones, devoluciones o simulación.
- Que el sistema esté listo para producción.

Esas tareas corresponden a implementación, importación de datos y pruebas funcionales en las etapas siguientes. Las propuestas modernas permanecen diferenciadas de los hechos históricos verificados.

## Declaración final

**ETAPA 2 — ARQUITECTURA Y MODELO DE DATOS: COMPLETADA Y CERRADA.**

La base propuesta se aplica de forma reproducible sobre PostgreSQL 16.15 y supera las verificaciones estructurales automatizadas. El cierre no debe interpretarse como finalización del videojuego ni como validación histórica de reglas que todavía requieren evidencia.
