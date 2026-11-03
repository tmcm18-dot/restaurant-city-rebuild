# Bloque 27 — Analítica económica y equilibrio del juego

**Estado:** documentado en GitHub; SQL pendiente de ejecución y validación integral en PostgreSQL.  
**Objetivo:** analizar la economía interna y evaluar cambios de balance sin modificar los saldos ni duplicar los registros contables existentes.

## 1. Separación de responsabilidades

El modelo económico transaccional ya existe en bloques anteriores:

- `wallets` y `wallet_transactions`: saldo y libro de movimientos monetarios.
- `restaurant_financial_events`: ingresos y gastos del restaurante.
- `shop_offers` y `shop_purchases`: precios publicados y compras realizadas.
- `reward_definitions` y `reward_grants`: recompensas otorgadas.
- `economy_parameters`, `level_requirements` y `progression_events`: parámetros y progresión.
- `ingredient_acquisitions`, `inventory_movements` y `recipe_consumption_runs`: adquisición y consumo de inventario.

El bloque 27 agrega una capa de análisis. No crea otro wallet, no reemplaza el ledger y no ejecuta ajustes económicos.

## 2. Tablas nuevas

| Tabla | Función |
|---|---|
| `economy_metric_definitions` | Catálogo versionado de métricas y métodos de cálculo. |
| `economy_analysis_runs` | Ejecuciones reproducibles sobre un período, build y snapshot de fuentes. |
| `economy_metric_observations` | Valores observados o estimados con muestra, denominador e intervalos opcionales. |
| `economy_flow_summaries` | Agregados de fuentes, sinks, transferencias, reversos y movimientos sin clasificar. |
| `economy_price_observations` | Observaciones históricas de precios normalizados por cantidad y moneda. |
| `economy_balance_scenarios` | Escenarios hipotéticos de cambios económicos. |
| `economy_scenario_parameters` | Diferencias entre parámetros base y parámetros propuestos. |
| `economy_scenario_results` | Resultados medidos, estimados o proyectados de escenarios. |
| `economy_balance_alerts` | Señales de desequilibrio para revisión humana. |
| `economy_balance_reviews` | Decisiones y aprobaciones de revisión de balance. |

## 3. Áreas de análisis

### Fuentes y sinks de moneda
Medir emisión de moneda por recompensas, ingresos y otras fuentes; y consumo por compras, mejoras, salarios u otros gastos respaldados por registros. Distinguir flujos brutos, netos, transferencias, reembolsos y reversos.

### Precios y poder adquisitivo
Comparar precios normalizados por unidad, moneda, cantidad, versión del juego y requisitos de nivel. No comparar monedas diferentes sin un modelo explícito de conversión.

### Rentabilidad del restaurante
Cruzar ingresos por ventas y propinas con costos de ingredientes, salarios y gastos registrados. La valoración de ingredientes debe declarar si usa costo realmente pagado, precio configurado o estimación.

### Progresión y recompensas
Analizar relación entre experiencia, niveles, desbloqueos, recompensas y costos. No inferir velocidad histórica de progresión sin datos observados por build.

### Equilibrio y escenarios
Simular variaciones de precios, recompensas, costos o requisitos de progresión. Los escenarios permanecen hipotéticos hasta revisión y aprobación. No actualizan automáticamente `economy_parameters`.

## 4. Métricas posibles

- Emisión, gasto y variación neta por moneda.
- Distribución de fuentes y sinks.
- Gasto por categoría y período.
- Precio unitario y evolución por versión.
- Costo de ingredientes por preparación.
- Margen estimado por producto o sesión, cuando existan datos suficientes.
- Relación entre recompensas, experiencia y costos de progresión.
- Tiempo o volumen de actividad requerido para alcanzar un hito, si los datos permiten calcularlo.
- Alertas por cambios abruptos o desvíos frente a bandas de referencia.

Cada métrica debe definir unidad, período, versión, población, fuente, método y calidad de evidencia. Los resultados deben distinguirse entre observados, estimados y proyectados.

## 5. Reglas para evitar errores

1. No sumar monedas distintas.
2. No contar dos veces una transacción porque aparezca tanto en el ledger como en una tabla vinculada.
3. Tratar reembolsos y reversos de forma explícita.
4. No confundir adquisición de ingredientes con gasto monetario: una recompensa puede aportar inventario sin compra.
5. No inferir inflación, riqueza de jugadores o rentabilidad histórica sin series reales.
6. No convertir un escenario simulado en un parámetro activo sin revisión y publicación controlada.
7. Los procesos analíticos nunca modifican wallets ni `wallet_transactions`.

## 6. Límites de evidencia

El esquema es una propuesta de arquitectura para la reconstrucción, no una descripción comprobada de las herramientas internas de Playfish. No se han cargado históricos completos de transacciones, distribuciones de saldo, precios por build ni telemetría económica real. Por eso no se publican conclusiones cuantitativas sobre inflación, rentabilidad o equilibrio histórico.

El SQL depende de las tablas económicas, de inventario y de evidencia creadas en bloques anteriores. Está documentado en GitHub, pero **no se declara ejecutado ni validado en PostgreSQL**. Tampoco hay todavía motor de simulación económica, dashboards ni alertas operativas implementadas.
