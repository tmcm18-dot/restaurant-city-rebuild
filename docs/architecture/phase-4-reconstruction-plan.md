# Etapa 4 — reconstrucción funcional independiente

**Estado:** en desarrollo; primer núcleo de dominio implementado.  
**Fecha de inicio:** 2026-11-03.  
**Dependencias:** cierre de Etapas 1–3 y modelo PostgreSQL rc2.

## Objetivo

Construir una versión nueva y ejecutable que reproduzca comportamientos observables de Restaurant City sin reutilizar código ni recursos protegidos. La implementación se separa del cliente Flash histórico y de la arquitectura privada de Playfish.

La Etapa 4 no se considera completa por tener solamente un esquema SQL o una escena visual. Requiere un vertical slice jugable, persistencia, API, cliente visual, contenido versionado, pruebas y documentación de las limitaciones históricas.

## Decisiones técnicas

- Dominio/simulación: JavaScript ESM inicialmente, sin dependencias en el núcleo.
- Runtime de servidor: Node.js, con autoridad sobre economía, inventario, tiempos y recompensas.
- Persistencia: PostgreSQL 16 y esquema rc2.
- Cliente gráfico: Phaser y PixiJS quedan sujetos a prototipo comparativo; no se declara elegido todavía.
- Comunicación: comandos validados por servidor; transporte HTTP inicial y tiempo real opcional.
- Contenido: catálogo versionado. Precios, tiempos, probabilidades y tasas no respaldados se guardan como configuración provisional.
- Assets: solo arte original o recursos con permiso de uso.

## Bloques de trabajo

1. **Núcleo de dominio:** estado de restaurante, comandos idempotentes, grilla, mobiliario, inventario, clientes, pedidos, preparación, servicio y liquidación.
2. **Reglas y contenido:** contratos versionados para recetas, objetos, empleados, clientes, economía, progresión y eventos; separar evidencia de parámetros de desarrollo.
3. **Persistencia PostgreSQL:** repositorios/transacciones, migraciones de runtime, snapshots y recuperación; pruebas de concurrencia e idempotencia.
4. **API y seguridad:** identidad de reconstrucción, autorización por propietario, validación de comandos, límites y auditoría.
5. **Cliente isométrico:** escena, cámara, selección, colocación/rotación, profundidad, sprites y navegación.
6. **Simulación de actores:** pathfinding, estados de empleados/clientes, colas, estaciones y tareas.
7. **Integración vertical:** crear restaurante, preparar contenido, abrir, recibir clientes, atender pedidos, liquidar, cerrar, guardar y reanudar.
8. **QA y cierre:** pruebas de dominio, integración, concurrencia, recuperación, seguridad, rendimiento y checklist de alcance.

## Bloque 1 — núcleo de dominio implementado

Ubicación: reconstruction/core/

Incluye:
- ciclo abierto/cerrado del restaurante;
- colocación de mobiliario en grilla con rotación, límites y colisiones;
- ajustes de stock;
- admisión y asiento de clientes con límite de capacidad;
- creación de pedidos a partir de una receta suministrada;
- reserva/consumo de ingredientes al iniciar preparación;
- avance determinista del reloj lógico;
- preparación, servicio y liquidación;
- ledger en memoria;
- deduplicación por command_id.

Los precios, cantidades, ticks de preparación, capacidad y dimensiones son parámetros de configuración/fixtures, no datos históricos afirmados. El núcleo no trae un catálogo económico inventado.

## Avance de implementación (2026-11-03)

### Bloques con entregables implementados

- **Bloque 1 — núcleo de dominio:** implementado en reconstruction/core. Incluye comandos idempotentes, inventario, grilla, clientes, pedidos, preparación, servicio y cobro.
- **Bloque 2 — persistencia y API:** implementadas las tablas reconstruction_sessions, runtime_command_receipts y runtime_domain_events; API Node.js/HTTP con transacciones PostgreSQL, bloqueo de sesión, hash de payload y persistencia de estado/eventos.
- **Bloque 3 — cliente visual inicial:** prototipo Canvas 2D isométrico con selección, colocación, rotación y ciclo de servicio. No es todavía renderer final ni incluye animaciones.
- **Navegación:** A* ortogonal y proyección isométrica implementados como módulos independientes. La navegación todavía no está conectada a la IA de empleados/clientes.

### Validación automatizada disponible

- Workflow Phase 4 reconstruction core: [última ejecución](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41691798791).
- Workflow Phase 4 PostgreSQL runtime validation: [ejecución con API y PostgreSQL](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41691798802).
- La integración cubre apertura, stock, colocación, admisión, asiento, pedido, preparación, reloj, servicio, cobro, cierre, comandos concurrentes, repetición idempotente y lectura del estado tras reiniciar el servidor. La última ejecución de esta ampliación debe terminar en verde antes de declarar esa validación cerrada.

### Límites actuales

- El token de API es compartido y x-player-key es un selector de propietario; no constituyen autenticación de usuario de producción.
- El renderer es Canvas 2D temporal; Phaser/PixiJS no han sido seleccionados.
- Los clientes todavía no caminan ni tienen IA, paciencia, preferencias o popularidad. No hay IA de empleados ni flujo de estaciones conectado al motor.
- El motor y el API usan una receta fixture provisional; el catálogo histórico importado aún no se ha conciliado y cargado como contenido operativo.
- No hay recuperación de snapshot/checkpoint, telemetría operacional, sistema social, eventos, progresión ni despliegue productivo.

## Criterios para cerrar Etapa 4

- [x] Núcleo inicial de dominio con reglas explícitas y pruebas automatizadas.
- [x] Perfil de desarrollo versionado y marcado provisional; catálogo histórico operativo pendiente.
- [x] Persistencia PostgreSQL transaccional y durable probada; recuperación de snapshots/checkpoints pendiente.
- [x] API con token de servicio, ownership selector, idempotencia y auditoría; identidad de producción pendiente.
- [ ] Cliente isométrico con colocación y selección; animación y renderer final pendientes.
- [ ] Pathfinding base implementado; IA de actores e integración de rutas pendientes.
- [ ] Vertical slice completo desde la apertura hasta el cierre y recuperación.
- [ ] CI verde y pruebas de integración/concurrencia/recuperación.
- [ ] Informe de cierre que distinga funcionalidad implementada de sistemas pendientes.

## Lo que todavía no existe

La primera entrega no es aún un juego completo ni una réplica visual. No contiene persistencia de runtime, backend HTTP, autenticación, cliente gráfico, pathfinding, IA de empleados/clientes, progresión, vecinos, regalos, eventos activos ni sincronización multiusuario. Se incorporarán por bloques y se cerrarán solo después de probarlos.

## Evidencia histórica

La documentación disponible acredita ActionScript 3 y Away3D en una build temprana 0.9.143a y arquitectura Java/Jetty/HAProxy/MySQL en el contexto general de Playfish. No se fuerza esa tecnología en el remake. Phaser/PixiJS se elegirán mediante prototipo de rendimiento y legibilidad, no por una suposición sobre el motor original.
