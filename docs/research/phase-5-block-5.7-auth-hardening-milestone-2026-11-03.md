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

- La IP se obtiene de `req.socket.remoteAddress`; detrás de un reverse proxy todos los usuarios podrían compartir la IP del proxy. La extracción de IP reenviada debe configurarse solo con proxies confiables antes de desplegar.
- No se ha implementado rate limiting para todos los comandos API, protección de abuso de gameplay ni cuotas por cuenta.
- No hay proceso de limpieza/retención de buckets expirados.
- No hay recuperación de cuenta, MFA ni consola administrativa de altas/bajas.
- El control no sustituye WAF, monitorización ni controles de infraestructura.

## Siguiente

Validar backup/restore de PostgreSQL en CI, definir restauración operativa y después ejecutar pruebas de carga/concurrencia y observabilidad. Este hito no cierra 5.7.
