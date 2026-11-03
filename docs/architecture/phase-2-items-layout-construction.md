# Etapa 2 — séptimo bloque: objetos, muebles, construcción y distribución

**Estado:** diseño publicado; pendiente de integración y validación en PostgreSQL.  
**Fecha:** 2026-11-02.  
**Dependencias:** bloques 1 y 2, con apoyo del bloque 3 para navegación y colocación.

## Objetivo

Completar el modelo de objetos y construcción del restaurante: dimensiones, huellas, rotación, funciones, representación visual, superficies, ampliaciones, colocación, almacenamiento y restauración de diseños.

## 1. Reutilización de tablas existentes

Los bloques anteriores ya definen:
- `items` y `item_versions`: identidad del objeto y atributos por versión.
- `restaurant_floors`, `restaurant_tiles`: pisos y cuadrícula.
- `placed_items`, `placed_item_cells`: instancias y celdas ocupadas.
- `inventory_items`, `inventory_movements`: existencias y movimientos.
- `placement_checks`: validación previa de colocación.
- `navigation_nodes` y `navigation_edges`: navegación sobre el espacio transitable.
- `assets`: referencias a recursos visuales con estado y derechos.

Este bloque agrega metadatos espaciales y funcionales que faltaban, sin duplicar esas tablas.

## 2. Catálogo espacial de objetos

`item_footprint_profiles` define ancho y alto en celdas, pivote, modo de rotación, huellas por orientación, altura y si el objeto bloquea movimiento o colocación.

La huella no se debe deducir solamente de la imagen. Se necesita dato de catálogo, código del cliente o evidencia visual suficiente. Si una orientación cambia el ancho y el alto, `rotation_footprints` puede guardar la transformación específica de ese build.

## 3. Funciones de los objetos

`item_function_profiles` permite asociar una función versionada a un objeto: cocina, servicio, asiento, decoración, navegación, almacenamiento, ampliación u otra. Las reglas quedan en JSON para no imponer comportamientos históricos no verificados.

## 4. Representación visual

`item_visual_profiles` enlaza el objeto con un asset existente y guarda capa, prioridad de dibujo y desplazamientos del ancla. Es importante porque el cliente inspeccionado utiliza prioridades de dibujo y offsets; no debe ordenarse todo solamente por coordenada Y.

La tabla registra metadatos. No recupera ni incorpora automáticamente imágenes o SWF protegidos.

## 5. Colocación, movimiento y rotación

`placed_item_state_events` conserva el historial de colocar, mover, rotar, mejorar, configurar, almacenar, quitar y restaurar objetos.

`item_placement_audit` conserva la decisión de validación y sus códigos de fallo. `placed_item_cells` sigue siendo la ocupación materializada: su clave primaria impide que dos objetos ocupen la misma celda del mismo piso.

La operación de colocación debe ejecutarse en una transacción:
1. identificar el restaurante, piso y versión del objeto;
2. resolver huella, pivote y rotación;
3. calcular todas las celdas ocupadas;
4. verificar límites del piso/restaurante, terreno, obstáculos y reglas;
5. insertar la instancia y las celdas ocupadas;
6. actualizar inventario y registrar el movimiento;
7. guardar el resultado de auditoría.

La validación del piso y la pertenencia del piso al restaurante necesitan una comprobación de servicio o trigger; las FK actuales no expresan por sí solas esa igualdad.

## 6. Pisos, paredes y superficies

`surface_definitions` registra superficies por versión: pisos, paredes, bordes y terreno. `restaurant_surface_placements` asocia una superficie con un piso y una celda o segmento de pared.

La geometría exacta de paredes, puertas y límites deberá definirse con evidencia del cliente y capturas. No se presupone que cada build use la misma representación.

## 7. Ampliaciones

`restaurant_expansion_definitions` define ampliaciones de ancho, alto, piso o sala, con requisitos y precios versionados. `restaurant_expansion_purchases` guarda la compra, el estado y las dimensiones antes/después.

La compra y la actualización real del restaurante deben ser atómicas. También deben generarse las nuevas filas de pisos/celdas que correspondan y verificarse que los objetos existentes sigan dentro de los límites.

No se cargaron precios, tamaños máximos ni niveles requeridos sin evidencia.

## 8. Guardado y restauración de diseños

`restaurant_layout_snapshots` conserva snapshots del diseño por motivo y versión de formato. Sirve para respaldar ampliaciones, migraciones y restauraciones. El formato debe tener un esquema versionado para poder migrar snapshots antiguos.

## 9. Integridad y pruebas requeridas

1. Rotación 0/90/180/270 y huellas no cuadradas.
2. Colisiones entre objetos y límites de piso.
3. Objetos que bloquean movimiento frente a objetos decorativos transitables.
4. Consistencia entre inventario, movimientos y objetos colocados.
5. Piso perteneciente al restaurante correcto.
6. Ampliaciones con objetos ya colocados cerca del borde.
7. Restauración de snapshots y compatibilidad de versiones.
8. Orden de dibujo y offsets visuales por build.

## 10. Límites históricos

El esquema no afirma que todos los objetos tengan las mismas huellas o funciones en todas las versiones. Quedan pendientes de recuperar:
- catálogo completo de objetos y sus IDs originales;
- dimensiones, pivotes y rotaciones por objeto;
- reglas de colisión y objetos transitables;
- precios, requisitos y límites de ampliaciones;
- catálogo de pisos, paredes y decoraciones;
- assets visuales y licencias;
- cambios de comportamiento entre builds 2009–2012.

## 11. Archivos y aceptación

- SQL: `database/schema/phase-2-items-layout-construction.sql`
- Documento: `docs/architecture/phase-2-items-layout-construction.md`

Criterios de aceptación documental:
- metadatos espaciales y funcionales por versión;
- historial de cambios de objetos colocados;
- superficies y ampliaciones modeladas;
- snapshots de distribución;
- reglas de integridad y pruebas identificadas.

**Pendiente:** integrar con los bloques anteriores, validar dependencias y ejecutar en PostgreSQL. Este bloque no cierra la etapa 2.


## Evidencia histórica recuperada (2026-11-03)

Auditoría: [restaurant-layout-construction-audit-2026-11-03.md](../research/restaurant-layout-construction-audit-2026-11-03.md).

Datos estructurados:
- [Dimensiones interiores por fuente](../../database/construction/interior_dimensions_historical.csv)
- [Expansiones exteriores por fuente](../../database/construction/outdoor_expansions_historical.csv)
- [Reglas históricas de construcción y colocación](../../database/construction/construction_placement_rules_historical.csv)

Playfish confirmó tres layouts guardados (slots 2 y 3 en niveles 10 y 20), la acción de guardar todos los objetos al inventario, el tileado exterior desde enero de 2010, stacking de un lote específico y giro del Magical Cupid Statue. Las tablas de tamaño por nivel y expansión exterior siguen en conflicto entre Gamezebo y Wiki. Mantener las huellas, pivotes, colisiones y rotación universal como provisionales.
