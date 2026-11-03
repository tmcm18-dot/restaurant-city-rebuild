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

## Criterios para cerrar Etapa 4

- [ ] Núcleo de dominio completo y con reglas explícitas.
- [ ] Catálogo y perfiles de simulación versionados, trazados a evidencia o marcados provisionales.
- [ ] Persistencia PostgreSQL transaccional, durable y recuperable.
- [ ] API autenticada y autorizada con idempotencia y auditoría.
- [ ] Cliente isométrico con colocación, selección y animación.
- [ ] Actores con rutas, tareas y estados integrados al ciclo.
- [ ] Vertical slice completo desde la apertura hasta el cierre y recuperación.
- [ ] CI verde y pruebas de integración/concurrencia/recuperación.
- [ ] Informe de cierre que distinga funcionalidad implementada de sistemas pendientes.

## Lo que todavía no existe

La primera entrega no es aún un juego completo ni una réplica visual. No contiene persistencia de runtime, backend HTTP, autenticación, cliente gráfico, pathfinding, IA de empleados/clientes, progresión, vecinos, regalos, eventos activos ni sincronización multiusuario. Se incorporarán por bloques y se cerrarán solo después de probarlos.

## Evidencia histórica

La documentación disponible acredita ActionScript 3 y Away3D en una build temprana 0.9.143a y arquitectura Java/Jetty/HAProxy/MySQL en el contexto general de Playfish. No se fuerza esa tecnología en el remake. Phaser/PixiJS se elegirán mediante prototipo de rendimiento y legibilidad, no por una suposición sobre el motor original.
