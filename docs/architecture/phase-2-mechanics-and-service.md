# Etapa 2 — tercer bloque: mecánicas y flujo de servicio

**Estado:** diseño documentado; pendiente de validación ejecutable.  
**Fecha:** 2026-11-02.  
**Dependencias:** modelo de contenido v2 y modelo de estado del jugador/restaurante.

## Objetivo

Definir cómo se comportan los actores y los sistemas durante una sesión: navegación, reservas de espacios, colocación, empleados, pedidos y servicio. El diseño distingue los comportamientos observados en el cliente de referencia de las decisiones que todavía son propuestas para la reconstrucción.

## 1. Navegación y movimiento

### Evidencia del cliente 0.9.143a

La inspección previa del código ActionScript decompilado identificó en `PathFinder.as`:
- búsqueda A*;
- ocho vecinos;
- coste 10 para movimiento recto y 14 para diagonal;
- heurística Manhattan;
- validación de movimiento y de cortes diagonales.

También se identificó movimiento interpolado en `RestaurantActor.as`, asociado a velocidad y tiempo.

Estos datos corresponden a la build examinada. No deben copiarse automáticamente a todas las versiones 2009–2012 sin contraste.

### Modelo propuesto

- `navigation_profiles`: algoritmo y parámetros por versión.
- `navigation_nodes` y `navigation_edges`: grafo transitable derivado del terreno, obstáculos y estaciones.
- El camino se calcula sobre coordenadas lógicas; la proyección isométrica solo determina la representación visual.
- El movimiento visual interpola entre nodos, pero la autoridad de posición y colisión permanece en la simulación.

## 2. Colocación de objetos

El modelo anterior guarda el ancla y la rotación en `placed_items`, y las celdas ocupadas en `placed_item_cells`.

Este bloque agrega `placement_checks` para registrar validaciones:
- el objeto y su versión existen;
- el piso pertenece al restaurante;
- la huella transformada por rotación cabe dentro del terreno;
- ninguna celda ocupada colisiona con otro objeto;
- se cumplen restricciones de terreno, pared, estación o adyacencia cuando existan en el catálogo.

La comprobación y la escritura final deben ejecutarse en una única transacción. La tabla registra el resultado, pero no reemplaza al validador de servidor.

## 3. Estados de clientes y empleados

- `actor_state_definitions`: catálogo de estados por versión y tipo de actor.
- `actor_state_transitions`: transiciones permitidas, disparadores y condiciones.
- `actor_state_history`: historial de cambios durante una sesión.

La inspección del código identificó comportamientos de camareros relacionados con buscar pedidos, servir, volver, recoger platos y bebidas. Para cocineros se identificó vinculación con la cocina y orientación. Los nombres exactos y todas las transiciones deben cotejarse con los archivos de la build antes de congelar una máquina de estados histórica.

La implementación moderna debe usar claves de estado estables y transiciones explícitas, no condicionales dispersos por la interfaz.

## 4. Reservas de espacios

`actor_reservations` impide que dos actores ocupen simultáneamente el mismo recurso reservado, como asiento, estación o celda. Las reservas tienen vencimiento y estado para evitar bloqueos permanentes cuando un actor abandona una tarea.

La restricción única parcial evita reservas activas duplicadas sobre el mismo recurso. El servicio debe liberar reservas al completar, cancelar o interrumpir una tarea.

## 5. Estaciones y preparación de pedidos

- `service_stations`: cocina, mostrador, mesas, caja y entrada como recursos operativos asociados al restaurante.
- `service_jobs`: trabajo asociado a un pedido, receta, empleado y estación.
- `service_job_events`: auditoría de eventos del trabajo.

Flujo lógico propuesto:

1. Un cliente entra y se registra su visita.
2. Se asigna/reserva un asiento o recurso disponible.
3. Se registra el pedido y se crea un trabajo de servicio.
4. El sistema valida que la receta esté desbloqueada y que existan ingredientes suficientes.
5. Se asigna el trabajo a una estación y a un empleado disponible.
6. El trabajo pasa por preparación, listo y entrega.
7. Al servir, se registran consumo de ingredientes, cobro, satisfacción y progreso de receta en una transacción coherente.
8. Se liberan las reservas y se actualizan estados.

Este es un flujo de reconstrucción. Los detalles exactos de asignación y orden de tareas deben contrastarse con el código y las capturas históricas.

## 6. Autoridad del servidor y consistencia

- El cliente solicita acciones; el servidor valida colocación, caminos, stock, pedidos, cobros y recompensas.
- Las operaciones que pueden reintentarse llevan claves de idempotencia.
- Los cambios de pedido, inventario y economía deben ser atómicos o coordinados mediante eventos/outbox.
- Los actores no pueden reservar recursos ya ocupados.
- Una tarea interrumpida debe poder reanudarse o cerrarse sin duplicar pagos ni consumos.
- El cliente recibe estados y eventos confirmados; las animaciones no crean progreso económico.

## 7. Lo que aún no debe fijarse como hecho histórico

- Todos los estados internos de clientes, camareros y cocineros.
- Duraciones exactas de cocinar, servir, caminar y esperar.
- Fórmulas exactas de satisfacción, propinas y recompensas.
- Reglas completas de asiento, prioridad y selección de destino.
- Reglas de colocación para cada clase de mueble.
- Si cada versión conservó el mismo algoritmo y parámetros de navegación.

Los parámetros deben vivir en perfiles versionados y estar acompañados por evidencia, no quedar hardcodeados como constantes globales.

## 8. Archivos y aceptación

- SQL: `database/schema/phase-2-mechanics-and-service.sql`
- Documento: `docs/architecture/phase-2-mechanics-and-service.md`

Criterios de aceptación del bloque:
- navegación y parámetros versionados definidos;
- estados y transiciones de actores modelados;
- reservas de recursos definidas;
- estaciones y flujo de pedidos modelados;
- límites entre evidencia histórica y diseño propuesto documentados.

**Pendiente:** ejecutar SQL sobre PostgreSQL junto con los bloques anteriores, agregar pruebas de restricciones/colisiones/transiciones/idempotencia y completar una matriz de estados usando inspección directa de las clases ActionScript.

## Referencia técnica primaria disponible para la build inspeccionada

- Código decompilado comunitario: https://github.com/Dippys/Restaurant-City-client
- Revisión analizada: `598313ba6d09173aebec7b26d61557f83f1ee789`
- Documento interno del proyecto: `docs/architecture/graphics-and-isometric-rendering.md`

La referencia de código es específica de 0.9.143a y contiene parches comunitarios acotados según el repositorio. Cada atribución histórica debe conservar esa reserva.


## 9. Estaciones especiales y progresión

Ver [`phase-2-special-stations-progression.md`](phase-2-special-stations-progression.md) para el modelo separado de estaciones, reglas de unlock, recetas asociadas, recompensas de dominio, staffing, capacidad, ventanas de disponibilidad y evidencia. La evidencia histórica se indexa en `database/stations/special_stations_unlocks_historical.csv`; las cadenas detalladas de Smoothie Station permanecen en `database/recipes/smoothie_station.csv`.
