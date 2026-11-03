# Cierre de Etapa 4 — reconstrucción funcional independiente

**Fecha:** 2026-11-03  
**Estado:** COMPLETADA en alcance MVP / primer vertical slice jugable  
**Rama:** main  
**Repositorio:** tmcm18-dot/restaurant-city-rebuild

## 1. Alcance de cierre

La Etapa 4 queda cerrada como **primer vertical slice funcional**, no como reconstrucción completa ni como paridad total con todas las versiones históricas de Restaurant City.

El slice cubre el ciclo principal de una visita: configurar el restaurante, abrirlo, admitir un cliente, asignarle asiento, registrar un pedido, preparar una receta, avanzar el reloj lógico, servir, cobrar y cerrar. La API persiste el estado y el registro de comandos/eventos en PostgreSQL; el prototipo visual permite experimentar con la grilla y el ciclo de servicio.

Los sistemas avanzados y la fidelidad histórica que exceden este primer ciclo se trasladan a la Etapa 5, con sus límites documentados.

## 2. Componentes implementados

### Núcleo de dominio — reconstruction/core

- Estado de restaurante y ciclo abierto/cerrado.
- Grilla de mobiliario, rotación, límites y colisiones.
- Inventario y consumo de ingredientes.
- Admisión y asiento de clientes, con control de capacidad.
- Pedidos, preparación por ticks, servicio y liquidación.
- Ledger de cobros.
- Idempotencia de comandos.
- Pathfinding A* ortogonal como módulo base.
- Proyección isométrica, conversión de coordenadas y orden de profundidad.

### Persistencia y API — reconstruction/server

- API HTTP Node.js con endpoints de sesión y comandos.
- Estado durable en rc2.reconstruction_sessions.
- Recibos de comandos en rc2.runtime_command_receipts.
- Eventos de dominio en rc2.runtime_domain_events.
- Transacciones PostgreSQL y bloqueo de fila de sesión para serializar comandos concurrentes.
- Hash SHA-256 de tipo y payload para proteger claves de idempotencia.
- Reintentos idénticos devuelven el resultado guardado; reutilizar una clave con payload diferente devuelve HTTP 409.
- Lectura del estado después de reiniciar el proceso API.

**Seguridad:** el token compartido y x-player-key implementan únicamente una barrera de desarrollo y un selector de propietario. No son autenticación de producción y el servidor no debe exponerse públicamente sin identidad real, sesiones firmadas y controles adicionales.

### Cliente visual — reconstruction/client

- Escena isométrica Canvas 2D.
- Selección de celdas, colocación y rotación de mobiliario.
- Controles para stock, apertura, cliente, asiento, pedido, preparación, tiempo, servicio y cobro.
- Perfil de contenido de desarrollo separado en JSON y marcado provisional.

El cliente es un prototipo local que ejecuta el núcleo de dominio en el navegador. No se afirma todavía que esté conectado al API remoto ni que Canvas 2D sea la tecnología final del renderer.

## 3. Contenido y evidencia

Perfil de desarrollo: reconstruction/content/profiles/development-v1.json.

Sus dimensiones, capacidad, stock, precio, cantidad de ingredientes y ticks de preparación son fixtures provisionales para probar el sistema. No deben interpretarse como valores históricos.

El catálogo histórico importado en Etapa 3 todavía necesita conciliación y promoción operativa por dominio antes de utilizarse como contenido definitivo.

## 4. Validación reproducible

### Suite de dominio y módulos gráficos

[GitHub Actions — Phase 4 reconstruction core: SUCCESS](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41691798791)

- 15 pruebas aprobadas.
- 0 fallos.
- Incluye reglas de inventario, capacidad, colocación, idempotencia, ciclo de pedido y cobro, A*, conversión isométrica, profundidad y consistencia del perfil provisional.
- Sintaxis del cliente y del servidor comprobada.

### Integración API + PostgreSQL

[GitHub Actions — Phase 4 PostgreSQL runtime validation: SUCCESS](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41691798802)

- PostgreSQL 16 limpio.
- Esquema de Etapa 2 aplicado.
- Migración de Etapa 4 aplicada.
- Integración API: 1 prueba completa aprobada, 0 fallos.
- 13 comandos aceptados y 13 eventos persistidos en el escenario integrado.
- Dos comandos concurrentes serializados mediante bloqueo de sesión.
- Reintento idéntico idempotente y reutilización de clave con payload distinto rechazada.
- El estado y saldo se recuperaron desde PostgreSQL después de reiniciar el servidor.
- Smoke test adicional de recibos y eventos aprobado.

Las bases de prueba son temporales de CI. La prueba demuestra persistencia durante el reinicio del proceso API dentro de la misma base viva; no certifica alta disponibilidad, backup/restore ni despliegue productivo.

## 5. Criterios de cierre del MVP

- [x] Núcleo determinista con ciclo de visita completo.
- [x] Contenido de desarrollo versionado y marcado provisional.
- [x] Persistencia PostgreSQL durable para sesiones, recibos y eventos.
- [x] API de comandos con idempotencia, ownership check de desarrollo y auditoría.
- [x] Cliente visual isométrico inicial con colocación y controles del ciclo.
- [x] Pruebas de dominio, navegación, geometría isométrica y perfil.
- [x] Prueba API/PostgreSQL de apertura a cierre, concurrencia y reinicio.
- [x] Documentación de seguridad y límites históricos.
- [x] README y documentación de cierre actualizados.

## 6. Fuera de alcance — Etapa 5

No se declara implementado todavía:

1. Autenticación real, autorización de producción, antiabuso y despliegue público.
2. Integración del cliente visual con el API remoto.
3. Renderer final Phaser/PixiJS, animaciones, sprites, profundidad avanzada y assets originales autorizados.
4. Pathfinding integrado a la IA de clientes y empleados; tareas de cocineros, camareros y estaciones.
5. Paciencia, preferencias, popularidad, colas, grupos, mesas y rotación histórica completa.
6. Catálogo histórico completo de objetos, recetas, eventos, progresión y parámetros conciliados.
7. Snapshots/checkpoints, recuperación ante fallos de base, backup/restore y pruebas de carga/concurrencia de producción.
8. Sistemas sociales, vecinos, regalos, misiones, logros, eventos temporales y economía completa.

## Declaración final

**ETAPA 4 — RECONSTRUCCIÓN FUNCIONAL INDEPENDIENTE: COMPLETADA EN ALCANCE MVP / PRIMER VERTICAL SLICE.**

El repositorio contiene un núcleo de dominio ejecutable, una API con persistencia PostgreSQL, un prototipo isométrico local y validaciones automatizadas que prueban el ciclo principal y la durabilidad del estado. Esto constituye la base funcional del remake; no equivale a una reproducción completa de todas las características ni de la presentación histórica del juego.

La Etapa 5 ampliará los sistemas avanzados, integrará cliente y servidor, mejorará la fidelidad visual e histórica y abordará la seguridad y operación de producción.
