# Etapa 5.7 — hito de endurecimiento de autenticación

**Fecha:** 2026-11-03  
**Estado:** hito parcial validado; seguridad y resiliencia de producción siguen abiertas.

## Controles añadidos

- Tabla PostgreSQL `rc2.web_login_rate_limits` con claves SHA-256; no almacena el username ni la IP en claro.
- Ventana móvil fija de 15 minutos.
- Límite por nombre de cuenta: 8 fallos por ventana.
- Límite por IP observada por el socket: 30 fallos por ventana.
- Respuesta HTTP 429 con `Retry-After` al alcanzar el límite.
- El inicio de sesión válido limpia el bucket del nombre de usuario.
- Actualización de contadores mediante `INSERT ... ON CONFLICT` atómico en PostgreSQL, compartido entre instancias del servicio.

## Validación

[Workflow API/PostgreSQL 41726317714](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41726317714): **success**.

Tres pruebas de integración aprobadas:
1. Ciclo de restaurante autenticado, persistencia y reinicio.
2. Cookie HttpOnly, CSRF, autorización por propietario y revocación.
3. Ocho intentos inválidos, bloqueo 429, cabecera Retry-After y rechazo del intento correcto mientras dura el bloqueo.

## Límites

- La resolución de IP ahora acepta `X-Real-IP` únicamente cuando `req.socket.remoteAddress` coincide exactamente con una dirección declarada en `RC_TRUSTED_PROXY_IPS`. Si la lista está vacía o el peer no coincide, se ignora el header y se usa el socket remoto. El reverse proxy debe eliminar el header entrante del cliente y escribir su propio valor.
- Se añadió rate limiting persistente para escrituras de juego: 60 comandos/minuto por jugador y 600 solicitudes/minuto por IP y scope; se aplica a creación de sesiones y comandos, con HTTP 429 + Retry-After. El bucket usa hashes y PostgreSQL atómico. No equivale a WAF ni a cuotas globales por cuenta.
- Se añadió limpieza operativa de buckets expirados: `database/ops/cleanup-rate-limit-buckets.sh` ejecuta `cleanup-rate-limit-buckets.sql`, que elimina registros no bloqueados o bloqueos vencidos con más de 24 horas. Debe programarse desde el scheduler/cron del entorno.
- No hay recuperación de cuenta, MFA ni consola administrativa de altas/bajas.
- El control no sustituye WAF, monitorización ni controles de infraestructura.

## Siguiente

Validar backup/restore de PostgreSQL en CI, definir restauración operativa y después ejecutar pruebas de carga/concurrencia y observabilidad. Este hito no cierra 5.7.


## Segundo hito 5.7 — backup lógico y restauración

La pipeline PostgreSQL ahora crea una base de restauración aislada, ejecuta `pg_dump` en formato custom y restaura con `pg_restore --clean --if-exists --no-owner --no-acl`. Después compara conteos de tablas de dominio y restricciones no validadas entre origen y destino.

[Workflow API/PostgreSQL 41726428468](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41726428468): **success**. Resultado:

`BACKUP_RESTORE_PASS counts=1|2|2|26|0|0|0|0|0`

El orden de los conteos es players, restaurants, reconstruction_sessions, runtime_domain_events, web_accounts, web_sessions, evidence_records, sources y restricciones rc2 no validadas. El test demuestra un backup lógico y restauración en PostgreSQL limpio; no prueba PITR, WAL archiving, RPO/RTO, backup remoto cifrado ni recuperación ante pérdida de región.


## Tercer hito 5.7 — rate limiting de escrituras de juego

La API ahora aplica buckets persistentes PostgreSQL por jugador y dirección IP a la creación de sesiones y a los comandos de simulación. El presupuesto de comandos es 60 solicitudes por minuto por jugador y 600 por minuto por IP/scope. Las claves se almacenan como SHA-256, los incrementos son atómicos y el bloqueo responde HTTP 429 con `Retry-After`. Los reintentos idempotentes ya procesados se responden antes de consumir presupuesto, para no penalizar retransmisiones de red.

La tabla `rc2.web_api_rate_limits` se crea de forma idempotente mediante la migración de autenticación.

[Workflow API/PostgreSQL 41733120880](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41733120880): **success**. Cinco pruebas de integración aprobadas, incluida una que valida 60 comandos aceptados y el rechazo del comando 61 para el mismo jugador.

**Pendiente:** retención/limpieza de buckets, configuración explícita de proxies confiables, recuperación de cuenta/MFA, despliegue HTTPS, backup remoto cifrado/PITR, RPO/RTO, HA, carga y observabilidad.


## Cuarto hito 5.7 — IP detrás de proxy y retención de buckets

- `RC_TRUSTED_PROXY_IPS` admite una lista de IPs exactas de proxies confiables. Solo esas conexiones pueden aportar `X-Real-IP`; los headers de conexiones no confiables se ignoran.
- Se añadió `database/ops/cleanup-rate-limit-buckets.sql` y su runner `database/ops/cleanup-rate-limit-buckets.sh`. La limpieza retiene los buckets activos y elimina los vencidos con más de 24 horas; la ejecución periódica debe configurarse en el entorno operativo.
- [Workflow API/PostgreSQL 41733636169](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41733636169): **success**, seis pruebas de integración, cero fallos. Incluye límites de gameplay y resolución de IP confiable.
- Backup/restore lógico continúa validado en el mismo workflow. PITR, cifrado remoto, RPO/RTO y recuperación de región no están cubiertos.


## Quinto hito 5.7 — readiness y concurrencia entre instancias

- `GET /ready` ejecuta `SELECT 1` y devuelve HTTP 200 cuando PostgreSQL está disponible o HTTP 503 cuando no lo está. `GET /health` se mantiene como comprobación de proceso.
- Se añadieron dos instancias HTTP en una prueba de integración contra la misma base PostgreSQL. Cincuenta comandos concurrentes con claves únicas se distribuyen entre ambas instancias; la prueba verifica 50 respuestas aceptadas, stock final 50, versión 50 y 50 recibos/eventos persistidos.
- [Workflow API/PostgreSQL 41734414004](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41734414004): **success**, siete pruebas de integración aprobadas, cero fallos, más backup/restore lógico aprobado.
- Esto demuestra serialización y persistencia entre dos procesos de API en CI; no demuestra alta disponibilidad real, balanceador, failover PostgreSQL ni objetivos RPO/RTO.


## Sexto hito 5.7 — snapshots durables

Se añadió `rc2.reconstruction_snapshots` con hash SHA-256 del estado canónico. Cada sesión crea un snapshot inicial en versión 0; cada 50 comandos aceptados se guarda un checkpoint periódico en la misma transacción que actualiza el estado y el evento. La prueba multiinstancia de 50 comandos valida dos checkpoints (0 y 50), el payload del snapshot final y su hash de 64 caracteres.

[Workflow API/PostgreSQL 41735290144](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41735290144): **success**, siete pruebas de integración y backup/restore lógico aprobados. El esquema completo también pasó [workflow 41735234553](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41735234553).

Los snapshots mejoran recuperación y auditoría dentro de la base, pero no sustituyen backups externos ni PITR. No se declara RPO/RTO ni HA.
