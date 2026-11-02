# Etapa 2 — cuarto bloque: economía y progresión

**Estado:** diseño documentado; pendiente de integración y pruebas en PostgreSQL.  
**Fecha:** 2026-11-02.  
**Dependencias:** modelos de contenido, estado del jugador/restaurante y mecánicas.

## Objetivo

Modelar monedas, precios, compras, ingresos, gastos, experiencia, niveles, desbloqueos, recompensas y mejoras de recetas sin inventar cifras históricas. Todas las reglas variables deben asociarse a una versión del juego y, cuando sea posible, a un registro de evidencia.

## 1. Monedas

`currency_definitions` define las monedas disponibles por versión:
- código estable;
- nombre mostrado;
- clase (moneda blanda, premium, evento, fidelidad u otra);
- si se compra o se obtiene jugando;
- orden visual;
- estado de verificación.

El modelo existente `wallets` mantiene el saldo por jugador y código de moneda. `wallet_transactions` registra cada movimiento. El saldo nunca se actualiza desde el cliente: el servidor valida la operación y registra saldo y movimiento dentro de una transacción.

No se fijan aquí nombres, cantidades ni equivalencias históricas sin evidencia suficiente por build.

## 2. Parámetros económicos

`economy_parameters` almacena reglas variables por versión: recompensas, costes, tiempos o multiplicadores. El valor es JSON para permitir parámetros de distinta naturaleza, pero cada registro debe incluir unidad, vigencia, estado de verificación y evidencia cuando exista.

No se deben mezclar valores de 2009 con los de 2012 ni completar huecos con estimaciones presentadas como datos históricos.

## 3. Experiencia y niveles

- `level_requirements`: experiencia total requerida para cada nivel y pista de progresión.
- `progression_events`: historial de experiencia y puntos ganados/perdidos, con origen e idempotencia.
- `player_progress`: proyección del estado actual del jugador.

Las tablas permiten modelar progresión del jugador, restaurante, empleados y otros tracks. La curva de niveles se carga desde evidencia; no se asume una fórmula lineal o exponencial.

## 4. Desbloqueos

`unlock_rules` describe las condiciones versionadas para desbloquear recetas, objetos, ingredientes, empleados, pisos, funciones o eventos. Las condiciones se guardan como estructura de datos validable y se relacionan con evidencia.

`player_unlocks`, creado en el bloque 2, conserva el resultado aplicado al jugador. La evaluación debe ser determinista, auditable e idempotente.

## 5. Recompensas

- `reward_definitions`: catálogo de recompensas por versión.
- `reward_grants`: concesiones individuales, fuente, cantidad, estado e idempotencia.

Una recompensa de moneda debe generar el movimiento correspondiente en la wallet. Una recompensa de objeto o ingrediente debe generar un movimiento de inventario. El registro de concesión no debe duplicar el efecto al reintentar una solicitud.

## 6. Tienda y compras

- `shop_offers`: artículos, recetas, ingredientes, paquetes y expansiones con precio, moneda, vigencia, nivel requerido y evidencia.
- `shop_purchases`: compra realizada, precio histórico congelado, transacción de wallet y estado.

El precio se copia como snapshot en la compra para que cambios futuros de catálogo no alteren el historial. La compra, el débito y la entrega del producto deben ser atómicos o coordinarse mediante un mecanismo transaccional/outbox.

## 7. Ingresos y gastos del restaurante

`restaurant_financial_events` permite auditar ventas, costes de ingredientes, compras, salarios, premios, propinas, reembolsos y ajustes. Se separa dirección (ingreso/gasto) de tipo de evento.

Este libro permite calcular resultados por sesión, día o período sin inferir ganancias a partir de animaciones o del saldo final. Las reglas exactas de ingresos, propinas, salarios y costes deben ser verificadas por versión.

## 8. Mejoras de recetas

El bloque de contenido ya separa:
- ingredientes necesarios para aprender/preparar;
- requisitos de ingredientes para cada nivel de mejora.

Este bloque agrega:
- `recipe_upgrade_attempts`: intento de pasar de un nivel al siguiente;
- `recipe_upgrade_attempt_costs`: costes requeridos y consumidos por ingrediente.

La mejora debe validar nivel actual, requisitos, inventario y coste; consumir los ingredientes y actualizar `restaurant_recipe_progress` dentro de una transacción. Si falla una condición, no debe descontarse inventario parcialmente.

## 9. Reglas de integridad

1. Validar la moneda contra el catálogo de la versión activa.
2. Actualizar saldo y libro de movimientos en la misma transacción.
3. Aplicar idempotencia en compras, recompensas y progresión.
4. Evaluar niveles y desbloqueos con reglas versionadas.
5. Consumir costes de mejora de receta de forma atómica.
6. Conciliar eventos financieros con las transacciones monetarias correspondientes.
7. No cargar precios, umbrales de experiencia ni cantidades de recompensa sin evidencia.

## 10. Qué queda pendiente

- Completar la matriz histórica de monedas, precios y recompensas por versión.
- Verificar niveles y umbrales de experiencia.
- Contrastar precios de objetos y costes de mejora con fuentes primarias o capturas.
- Definir reglas de propinas, salarios, satisfacción e ingresos.
- Probar transacciones concurrentes, reintentos, reembolsos y doble entrega.
- Ejecutar los cuatro bloques SQL juntos en PostgreSQL y reparar inconsistencias antes de declarar cerrada la etapa 2.

## Archivos

- SQL: `database/schema/phase-2-economy-progression.sql`
- Documento: `docs/architecture/phase-2-economy-progression.md`

**Criterio de aceptación:** modelo versionado para monedas, economía, niveles, desbloqueos, recompensas, compras y mejoras de recetas; con evidencia y límites explícitos. Este criterio documental no sustituye las pruebas de base de datos.
