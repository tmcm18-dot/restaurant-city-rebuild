# Etapa 5 — Expansión de sistemas y fidelidad histórica

**Inicio:** 2026-11-03  
**Base:** Etapa 4 MVP validada en GitHub Actions.  
**Regla de evidencia:** toda mecánica nueva se clasifica como propuesta de reconstrucción salvo que exista evidencia histórica verificable.

## Objetivo

Convertir el vertical slice local en una simulación ampliable y conectada, aumentar la fidelidad histórica de forma trazable y preparar una arquitectura segura para pruebas multiusuario. Esta etapa no equivale a paridad completa con Restaurant City.

## Bloques y criterios de aceptación

| Bloque | Alcance | Criterio de salida |
|---|---|---|
| 5.1 | Integración cliente/API | El navegador lee estado persistido y envía comandos idempotentes a través de un límite de confianza del servidor; ninguna credencial privilegiada queda en el bundle. |
| 5.2 | Agentes y navegación | Planificación determinista de rutas, obstáculos y estados de movimiento; pruebas de bloqueo, inaccesibilidad y múltiples agentes. |
| 5.3 | Cocina y estaciones | Estaciones con capacidades/recetas, colas de trabajo, asignación y finalización por ticks. |
| 5.4 | Servicio y comportamiento | Paciencia, grupos, colas, mesas, tiempos de espera y rotación configurables, con parámetros marcados según evidencia. |
| 5.5 | Catálogo histórico | Datos canónicos importados con procedencia, versión, confianza y reglas de conciliación. |
| 5.6 | Renderer | Comparación técnica Phaser/PixiJS, prototipo seleccionado y pipeline de assets propios o autorizados. |
| 5.7 | Producción y resiliencia | Autenticación real, autorización por propietario, rate limits, snapshots, backup/restore, concurrencia y carga. |

## Orden de ejecución

1. **5.1 — contrato de integración y frontera de seguridad.** El API actual usa un token compartido y x-player-key; es desarrollo, no autenticación de producción. El cliente no debe recibir el token del servidor. Antes de conectar el navegador se implementará una sesión de aplicación/BFF con cookie HttpOnly, SameSite y protección CSRF, o mecanismo equivalente validado.
2. **5.2 — navegación de agentes.** Incrementos 5.2-A (planificador A*) y 5.2-B (posición, destino y movimiento de clientes por ticks) implementados y validados. El bloque 5.2 sigue abierto hasta integrar mesas, ciclo de visita, empleados y coordinación multiagente. El movimiento de una celda por tick es provisional, no un parámetro histórico confirmado.
3. **5.3 y 5.4 — estaciones, trabajo y comportamiento.**
4. **5.5 — catálogo y parámetros históricos.**
5. **5.6 — renderer definitivo.**
6. **5.7 — endurecimiento y validación integral.**

## Primer incremento implementado

reconstruction/core/src/agents.mjs agrega planificación de rutas de clientes reutilizando A*. Los obstáculos se derivan de huellas de mobiliario, posiciones de otros clientes cuando estén presentes y bloqueos adicionales del escenario. El módulo devuelve una ruta determinista o una razón de inaccesibilidad. No modifica todavía el estado persistido ni simula velocidad, animaciones o preferencias históricas.

La planificación es una política propuesta para esta reconstrucción, no una afirmación sobre el algoritmo original de Playfish.

## Riesgos y límites

- No colocar tokens de API privilegiados en JavaScript entregado al navegador.
- No convertir valores provisionales del perfil de desarrollo en parámetros históricos confirmados.
- No usar assets extraídos del juego sin verificar derechos y permisos.
- La planificación A* existente es ortogonal y determinista; no se atribuye al juego original.
- El primer incremento de agentes es una función de dominio, no una IA completa ni un sistema de movimiento animado.

## Verificación

