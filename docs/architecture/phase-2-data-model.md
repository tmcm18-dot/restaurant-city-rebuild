# Etapa 2 — modelo de datos histórico y versionado

**Estado:** diseño inicial documentado; pendiente de revisión y validación antes de importar datos.  
**Fecha:** 2026-11-02  
**Repositorio:** `tmcm18-dot/restaurant-city-rebuild`

## Objetivo

Diseñar una base que pueda representar distintas versiones de Restaurant City entre 2009 y 2012 sin fusionar silenciosamente datos incompatibles. El modelo describe la reconstrucción independiente; no pretende reproducir el esquema privado de Playfish.

## Diagnóstico del esquema anterior

El SQL inicial era útil como inventario de entidades, pero no alcanzaba para una reconstrucción histórica rigurosa:

- Las recetas estaban ligadas directamente a una versión y no había separación clara entre identidad canónica y ficha de cada build.
- La tabla puente receta-ingrediente no vinculaba explícitamente la versión del ingrediente.
- Los costes para aprender/preparar y las cantidades para subir de nivel necesitaban estructuras separadas.
- La procedencia se asociaba mediante un `record_type/record_id` genérico, sin integridad referencial real.
- Eventos y disponibilidad temporal requerían relaciones explícitas con recetas y recompensas.

## Decisiones del modelo v2

### 1. Identidad canónica + ficha por versión

Se separa la entidad estable de su representación en cada build:

- `recipes` → identidad de una receta.
- `recipe_versions` → nombre, categoría, desbloqueo, coste, disponibilidad y estado de verificación en una versión.
- `ingredients` → identidad canónica del ingrediente.
- `ingredient_versions` → nombre, rareza, grupo y atributos por versión.
- `items` / `item_versions` → identidad y propiedades versionadas de objetos.

Una misma receta puede tener distinto nombre, ingredientes, coste, desbloqueo o disponibilidad entre builds sin duplicarse ni perder su historial.

### 2. Ingredientes y mejoras son dos conceptos distintos

- `recipe_ingredients` representa ingredientes requeridos para aprender/preparar/servir según la fuente.
- `recipe_upgrade_requirements` registra el coste de ingredientes por nivel objetivo (1–10).
- No se calcula automáticamente el coste de mejora multiplicando la receta base. Esa regla solo podrá aplicarse cuando una fuente identificada por versión la confirme.

### 3. Evidencia y contradicciones

- `sources` registra cada fuente.
- `evidence_records` almacena una afirmación concreta, su localizador (página, sección, captura, archivo, símbolo de código) y confianza.
- `evidence_links` enlaza la afirmación con una o más entidades, e indica si la apoya, contradice, menciona o deriva de ella.
- Las contradicciones se conservan; no se sobrescribe un dato anterior solo porque una fuente sea más reciente.

### 4. Contenido temporal

Los eventos tienen una identidad y una ocurrencia versionada. Las ventanas de disponibilidad y recompensas se modelan en relaciones separadas. Esto permite representar, por ejemplo, un plato navideño que solo se pudo aprender durante un período, pero que siguió siendo mejorable para quienes lo habían desbloqueado.

### 5. Assets y derechos

Cada asset tendrá nombre, tipo, versión, SHA-256, tamaño, origen, estado de recuperación y estado de derechos. Un archivo no se considera recuperado/verificado solo por aparecer mencionado en una wiki o README.

## Entidades incluidas en el primer borrador SQL

| Dominio | Tablas |
|---|---|
| Versiones | `game_versions` |
| Fuentes y evidencia | `sources`, `evidence_records`, `evidence_links` |
| Ingredientes | `ingredients`, `ingredient_versions` |
| Recetas | `recipes`, `recipe_versions`, `recipe_ingredients`, `recipe_upgrade_requirements` |
| Objetos | `items`, `item_versions` |
| Eventos | `events`, `event_versions`, `event_recipe_availability`, `event_item_rewards` |
| Assets | `assets` |

## Reglas de calidad de datos

1. Todo registro importado debe tener fuente o quedar marcado explícitamente como dato de prueba.
2. Ninguna receta se asigna a una versión concreta si la fuente no identifica esa versión; se conserva como versión desconocida/provisional en el proceso de importación.
3. Nombres originales y grafías se conservan; equivalencias canónicas requieren evidencia.
4. No fusionar ingredientes singular/plural ni nombres parecidos sin corroboración.
5. No inferir cantidades de mejora desde la lista de ingredientes base.
6. Las recetas especiales se representan con tipo de disponibilidad, fechas y evidencia; no se mezclan con el catálogo estándar.
7. Los assets sujetos a derechos desconocidos/restringidos no se redistribuyen.

## Pendientes técnicos antes de importar

- Decidir cómo representar fuentes que abarcan un rango de versiones o no identifican build.
- Definir estrategia de claves para entidades aún sin identidad histórica confirmada.
- Añadir una validación referencial para `evidence_links.entity_id`, que es polimórfica.
- Revisar tipos numéricos de costes/cantidades cuando aparezcan datos primarios.
- Ejecutar el SQL en una base PostgreSQL de prueba y probar restricciones, índices y casos históricos.
- Preparar un importador CSV que conserve source_name, source_url, source_version, verification_status y notes.
- No sustituir el esquema original hasta aprobar y probar este borrador.

## Criterio para cerrar el primer bloque de etapa 2

- Modelo lógico revisado.
- SQL versionado guardado.
- Pruebas de creación de tablas y restricciones ejecutadas en PostgreSQL.
- Casos de prueba de recetas con cambios entre versiones, eventos limitados y contradicciones cargados correctamente.

## Conclusión

El primer bloque de etapa 2 deja definido el enfoque: datos históricos versionados, entidades canónicas separadas de sus fichas por build, cantidades de mejora independientes y evidencia trazable. Todavía no se declara completada la etapa 2: falta ejecutar y validar el esquema y después diseñar la importación y el modelo de estado del jugador/restaurante.
