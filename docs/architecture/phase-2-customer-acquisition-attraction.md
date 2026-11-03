# Phase 2 / Block 32 — Adquisición y atracción de clientes

## Objetivo
Modelar la procedencia de las visitas NPC y la atribución de campañas sin duplicar el registro canónico de visitas, los perfiles de aparición, la popularidad ni los sistemas de eventos/promociones.

## Estado de evidencia
Este bloque es una **propuesta de reconstrucción moderna**. No se dispone de evidencia primaria suficiente para afirmar que Restaurant City original tuviera campañas de adquisición configurables, canales de marketing, atribución por visita, coste por adquisición o métricas de conversión. No se deben sembrar campañas históricas ficticias.

La existencia de eventos, promociones y perfiles de aparición en el modelo previo no demuestra por sí misma que fueran mecanismos de adquisición de clientes.

## Modelo añadido

- `customer_acquisition_sources`: catálogo versionado de fuentes genéricas de llegada. Las familias son clasificadores de diseño, no canales históricos confirmados.
- `customer_acquisition_campaigns`: campañas genéricas de adquisición, reactivación, notoriedad o atracción asociada a eventos. Puede enlazar una promoción o versión de evento existente; no copia su calendario, elegibilidad, redenciones ni recompensas.
- `acquisition_campaign_sources`: relación entre campañas y fuentes admitidas, con prioridad y parámetros auditables.
- `customer_visit_acquisition_attributions`: atribución opcional 1:1 con `customer_visits`. Puede enlazar fuente, campaña y perfil de aparición; registra método, estado, instantánea e idempotencia.
- `customer_acquisition_metric_definitions` y `customer_acquisition_metric_observations`: definiciones versionadas y observaciones agregadas.

## Reutilización y límites
- `customer_visits` sigue siendo el ledger canónico de visitas.
- `customer_spawn_profiles` sigue definiendo perfiles de aparición; no se duplica.
- `promotion_campaigns` y `event_versions` se referencian, no se recrean.
- Las identidades persistentes del bloque 31 solo permiten contar personas únicas si existe un identificador estable y verificable.
- Las observaciones de popularidad del bloque 29 no se usan como fuente de atribución ni como sustituto de adquisición.
- No se altera economía, recompensas, demanda, popularidad ni configuración activa.

## Reglas analíticas
1. Una visita no equivale automáticamente a un cliente nuevo.
2. Separar visitas, identidades únicas, primeras visitas, retornos y casos desconocidos.
3. Toda tasa requiere numerador, denominador, ventana, deduplicación y zona horaria explícitos.
4. CPA/ROI exige gasto atribuible, moneda compatible, ventana y resultado atribuible; si falta cualquiera, no calcularlo.
5. La atribución debe proceder de eventos autoritativos del servidor o evidencia importada verificable; no deducirse de popularidad o spawn weights.
6. Campañas, canales, fechas, presupuestos y efectos históricos quedan pendientes de fuentes versionadas.

## Validación pendiente
- DDL no ejecutado en PostgreSQL.
- Verificar existencia y orden de migración de todas las FK en la base consolidada.
- Revisar semántica de deduplicación y corrección de atribuciones.
- Probar atribución concurrente e idempotente.
- No hay jobs, servicios, campañas, paneles ni lógica runtime implementados.

## Archivos
- `database/schema/phase-2-customer-acquisition-attraction.sql`
- `docs/architecture/phase-2-customer-acquisition-attraction.md`