El incremento 5.2-A (planificador determinista de rutas) quedó verificado: workflow de núcleo run 41695877982, conclusión success; los cuatro tests de agentes también pasaron en el run 41695870807 y la validación de sintaxis en 41695877982. Los archivos están recuperables desde main. El bloque 5.2 completo sigue abierto: faltan posición persistente, movimiento por ticks, navegación de empleados e integración con el ciclo de simulación.


## Estado incremental al 2026-11-03

- **5.2-A:** planificador determinista A* de rutas de clientes, validado en CI. Ver [cierre 5.2-A](../research/phase-5-block-5.2A-closeout-2026-11-03.md).
- **5.2-B:** posición inicial, destino, ruta persistida en estado, movimiento por ticks y bloqueo por mobiliario/otros clientes. Validado en [workflow 41702127838](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41702127838), 25 pruebas aprobadas. Ver [cierre 5.2-B](../research/phase-5-block-5.2B-closeout-2026-11-03.md).
- **5.2-C:** mesas con asientos/accesos declarados, reserva determinista, ruta al asiento, transición a sentado y liberación tras pago. Validado en [workflow 41706028142](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41706028142), 28 pruebas aprobadas. Ver [cierre 5.2-C](../research/phase-5-block-5.2C-closeout-2026-11-03.md).
- **5.2-D:** contratación provisional de empleados, spawn sin solapamientos, navegación A* y movimiento por ticks con obstáculos de mobiliario, clientes y otros empleados. Validado en [workflow 41706568349](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41706568349), 31 pruebas aprobadas. Ver [cierre 5.2-D](../research/phase-5-block-5.2D-closeout-2026-11-03.md).
- **5.2-E:** cola de tareas, despacho determinista por rol/prioridad, reserva de destinos, navegación, ejecución por ticks y liberación del empleado. Validado en [workflow 41706963312](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41706963312), 33 pruebas aprobadas. Ver [cierre 5.2-E](../research/phase-5-block-5.2E-closeout-2026-11-03.md).
- **5.2-F:** salida física del cliente, liberación de mesa, bloqueo del cierre mientras existan clientes saliendo y ciclo completo persistido en API/PostgreSQL. Core validado en [workflow 41707451987](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41707451987), API/PostgreSQL en [workflow 41708213066](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41708213066). Ver [cierre 5.2-F](../research/phase-5-block-5.2F-closeout-2026-11-03.md).
- **5.2 — CERRADO en alcance de agentes y ciclo de visita MVP.** No equivale a paridad histórica; el cliente visual aún no consume todos los comandos de la API.
- **Siguiente:** 5.3, estaciones de cocina con capacidad limitada, asignación de órdenes y liberación de estaciones por ticks.


## Estado de Etapa 5 — 2026-11-03

- **5.2 — cerrado en alcance MVP:** planificación/movimiento de clientes, mesas y asientos, navegación de empleados, despacho multiagente de tareas y salida física; persistencia API/PostgreSQL verificada. Los bloques 5.1 y 5.3–5.7 siguen pendientes o en curso.
- **5.3 — cerrado en alcance MVP:** estaciones tipadas con capacidad, colas FIFO de preparación, reserva de ingredientes, despacho por ticks, liberación al completar y comandos API persistidos. Core: [workflow 41708923423](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41708923423), 38 pruebas aprobadas. API/PostgreSQL: [workflow 41708870405](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41708870405). Ver [cierre 5.3](../research/phase-5-block-5.3-closeout-2026-11-03.md). La asignación automática de cocineros a estaciones sigue pendiente.

- **5.3 — cerrado el 2026-11-03 en alcance MVP** (verificación core + API/PostgreSQL). Siguiente: integrar tareas de empleados con estaciones/pedidos y avanzar a 5.4 (paciencia, grupos, colas y preferencias).

- **5.4 — cerrado en alcance MVP:** capacidad de cola, paciencia por ticks, grupos con reserva multi-asiento y evaluación de preferencias. Core: [workflow 41709851568](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41709851568), 44 pruebas. API/PostgreSQL: [workflow 41709851276](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41709851276). Ver [cierre 5.4](../research/phase-5-block-5.4-closeout-2026-11-03.md). Afinidades sociales y preferencias individuales de miembros siguen fuera de alcance.


