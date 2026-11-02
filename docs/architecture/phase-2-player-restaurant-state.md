# Etapa 2 — estado del jugador, restaurante y simulación

**Estado:** segundo bloque de diseño documentado.  
**Fecha:** 2026-11-02.  
**Dependencia:** `database/schema/phase-2-content-model-v2.sql`, esquema PostgreSQL `rc2`.

## Objetivo

Definir cómo persistir el estado mutable de una partida: cuentas, restaurantes, cuadrícula, objetos colocados, empleados, inventarios, monedas, progresión y sesiones de servicio. Es un modelo nuevo para la reconstrucción; no es una recuperación del esquema privado de Playfish.

## 1. Jugador y cuenta

- `players`: identidad interna y perfil público básico.
- `player_auth_identities`: identidad externa desacoplada del jugador. Permite cambiar el proveedor de autenticación sin cambiar la clave interna.
- `player_relationships`: relaciones sociales tipadas y con estado.
- `player_progress`: nivel y puntos de progresión.

La autenticación no debe depender de Facebook. El adaptador social puede añadirse o sustituirse según las condiciones actuales de plataforma y privacidad.

## 2. Restaurante y terreno

- `restaurants`: dueño, nombre, nivel, dimensiones del terreno, cantidad de pisos y estado abierto/cerrado.
- `restaurant_floors`: pisos y dimensiones independientes.
- `restaurant_tiles`: celdas de la cuadrícula, terreno y transitabilidad.

La geometría del terreno se guarda en coordenadas lógicas (X/Y). La proyección isométrica a píxeles se calcula en el cliente y no se usa como clave de persistencia.

## 3. Objetos colocados

- `placed_items`: instancia de un objeto, su versión de catálogo, piso, coordenada ancla, rotación y estado.
- `placed_item_cells`: celdas ocupadas por el objeto después de aplicar su huella y rotación.

La tabla de celdas ocupadas permite detectar colisiones entre muebles de una o varias celdas. La huella y las reglas de rotación provienen de `item_versions`. Un servicio transaccional debe validar límites del piso, ocupación y compatibilidad antes de confirmar el movimiento.

## 4. Empleados

- `employee_roles_v2`: roles y responsabilidades configurables.
- `employees`: instancias contratadas, nivel, estado, ubicación y asignación.

Los estados de comportamiento se guardan como claves de estado, no como texto libre en la lógica. La máquina de estados y las transiciones se definirán en el siguiente bloque de mecánicas.

## 5. Inventarios

Se separan:
- `inventory_items`: muebles/objetos no colocados.
- `inventory_ingredients`: existencias de ingredientes.
- `inventory_movements`: auditoría de entradas, consumos, compras, premios, colocaciones y ajustes.

Las cantidades actuales son una proyección del historial de movimientos. Las escrituras de stock deben ser atómicas, con claves de idempotencia para evitar duplicados al reintentar una petición.

## 6. Economía

- `wallets`: saldo por moneda y jugador.
- `wallet_transactions`: libro de movimientos con saldo posterior, referencia y clave de idempotencia.

El servidor calcula y valida toda variación de saldo. Nunca se acepta del cliente un saldo final ni una recompensa sin verificar. Los movimientos y la actualización del saldo deben confirmarse en una misma transacción de base de datos.

Las monedas se identifican por código, no por columnas fijas; así se pueden representar monedas blandas y premium sin afirmar anticipadamente los nombres o reglas exactos de todas las versiones.

## 7. Desbloqueos y progreso de recetas

- `player_unlocks`: desbloqueos por tipo y clave de destino.
- `restaurant_recipe_progress`: nivel actual de cada receta para cada restaurante y contador de servicios.

Se evita guardar el nivel de una receta como atributo global del jugador: el progreso se asocia al restaurante, salvo que una fuente específica de una versión demuestre otra regla.

## 8. Simulación de servicio

- `restaurant_sessions`: aperturas y cierres del restaurante.
- `customer_visits`: visitas individuales, satisfacción y gasto.
- `customer_orders`: pedido y estado de preparación/entrega.
- `simulation_tasks`: tareas programadas de clientes, empleados y sistema.

El servidor debe resolver tiempos, consumo, pagos, propinas/recompensas y estados finales. El cliente puede interpolar movimiento y reproducir animaciones, pero no decide el resultado económico.

## 9. Decisiones de integridad y puntos por validar

1. Las celdas ocupadas por un mueble deben generarse y validarse dentro de una transacción.
2. Debe verificarse que el piso referenciado pertenezca al mismo restaurante.
3. Las referencias polimórficas de movimientos de inventario necesitan validación en servicio o separación en tablas tipadas.
4. Los movimientos de wallet y stock requieren atomicidad e idempotencia.
5. No se deben aceptar tareas de simulación duplicadas tras reintentos.
6. El esquema actual no modela todavía el algoritmo de pathfinding, la máquina de estados de empleados ni el motor de clientes; esos pertenecen al siguiente bloque de mecánicas.
7. Las reglas históricas exactas de economía y tiempos se cargarán solo con evidencia por versión.

## 10. Criterio de aceptación del bloque

- Modelo lógico de estado mutable documentado.
- SQL del segundo bloque guardado en GitHub.
- Relaciones con el modelo de contenido existente identificadas.
- Riesgos de integridad y validaciones que deben ejecutarse enumerados.

Este bloque queda documentado, pero no está validado en PostgreSQL: todavía falta ejecutar migraciones, pruebas de restricciones, colisiones de muebles, saldos e idempotencia.

## Archivos

- SQL: `database/schema/phase-2-player-restaurant-state.sql`
- Documento: `docs/architecture/phase-2-player-restaurant-state.md`
