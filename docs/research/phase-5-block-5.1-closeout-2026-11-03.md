# Cierre 5.1 — integración del cliente con API autenticada

**Fecha:** 2026-11-03  
**Estado:** CERRADO en alcance de cliente remoto mínimo y frontera BFF autenticada.  
**Commit validado:** `6feb66bf83b3ff14854d89679138fbc13593e839`

## Implementación

- `reconstruction/client/api-client.mjs`: cliente HTTP same-origin para login, sesión actual, logout, creación/lectura de sesiones y comandos.
- `reconstruction/client/remote.html` + `remote.mjs`: consola de control remoto para autenticar, crear/recuperar una sesión y enviar comandos.
- `reconstruction/client/beta.html` + `beta.mjs`: escena isométrica PixiJS conectada a la misma API autenticada. Permite colocar mesa/cocina, contratar cocinero, configurar salida, cargar stock, abrir el restaurante, recibir/asignar clientes, crear pedidos, despachar cocina, avanzar ticks, servir y cobrar.
- Las cookies de sesión permanecen HttpOnly. El token CSRF se mantiene en memoria y se envía en operaciones mutables. El navegador no recibe el token privilegiado del servicio.
- `database/migrations/phase-5-apply.sh`: aplicación repetible del esquema de cuentas y sesiones web.
- Workflow PostgreSQL ampliado para aplicar el esquema de autenticación antes de las pruebas.

## Seguridad y persistencia comprobadas

- Contraseñas con hash scrypt; tokens de sesión opacos almacenados como SHA-256.
- Cookie de sesión HttpOnly, SameSite Strict y Secure configurable (Secure habilitado por defecto).
- Validación de Origin y CSRF para operaciones mutables desde navegador.
- Sesión revocable en logout y expiración en base de datos.
- Autorización de lectura/escritura de sesión por propietario.
- Comandos con ID idempotente; persistencia y recibos gestionados transaccionalmente por PostgreSQL.

## Validación

- Core y cliente: [workflow 41724790290](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41724790290), **success**, 46 pruebas aprobadas, 0 fallos.
- API/PostgreSQL: [workflow 41724790367](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41724790367), **success**. Aplicó esquema base, runtime y autenticación; ejecutó el test de cuenta, login válido/inválido, cookie HttpOnly, rechazo CSRF, creación y lectura de sesión, comando autenticado, logout y revocación; también mantuvo las pruebas previas de ciclo de visita y persistencia.
- La primera ejecución detectó un problema de limpieza de fixtures por FK hacia restaurantes. Se corrigió eliminando sesiones y restaurantes de prueba antes del jugador; la ejecución final pasó.

## Uso

Desde el mismo origen que sirve la API, abrir `/reconstruction/client/remote.html`. Requiere HTTPS en despliegue real, `RC_ALLOWED_ORIGINS` correctamente configurado y una cuenta creada por un procedimiento administrativo confiable. No se agregó registro público de cuentas.

## Límites que permanecen para 5.7

Este cierre no convierte el servicio en producción lista:
- falta rate limiting distribuido y protección anti-abuso;
- falta aprovisionamiento/recuperación administrativa de cuentas y rotación de credenciales;
- falta configurar y verificar un despliegue real HTTPS con proxy/BFF same-origin;
- faltan backup/restore, pruebas de carga, HA y observabilidad operativa;
- el cliente Canvas 2D original sigue siendo una demo local; la página remota es una consola funcional mínima, no la integración completa de la escena isométrica.


## Integración de escena Beta 0 — 2026-11-03

- [Workflow Beta client 41728604884](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41728604884): **success**, build de la página Beta y suite core.
- [Workflow core/client 41728604926](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41728604926): **success**, build multipágina y 49 pruebas core.
- [Workflow API/PostgreSQL 41727849440](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727849440): **success**, prueba de cocinero/estación a través del API, estado recuperado después del reinicio.