## Avance adicional — 2026-11-03

- **5.1 — CERRADO en alcance de cliente remoto mínimo:** cliente browser same-origin con login, sesión HttpOnly, CSRF, creación/lectura de sesión PostgreSQL y envío de comandos idempotentes. Workflow core [41724790290](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41724790290), 46 pruebas aprobadas; workflow API/PostgreSQL [41724790367](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41724790367), success. Ver [cierre 5.1](../research/phase-5-block-5.1-closeout-2026-11-03.md). La escena isométrica Canvas existente aún funciona en modo local; la página remota es un cliente mínimo separado, no una integración completa de la escena.
- **5.5 — investigación e inventario ampliados, todavía PARCIAL:** existen catálogos CSV de objetos (219 registros), avatar/identidad (22), comunicación/buzón (23), clientes/servicio/popularidad (30), economía/offline (52), empleados/energía (34), quiz/Gourmet King (20), jardines/ingredientes (41), progresión/logros (45), social/multijugador (27), construcción/colocación (29), dimensiones interiores (26), expansiones exteriores (14), eventos/promociones (141) y estaciones especializadas (9). Cada expediente conserva fuentes y estado de evidencia; varios sistemas permanecen explícitamente parciales. Aún falta una importación automatizada/reconciliada de todo este inventario a las entidades canónicas de PostgreSQL y cerrar discrepancias/cobertura.
- **5.6 — renderer:** pendiente de prototipo comparativo ejecutable y decisión validada.
- **5.7 — producción y resiliencia:** pendiente rate limiting/anti-abuso, administración de cuentas, despliegue HTTPS, backup/restore, carga/concurrencia, HA y observabilidad.

La Etapa 5 continúa ABIERTA. No se declara paridad histórica ni readiness de producción.


## Revisión de 5.5 y 5.6 — 2026-11-03

- **5.5 — staging histórico validado; promoción canónica parcial:** se reutilizó la pipeline de staging reproducible. Workflow [41727510306](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727510306) pasó con 29 CSV, 1.658 filas, 1.658 registros de evidencia, 77 recetas, 61 ingredientes, 222 relaciones y promoción canónica adicional de 219 objetos + 219 versiones + 219 vínculos de evidencia, reconciliación passed. Ver [hito de staging 5.5](../research/phase-5-block-5.5-staging-milestone-2026-11-03.md). Los catálogos de objetos, eventos, construcción, avatar, economía, estaciones, social, comunicación y audio siguen en staging/evidencia; faltan sus promociones canónicas y reconciliación.
- **5.6 — prototipo PixiJS creado y build multipágina validado:** `reconstruction/client/pixi-prototype.html` y `pixi-prototype.mjs` muestran una escena isométrica con placeholders y cargas seleccionables de 500/1.000/2.000 objetos. Build Vite + PixiJS 8 y suite de 46 pruebas pasaron en [workflow 41726023515](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41726023515). Ver [decisión preliminar Phaser/PixiJS](phase-5-renderer-decision.md). No se declara el renderer definitivo hasta completar benchmark reproducible y pruebas de navegador.
- **5.7 — pendiente:** rate limiting/anti-abuso, despliegue HTTPS, gestión de cuentas, backups/restore, HA, carga y observabilidad.

La Etapa 5 sigue ABIERTA. La autenticación remota mínima 5.1 está cerrada; eso no implica que la escena principal esté conectada al servidor ni que el sistema esté listo para producción.


## Avance de seguridad/resiliencia 5.7 — 2026-11-03

- **Login anti-abuso:** rate limiting persistente PostgreSQL, buckets hash por username/IP, 8 fallos por usuario y 30 por IP en 15 minutos, HTTP 429 + Retry-After. Pruebas de integración aprobadas en [run 41726317714](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41726317714).
- **Backup lógico y restore:** `pg_dump` custom + `pg_restore` en una base limpia; conteos de dominio y constraints comparados. [Run 41726428468](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41726428468) success.
- Ver [hitos 5.7](../research/phase-5-block-5.7-auth-hardening-milestone-2026-11-03.md).

