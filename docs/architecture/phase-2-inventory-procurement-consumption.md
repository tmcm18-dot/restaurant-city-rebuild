# Etapa 2 — noveno bloque: inventario, ingredientes y abastecimiento

**Estado:** diseño publicado; pendiente de integración y validación en PostgreSQL.  
**Fecha:** 2026-11-02.  
**Dependencias:** bloques 1, 2, 3, 4 y 7; complementa el bloque 8.

## Objetivo

Definir cómo el restaurante obtiene, almacena, reserva, consume y reconcilia ingredientes y objetos. El inventario actual ya existe en el bloque 2; este bloque agrega trazabilidad operativa sin duplicar sus tablas.

## 1. Estructuras reutilizadas

- `inventory_ingredients`: saldo actual por ingrediente y restaurante.
- `inventory_items`: saldo actual por objeto y restaurante.
- `inventory_movements`: libro de movimientos de stock.
- `ingredient_versions` e `item_versions`: catálogo versionado.
- `recipe_ingredients`: ingredientes y cantidades por receta y tipo de requisito.
- `service_jobs` y `customer_orders`: origen de la preparación.
- `shop_purchases`, `wallet_transactions` y `reward_grants`: compras y recompensas.
- `placed_items` y `placed_item_state_events`: objetos instalados en el restaurante.

No se crean segundas tablas de inventario, movimientos, recetas, pedidos ni compras.

## 2. Capacidad de almacenamiento

- `inventory_capacity_profiles`: reglas de capacidad por versión.
- `restaurant_inventory_profiles`: perfil aplicado a un restaurante.
- `inventory_stock_snapshots`: fotografías de saldos para auditoría y recuperación.

Los límites se mantienen configurables y sin valores predeterminados históricos inventados. Solo se aplicarán cuando exista evidencia de la capacidad correspondiente.

## 3. Compra y obtención de ingredientes

`ingredient_acquisitions` registra el ingreso de ingredientes por compra, recompensa, regalo, evento, concesión administrativa o migración.

Cada adquisición debe vincularse con un movimiento del inventario. Cuando hay costo, debe vincularse también con la compra y el movimiento financiero correspondiente. El registro conserva un snapshot de la operación para que cambios futuros del catálogo no alteren el historial.

## 4. Reserva de stock

`inventory_reservations` permite reservar ingredientes para un trabajo de servicio o pedido antes de iniciar la preparación.

El stock disponible se calcula como:

`cantidad existente - reservas activas`

Si no alcanza, la tarea no debe consumir stock ni completar la preparación. El sistema puede dejarla en cola o marcarla como no disponible según la regla comprobada de esa versión.

## 5. Consumo de recetas

- `recipe_consumption_runs`: una ejecución de preparación ligada a receta, pedido y/o trabajo de servicio.
- `recipe_consumption_lines`: detalle por ingrediente, cantidad requerida, reservada y consumida.

Las cantidades se obtienen de `recipe_ingredients` para la versión activa de la receta. No se duplican en código ni se inventan valores. Los requisitos de aprendizaje y de mejora no se deben confundir con el consumo por preparación.

El consumo y el movimiento de inventario deben registrarse en una misma transacción. Si una preparación se cancela, se liberan únicamente las reservas que todavía no fueron consumidas.

## 6. Inventario de muebles y objetos

El saldo de `inventory_items` se coordina con `placed_items`:
- colocar: descontar una unidad del inventario y crear la colocación;
- guardar o retirar: registrar el evento correspondiente y devolver el objeto al inventario si la mecánica de esa versión lo permite.

La transición debe ser atómica y tener clave de idempotencia. No se presupone que todos los objetos puedan guardarse o venderse.

## 7. Auditoría y conciliación

`inventory_reconciliation_events` compara saldo esperado con saldo observado. Las diferencias se resuelven con movimientos correctivos, nunca editando o borrando movimientos históricos.

Las tablas `inventory_movement_ingredient_refs` y `inventory_movement_item_refs` agregan referencias tipadas para validar el identificador polimórfico de `inventory_movements`.

## 8. Integridad y pruebas requeridas

1. Compra de ingredientes: débito, adquisición, saldo y movimiento consistentes.
2. Recompensa o regalo: ingreso de stock sin duplicación.
3. Reserva concurrente: dos trabajos no pueden reservar más stock del disponible.
4. Preparación: consumo exacto según la receta y versión activas.
5. Cancelación: liberación de reservas sin reponer consumos reales.
6. Reintentos: no duplicar adquisiciones, movimientos ni consumos.
7. Colocar/guardar objetos: inventario y colocaciones coherentes.
8. Capacidad: aplicar límites solo con perfil histórico confirmado.
9. Conciliación: corregir diferencias con nuevos movimientos.
10. Referencia tipada: cada movimiento debe apuntar a un ingrediente o a un objeto, nunca ambos.

## 9. Límites históricos

Pendiente de verificar por versión:
- límites reales de almacenamiento;
- si los ingredientes se compraban, recibían o reponían mediante mecanismos distintos;
- reglas de reposición y disponibilidad;
- cantidades consumidas por preparación y diferencias entre versiones;
- si existían reservas visibles o solo control interno del servidor;
- reglas de guardar, vender, regalar o retirar objetos;
- tratamiento de stock al cerrar una sesión o abandonar el juego.

## 10. Archivos

- SQL: `database/schema/phase-2-inventory-procurement-consumption.sql`
- Documento: `docs/architecture/phase-2-inventory-procurement-consumption.md`

**Pendiente:** integrar con el esquema completo, implementar las transacciones y restricciones cruzadas, y ejecutar pruebas en PostgreSQL. Este bloque no cierra la etapa 2.
