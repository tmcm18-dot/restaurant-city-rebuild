# Restaurant City Rebuild

Proyecto de investigación, preservación documental y reconstrucción técnica de **Restaurant City** (Playfish, 2009–2012).

## Objetivo

Reunir evidencia histórica y técnica, catalogar versiones, mecánicas, recetas, objetos y recursos conocidos, y diseñar una reconstrucción independiente y documentada.

## Estado inicial

- Repositorio de investigación inicializado.
- La información se clasifica por fuente, versión y nivel de verificación.
- No se incluyen archivos originales del juego ni recursos de terceros sin autorización.
- Los datos incompletos o inferidos se marcan explícitamente; no se presentan como recuperados.

## Estructura

- `docs/research/`: cronología, fuentes y estado de recuperación.
- `docs/architecture/`: arquitectura original y propuesta de reconstrucción.
- `docs/mechanics/`: mecánicas del juego.
- `database/`: esquema y datos estructurados.
- `research/`: documentación organizada por año.
- `reconstruction/`: futura implementación independiente.

## Tecnologías candidatas

TypeScript, React, Phaser/PixiJS (a evaluar), Node.js y PostgreSQL. La selección del motor gráfico queda pendiente de un prototipo comparativo.

## Uso responsable

Este repositorio prioriza documentación, metadatos, análisis y código original. Antes de distribuir assets, código decompilado o archivos extraídos del juego, se debe verificar su titularidad y contar con los permisos correspondientes.

## Calidad de la investigación

Cada dato debe registrar su fuente, versión aplicable, fecha de consulta y estado: confirmado, corroborado, provisional o pendiente.
## Estado de etapas

- **Etapa 1 — recopilación de recetas:** cerrada documentalmente con reservas de cobertura histórica.
- **Etapa 2 — arquitectura y modelo de datos:** completada y cerrada el 2026-11-03; 36 archivos SQL aplicados y validados en PostgreSQL 16.15. Ver [informe de cierre](docs/research/phase-2-closeout-2026-11-03.md) y [ejecución de PostgreSQL](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41640405528).
- **Etapa 3 — importación y normalización histórica:** completada el 2026-11-03 en el alcance de ingestión, trazabilidad, staging y primera promoción canónica. Se procesaron 29 CSV/1.658 filas, se registraron 1.658 evidencias y se promovieron 77 recetas, 61 ingredientes y 222 relaciones. Ver [inventario](docs/research/phase-3-source-inventory-2026-11-03.md), [mapa de correspondencias](docs/research/phase-3-field-mapping-2026-11-03.md), [cierre](docs/research/phase-3-closeout-2026-11-03.md) y [validación PostgreSQL](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41661585525). La ejecución usa una base temporal de CI; no representa una instalación persistente.
- **Alcance del remake:** las etapas de investigación/importación están cerradas; la implementación funcional continúa por incrementos, separada de la evidencia histórica.

