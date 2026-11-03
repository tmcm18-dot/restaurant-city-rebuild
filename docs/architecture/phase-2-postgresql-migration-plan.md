# Etapa 2 — plan de migración y validación PostgreSQL

## Propósito
Aplicar desde una base PostgreSQL limpia todos los esquemas de reconstrucción de la Etapa 2 en un orden explícito, detenerse ante el primer error y guardar un log reproducible.

## Alcance
- 36 archivos SQL de bloques de arquitectura, incluyendo los bloques 28–35 y los modelos base.
- Auditoría de integridad de los bloques 34–35.
- Smoke tests estructurales para tablas, FK validadas, CHECK constraints e índices únicos parciales.

## Orden de ejecución
La secuencia ejecutable está definida en `database/migrations/phase-2-apply.sh`. Se aplica el modelo de contenido versionado primero, después estado de jugador/restaurante, economía, mecánicas y servicios; a continuación los sistemas que dependen de esos dominios; finalmente administración, QA, release y evolución de datos.

El archivo histórico/prototipo `database/schema/restaurant_city_schema.sql` queda excluido deliberadamente: crea tablas sin el namespace `rc2` y duplica conceptos del modelo versionado. No es una migración base de la Etapa 2.

## Corrección de colisión de observabilidad
El primer análisis de integración encontró que los dos SQL del bloque 19 declaraban `observability_metric_definitions`, `observability_metric_samples` y `observability_alert_rules` con estructuras diferentes. Se corrigió el modelo:
- `phase-2-observability-monitoring-diagnostics.sql` es propietario del catálogo canónico de métricas, muestras generales y reglas de alerta.
- `phase-2-observability-monitoring-incident-management.sql` reutiliza esas definiciones/reglas y conserva muestras por servicio en `observability_service_metric_samples`.
- Se actualizó la documentación para reflejar el contrato compartido.

## Ejecución automatizada
El workflow `.github/workflows/phase-2-postgres-validation.yml` crea una base temporal PostgreSQL 16 en GitHub Actions y ejecuta el runner. No utiliza credenciales externas ni una base productiva. Se activa en cambios de esquemas/migraciones/tests en `main` y admite ejecución manual.

## Criterios de aprobación
1. Todos los 36 archivos de esquema se aplican sin errores en una base limpia.
2. La auditoría de integridad termina correctamente.
3. Los smoke tests confirman las tablas críticas, claves foráneas y CHECK constraints validadas, y los índices parciales de concurrencia.
4. El job de GitHub Actions termina en estado `success` y se conserva el artefacto de log.
5. Las pruebas de transacciones de runtime (asignación concurrente, idempotencia, settlement/refunds y workflows de simulación) se mantienen como una fase posterior si aún no existe código de servicios; no deben confundirse con validación DDL.

## Límites
La automatización prueba que el DDL se instala y que ciertas invariantes estructurales existen. No demuestra que las reglas históricas propuestas sean correctas, ni implementa el runtime del juego. Las propuestas modernas continúan etiquetadas como tales.

## Estado
**APROBADO — ejecución PostgreSQL completada.**

- Workflow: [Phase 2 PostgreSQL validation](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41640405528).
- Commit validado: `bb47ee3bf5d790d89161af063ac34ef4cde4bf82`.
- Resultado: `success`.
- Motor: PostgreSQL 16.15.
- Esquemas aplicados: 36/36.
- Resultado de catálogo: 365 tablas, 756 claves foráneas, 946 CHECK constraints y 792 índices en `rc2`.
- Auditoría de integridad: aprobada.
- Smoke tests: aprobados.
- Log: [artefacto de validación](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41640405528/artifacts/13233065988).

La primera ejecución detectó una expresión de ordenamiento inválida en la consulta del informe de auditoría. Se corrigió y la segunda ejecución completa, desde una base vacía, terminó correctamente.

**Cierre de Etapa 2 aprobado para el alcance de arquitectura y modelo de datos.** Las pruebas de runtime, concurrencia real entre servicios, idempotencia transaccional de cobros y simulación quedan para la etapa de implementación, porque este repositorio todavía no contiene esos servicios ejecutables.
