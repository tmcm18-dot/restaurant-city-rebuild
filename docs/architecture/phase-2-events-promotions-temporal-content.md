# Etapa 2 — sexto bloque: eventos, promociones y contenido temporal

**Estado:** diseño publicado; pendiente de integración y validación en PostgreSQL.  
**Fecha:** 2026-11-02.  
**Dependencias:** bloques 1 a 5, especialmente eventos/versiones, recetas, objetos, recompensas, jugadores y economía.

## Objetivo

Modelar cómo se activan los eventos temporales, cómo participa un jugador, cómo avanza por objetivos y cómo reclama recompensas. También separar campañas promocionales y actividades especiales como Gourmet King, Fan Freebies y Smoothie Station.

Este bloque amplía las tablas ya creadas en el bloque 1; no las reemplaza ni duplica su catálogo.

## 1. Relación con el modelo existente

El bloque 1 ya define:
- `events` y `event_versions`: identidad del evento y su presencia por versión/ventana temporal.
- `event_recipe_availability`: recetas disponibles durante un evento.
- `event_item_rewards`: objetos asociados a recompensas de eventos.
- `recipe_versions`: tipo de disponibilidad y vigencia por build.
- `assets`: registro de recursos y estado de recuperación.

El bloque 4 ya define:
- `reward_definitions` y `reward_grants`: catálogo y concesión de recompensas.
- `shop_offers` y `shop_purchases`: ofertas y compras.

Por eso, el bloque 6 agrega participación, objetivos, reclamos, campañas y actividades especiales.

## 2. Participación en eventos

`event_participations` registra la participación de cada jugador en una versión concreta del evento, con estado, fechas, snapshot e idempotencia.

`event_objectives` define tareas/objetivos configurables: recolectar, cocinar, servir, visitar, comprar, mejorar, interactuar socialmente, alcanzar una puntuación u otros objetivos. El tipo no afirma que todas esas tareas hayan existido históricamente.

`player_event_objective_progress` conserva el avance de cada jugador por objetivo.

## 3. Recompensas por hitos

`event_reward_tiers` relaciona hitos con recompensas versionadas. `event_reward_claims` registra el reclamo individual y enlaza el grant económico real.

La validación debe confirmar que:
- el jugador participa en el evento;
- cumplió los objetivos requeridos;
- el evento y el premio corresponden a la misma versión compatible;
- no reclamó antes el mismo hito;
- la concesión y el reclamo se registran una sola vez.

## 4. Promociones

`promotion_campaigns` modela campañas como descuentos, bundles, regalos, contenido destacado y cupones. Las campañas pueden enlazarse con ofertas existentes mediante `promotion_offer_links` y con premios mediante `promotion_reward_links`.

`promotion_redemptions` registra el uso por jugador y el resultado. Los límites de uso, códigos únicos, elegibilidad y fechas deben aplicarse en transacciones; no basta con validar desde el cliente.

No se cargaron códigos, descuentos ni precios históricos inventados.

## 5. Actividades especiales

`special_activity_definitions` y `special_activity_steps` permiten representar programas y estaciones especiales con reglas y evidencia por versión. `player_special_activity_progress` conserva el progreso individual.

La estructura permite documentar por separado:
- **Gourmet King:** desafío, pasos y recompensas, solo cuando se consigan las reglas concretas.
- **Fan Freebies:** disponibilidad y reclamo de contenido gratuito, con condiciones verificadas.
- **Smoothie Station:** actividad/estación y pasos vinculados a recetas de tipo `smoothie`, sin inventar ingredientes ni cantidades ausentes.

Estos nombres se modelan como posibles claves de actividad; no se presupone que hayan estado disponibles simultáneamente ni en todos los builds.

## 6. Fechas y versiones

Las ventanas temporales se guardan con timestamps y se vinculan a `game_version_id`. Las fechas deben interpretarse en la zona horaria documentada por la fuente. Si solo se conoce el día y no la hora, no se debe inventar precisión horaria.

La vigencia de una receta sigue en `recipe_versions.valid_from/valid_until` y su asociación con eventos en `event_recipe_availability`. La tabla de actividad no duplica ese dato.

## 7. Integridad y seguridad

1. La participación debe comprobar la ventana y las condiciones de elegibilidad.
2. El progreso se calcula a partir de eventos validados por el servidor.
3. Los reclamos y premios deben ser idempotentes y transaccionales.
4. Los premios deben ser compatibles con la versión del juego.
5. Las redenciones de promociones deben aplicar límites y evitar reutilización indebida.
6. Las recetas y objetos de eventos siguen enlazados al catálogo versionado del bloque 1.
7. Las actividades especiales no deben conceder premios sin una definición y evidencia correspondiente.

## 8. Límites de la evidencia

El esquema no incorpora cifras históricas inventadas. Siguen pendientes de verificar:
- fechas y duración exactas de cada evento;
- catálogo completo de recetas y objetos de cada evento;
- reglas, etapas y premios de Gourmet King;
- condiciones y calendario de Fan Freebies;
- recetas, ingredientes, cantidades y efectos completos de Smoothie Station;
- promociones, códigos, descuentos y requisitos por build;
- diferencias entre versiones 2009–2012.

El inventario de recetas de la fase 1 sirve como punto de partida, pero no sustituye la evidencia específica de cada evento/actividad.

## 9. Archivos y aceptación

- SQL: `database/schema/phase-2-events-promotions-temporal-content.sql`
- Documento: `docs/architecture/phase-2-events-promotions-temporal-content.md`

Criterios de aceptación documental:
- participación y progreso por evento;
- objetivos configurables y versionados;
- premios por hitos con reclamo idempotente;
- campañas promocionales y redenciones;
- actividades especiales configurables;
- separación explícita entre datos conocidos y pendientes.

**Pendiente:** integrar el SQL con los bloques anteriores, revisar compatibilidad entre versiones, ejecutar en PostgreSQL y escribir pruebas de ventanas, elegibilidad, objetivos, premios duplicados, redenciones y actividades especiales. El bloque no cierra la etapa 2.