5.7 sigue abierto: falta rate limiting de endpoints de juego, retención/limpieza de buckets, IP confiable detrás de proxy, gestión/recuperación de cuentas, TLS y despliegue real, backup remoto cifrado/PITR, pruebas RPO/RTO, HA, carga, observabilidad y alertas.


### 5.5 — promoción canónica de objetos

El workflow [41727510306](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727510306) ejecutó `scripts/phase5_promote_item_catalog.py` sobre PostgreSQL limpio y validó 219 `rc2.items`, 219 `rc2.item_versions` bajo `unknown-historical-build`, 219 vínculos de evidencia y una reconciliación `passed`. Las clasificaciones de familia se marcan como regla provisional; campos no documentados (precio, unlock, footprint, rotación) permanecen NULL. 5.5 continúa con los demás catálogos.


### 5.3-C — cocineros y puntos de trabajo de estación

**CERRADO y validado.** Estaciones con `workAccess` reservan capacidad; órdenes esperan cocinero, A* dirige al empleado al acceso, la preparación comienza al llegar y el empleado/estación se liberan al terminar. Core [run 41727849700](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727849700): 49/49 pruebas. API/PostgreSQL [run 41727849440](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727849440): success, incluye recuperación tras reinicio. Ver [cierre 5.3-C](../research/phase-5-block-5.3C-closeout-2026-11-03.md). Las reglas de acceso y velocidad siguen siendo provisionales.


### 5.5 — promoción canónica de eventos

El workflow [41728149586](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41728149586) ejecutó `scripts/phase5_promote_events.py` y validó 141 `rc2.events`, 141 `rc2.event_versions`, 141 vínculos de evidencia y reconciliación `passed`. Las fechas se mantienen como ventanas textuales cuando falta precisión; no se fabrican timestamps ni una versión del juego. El catálogo restante sigue en staging.


### 5.1 — escena isométrica Beta 0 conectada

La página `reconstruction/client/beta.html` usa PixiJS y `api-client.mjs` para iniciar sesión, crear/recuperar una sesión, editar el restaurante y ejecutar el ciclo básico de cliente/pedido/cocina/cobro contra el servidor. Se añadieron contratación de cocinero y configuración de salida. Build Beta [41728604884](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41728604884) y build/core [41728604926](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41728604926) pasaron; el ciclo API de cocinero persistido y reinicio pasó en [41727849440](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727849440). Falta QA manual en navegador/dispositivos, integración de assets y validación UX.


### 5.5 — promoción canónica de progresión

Workflow [41729135247](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41729135247) pasó con 33 logros, 12 desafíos, 12 versiones de misión, 12 objetivos y 57 vínculos de evidencia, reconciliación `passed`. Los desafíos quedan como `draft`; no se infiere repetibilidad ni fechas. Ver [hito 5.5](../research/phase-5-block-5.5-staging-milestone-2026-11-03.md).


### 5.5 — promoción de parámetros de personal y energía

Workflow [41729503216](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41729503216) pasó con 34 definiciones de parámetros, 34 valores y 68 vínculos de evidencia. El config set histórico queda `frozen`, namespace `read_only` y versión `draft`, no publicado. Los valores contradictorios de recuperación de energía se conservan por separado y disputados. Ver [hito 5.5](../research/phase-5-block-5.5-staging-milestone-2026-11-03.md).


## Cierre definitivo del bloque 5.5 — 2026-11-03

**5.5 CERRADO** en el alcance de ingestión reproducible, trazabilidad, evidencia y promoción de los catálogos históricos inventariados. El workflow [41732540447](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41732540447) terminó en `success` desde PostgreSQL limpio: 38 CSV, 1.867 filas, 1.867 registros de evidencia, promoción de recetas/ingredientes, objetos, eventos, progresión y 18 catálogos de parámetros/metadatos históricos con reconciliación. Los conjuntos de metadatos permanecen congelados, de solo lectura y en borrador; no se publican como balance runtime. Ver [cierre 5.5](../research/phase-5-block-5.5-closeout-2026-11-03.md).

