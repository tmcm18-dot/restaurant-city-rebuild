# Phase 2 / Block 35 — Liquidación de cuentas NPC y conciliación de ingresos

## Estado
Diseño documental guardado. DDL no ejecutado en PostgreSQL; no existe runtime de cobro ni conciliación implementado.

## Dependencias recuperadas y revisadas
- `database/schema/phase-2-economy-progression.sql` — SHA `26e6bdd63d626a42d3be12ea63731d98412a151d`.
- `database/schema/phase-2-employees-customers-ai.sql` — SHA `10c43ce4d354f1b9c4b9ef67d1e618c612494217`.
- `database/schema/phase-2-player-restaurant-state.sql` — SHA `fb27dbe751d1167a89a756f2a470f97d3e4a7f0d`.
- `database/schema/phase-2-customer-lifecycle-service-popularity.sql` — SHA `8d1eed08dad2ace4ee0b072b3e7c3e930750f31c`.

## Estructuras existentes reutilizadas
- `customer_visits` y `customer_orders`: visita y pedidos NPC canónicos.
- `restaurant_financial_events`: registro financiero existente para ventas, propinas, devoluciones y ajustes.
- `customer_tips`: propinas existentes, separadas de la cuenta.
- `wallet_transactions`: ledger de billeteras de jugadores; no se presupone que un NPC pague a través de una billetera de jugador.
- `currency_definitions`: monedas versionadas.

## Estructuras añadidas
| Tabla | Función |
|---|---|
| `customer_bill_settlements` | Estado y totales de liquidación por visita. |
| `customer_bill_settlement_lines` | Snapshot de los pedidos incluidos en la cuenta. |

## Decisiones
1. Una cuenta canónica por visita puede agrupar varios pedidos.
2. Las líneas guardan snapshots de cantidad e importe; no recalculan precios históricos ante cambios de catálogo.
3. Se mantiene separación entre cuenta, propinas y billeteras del jugador.
4. La venta/liquidación debe conciliarse con `restaurant_financial_events` dentro de una transacción.
5. Devoluciones y reversos se registran como nuevos eventos; no se reescribe el historial.
6. No se presume método de pago, interfaz de checkout, tarjeta, efectivo ni un flujo de caja específico del juego original.

## Riesgos que requieren validación
- La columna `customer_orders.price` no define por sí sola si el precio es unitario o total de línea. El cálculo debe quedar definido antes de generar importes.
- Deben validarse la consistencia visita/sesión/restaurante, la elegibilidad de pedidos servidos, moneda, idempotencia y estados.
- La relación con el evento financiero requiere una regla única para evitar doble contabilización.
- Las propinas ya están modeladas en `customer_tips`; no crear un segundo ledger.

## Evidencia histórica
El esquema es una propuesta de reconstrucción moderna para trazabilidad y conciliación. No demuestra que la versión original mostrara una cuenta, un método de pago elegible o una pantalla de cobro equivalente. No se cargan precios ni reglas inventadas.

## Validación pendiente
- Ejecutar DDL en PostgreSQL en orden de dependencias.
- Probar liquidación repetida, fallos, devoluciones parciales/totales y conciliación financiera.
- Confirmar la semántica histórica de `customer_orders.price` antes de poblar datos.
- Verificar que cada asiento financiero se contabilice una sola vez.