- **Etapa 4 — reconstrucción funcional independiente:** completada el 2026-11-03 en alcance MVP/primer vertical slice. Incluye núcleo de dominio, API PostgreSQL persistente, comandos idempotentes, eventos, prototipo isométrico local y ciclo de visita completo. Ver [cierre](docs/research/phase-4-closeout-2026-11-03.md), [plan y alcance](docs/architecture/phase-4-reconstruction-plan.md), [CI del núcleo](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41691798791) y [CI API/PostgreSQL](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41691798802). No equivale al juego completo: seguridad de producción, IA avanzada, renderer final, sistemas sociales y catálogo histórico operativo quedan para la Etapa 5.
- **Etapa 5 — expansión de sistemas y fidelidad histórica:** iniciada el 2026-11-03. Plan y criterios en [plan de Etapa 5](docs/architecture/phase-5-expansion-plan.md). Incrementos 5.2-A a 5.2-E verificados: navegación de clientes, asignación de mesas, navegación de empleados y despacho multiagente de tareas por rol/prioridad. El último CI registró 33 pruebas aprobadas. Ver [cierres 5.2-A](docs/research/phase-5-block-5.2A-closeout-2026-11-03.md), [5.2-B](docs/research/phase-5-block-5.2B-closeout-2026-11-03.md), [5.2-C](docs/research/phase-5-block-5.2C-closeout-2026-11-03.md), [5.2-D](docs/research/phase-5-block-5.2D-closeout-2026-11-03.md), [5.2-E](docs/research/phase-5-block-5.2E-closeout-2026-11-03.md) y [workflow](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41706963312). El bloque 5.2 quedó cerrado en alcance MVP: ciclo de visita con entrada, asignación de mesa, servicio, pago, salida y coordinación de empleados; validación API/PostgreSQL y recuperación tras reinicio. Ver [cierre 5.2-F](docs/research/phase-5-block-5.2F-closeout-2026-11-03.md) y [workflow API](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41708213066). El bloque 5.3 comenzó con estaciones de cocina de capacidad limitada. La Etapa 5 sigue abierta. El bloque 5.3 también quedó cerrado en alcance MVP: estaciones tipadas, capacidad, colas FIFO, reserva de ingredientes y despacho por ticks, con 38 pruebas de core y validación API/PostgreSQL. Ver [cierre 5.3](docs/research/phase-5-block-5.3-closeout-2026-11-03.md), [workflow core](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41708923423) y [workflow API](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41708870405). El bloque 5.4 también quedó cerrado en alcance MVP: capacidad y paciencia de cola, grupos con asignación conjunta de asientos y evaluación de preferencias, con 44 pruebas de core y validación API/PostgreSQL. Ver [cierre 5.4](docs/research/phase-5-block-5.4-closeout-2026-11-03.md), [workflow core](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41709851568) y [workflow API](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41709851276). El bloque 5.1 también quedó cerrado en alcance de cliente remoto mínimo: login, cookie HttpOnly, CSRF, sesión PostgreSQL y comandos idempotentes; core 46 pruebas y API/PostgreSQL success. Ver [cierre 5.1](docs/research/phase-5-block-5.1-closeout-2026-11-03.md), [workflow core](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41724790290) y [workflow API](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41724790367). Cliente remoto en `reconstruction/client/remote.html`; la escena isométrica principal continúa local. El hito de staging 5.5 quedó validado: 29 CSV, 1.658 filas y evidencias, promoción canónica de 77 recetas, 61 ingredientes, 222 relaciones y 219 objetos con 219 versiones y vínculos de evidencia reconciliados. Workflow [41727510306](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727510306). Los catálogos restantes siguen pendientes de promoción/reconciliación canónica; ver [hito 5.5](docs/research/phase-5-block-5.5-staging-milestone-2026-11-03.md) y [workflow](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41725867184). Para 5.6 se crearon prototipos PixiJS 8 y Canvas 2D con la misma escena y cargas de 500/1.000/2.000 placeholders; build multipágina y 46 pruebas pasaron en [workflow 41726641132](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41726641132). Ver [ADR](docs/architecture/phase-5-renderer-decision.md). Faltan benchmarks reales en hardware común, atlas/animación/input y pruebas de contexto antes de decidir renderer final. Ver [decisión](docs/architecture/phase-5-renderer-decision.md). En 5.7 ya se validaron rate limiting persistente de login y backup/restore PostgreSQL; ver [hitos de seguridad/resiliencia](docs/research/phase-5-block-5.7-auth-hardening-milestone-2026-11-03.md), [workflow auth](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41726317714) y [workflow backup/restore](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41726428468). 5.7 sigue abierto por TLS/despliegue, gestión de cuentas, backup remoto/PITR, RPO/RTO, HA, carga y observabilidad. La integración automática de cocineros con estaciones (5.3-C) quedó validada: 49 pruebas core y API/PostgreSQL con recuperación tras reinicio; ver [cierre 5.3-C](docs/research/phase-5-block-5.3C-closeout-2026-11-03.md). Siguen pendientes la promoción canónica de catálogos restantes, benchmarks de renderer y afinidades sociales históricas.

- **Etapa 6 — Beta 0 jugable:** iniciada el 2026-11-03. Se añadió una página PixiJS conectada al cliente autenticado same-origin, con creación/recuperación de sesión, escena isométrica y controles para colocar mesa/cocina, abrir, recibir/asignar clientes, crear/preparar/servir pedidos y cobrar. El plan y los criterios de salida están en [Etapa 6 — Beta 0](docs/research/phase-6-beta-0-plan-2026-11-03.md). La beta sigue **EN CONSTRUCCIÓN**: el build automatizado y las pruebas del core pasan en [workflow 41727141011](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727141011); la prueba real de navegador, el ciclo completo y la recuperación tras recarga aún deben verificarse; no se declara una beta utilizable ni se habilita acceso público.