Este cierre reemplaza los estados parciales anteriores de 5.5 en la cronología de este documento. No demuestra cobertura exhaustiva de recursos/binarios no recuperados ni paridad con una build concreta.


## Actualización 5.6 y 5.7 — 2026-11-03

- **5.6:** se añadió un tercer prototipo ejecutable Phaser 4 y un harness Playwright para medir Canvas 2D, PixiJS y Phaser en Chromium con cargas 500/1.000/2.000, p95 de frame time, FPS aproximado, heap cuando está disponible, resize e input Phaser. El workflow [41733372592](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41733372592) está en validación; no se declara cerrado hasta ver sus resultados y revisar limitaciones del entorno headless.
- **5.7:** se añadieron límites persistentes de escritura API por jugador/IP para creación de sesiones y comandos. La prueba PostgreSQL [41733120880](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41733120880) pasó con cinco pruebas, incluida la cuota de 60 comandos/minuto por jugador. Ver [hitos de seguridad](../research/phase-5-block-5.7-auth-hardening-milestone-2026-11-03.md). Siguen pendientes limpieza de buckets, proxy confiable, recuperación/MFA, TLS/despliegue, PITR/RPO/RTO, HA, carga y observabilidad.


### 5.7 — actualización de controles operativos

Se validaron límites de comandos por jugador/IP, allowlist explícita de proxies confiables mediante `RC_TRUSTED_PROXY_IPS` y limpieza de buckets vencidos mediante `database/ops/cleanup-rate-limit-buckets.sh`. [Workflow API/PostgreSQL 41733636169](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41733636169) pasó con seis pruebas. La limpieza debe programarse en el entorno. Todavía faltan recuperación/MFA, despliegue TLS, backup remoto cifrado/PITR, RPO/RTO, HA, carga y observabilidad.


### 5.7 — readiness y concurrencia multiinstancia validadas

Se añadió `GET /ready` con comprobación PostgreSQL y prueba concurrente de 50 comandos distribuidos entre dos instancias API, con recibos/eventos y estado final reconciliados. [Workflow 41734414004](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41734414004) pasó con siete pruebas y backup/restore lógico. Esto no demuestra HA, failover, RPO/RTO ni rendimiento de producción. Ver [hitos 5.7](../research/phase-5-block-5.7-auth-hardening-milestone-2026-11-03.md).


## Cierre definitivo de 5.6 — 2026-11-03

**5.6 CERRADO en alcance de comparación técnica, benchmark automatizado y selección del renderer para el MVP.** PixiJS 8 queda como objetivo, Canvas 2D como baseline/fallback de diagnóstico y Phaser 4 no se selecciona. El workflow [41734732661](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41734732661) pasó con nueve combinaciones, resize responsive, input Phaser, build y suite core. Ver [cierre 5.6](../research/phase-5-block-5.6-closeout-2026-11-03.md), [ADR](phase-5-renderer-decision.md) y [protocolo](../research/phase-5-renderer-benchmark-protocol-2026-11-03.md).

La decisión no certifica rendimiento en GPU/dispositivos físicos. Atlas, animaciones, recuperación de contexto y QA real quedan como gates previos a producción/Etapa 6.


### 5.7 — snapshots transaccionales validados

Se añadieron snapshots iniciales y checkpoints cada 50 comandos aceptados, con hash SHA-256 y persistencia transaccional en `rc2.reconstruction_snapshots`. La prueba de dos instancias verifica snapshots de versión 0 y 50 tras un burst concurrente. [Workflow 41735290144](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41735290144) pasó con siete pruebas y backup/restore lógico. Los snapshots no sustituyen backups externos/PITR. Ver [hitos 5.7](../research/phase-5-block-5.7-auth-hardening-milestone-2026-11-03.md).
