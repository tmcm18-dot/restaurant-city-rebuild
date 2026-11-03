# Etapa 6 — Beta 0 jugable y validación con usuarios

**Estado:** base visual y build CI completados; beta funcional todavía no validada manualmente.  
**Objetivo:** convertir el vertical slice de dominio en una beta interna visual, persistente y verificable.

## Definición de Beta 0

Una persona con cuenta provisionada debe poder, desde un navegador moderno:
1. Iniciar sesión y crear un restaurante o recuperar una sesión persistida.
2. Ver una grilla isométrica y colocar una mesa y una estación de cocina.
3. Cargar ingredientes y abrir el restaurante.
4. Recibir un cliente, asignarle una mesa y registrar un pedido.
5. Enviar el pedido a preparación, avanzar el reloj lógico, servirlo y cobrar.
6. Recargar la página y recuperar el estado desde PostgreSQL.
7. Completar el flujo sin exponer credenciales privilegiadas en el navegador.

La beta usa arte geométrico original y fixtures de desarrollo. No incluye assets extraídos de Playfish ni afirma paridad histórica.

## Incrementos y criterios

| Incremento | Entrega | Criterio verificable |
|---|---|---|
| 6.0-A | Cliente visual conectado | Escena PixiJS consume BFF/API autenticado y dibuja estado persistido |
| 6.0-B | Ciclo jugable | Colocación, apertura, cliente, mesa, pedido, cocina, ticks, servicio y cobro |
| 6.0-C | Recuperación | Crear/cargar sesión y restaurar estado al recargar |
| 6.0-D | Calidad de beta | Build reproducible, pruebas core/API, validación escritorio y móvil |
| 6.0-E | Cierre beta interna | Prueba manual documentada con cuenta provisionada y despliegue same-origin HTTPS |

## Límites

- Acceso mediante cuenta provisionada; no hay registro público.
- Los parámetros del perfil development-v1 son provisionales, no evidencia histórica.
- El navegador presenta el estado del servidor; no ejecuta una simulación autoritativa.
- No se considerará completa por compilar: requiere prueba real del ciclo y recuperación.
- Antes de una beta externa: conciliación mínima del catálogo (5.5), decisión de renderer con mediciones (5.6) y seguridad/operación (5.7).

## Registro de validación

| Fecha | Entorno | Resultado | Evidencia |
|---|---|---|---|
| Pendiente | Escritorio Chromium/Firefox | Pendiente | Pendiente |
| Pendiente | Android Chrome | Pendiente | Pendiente |
| Pendiente | API + PostgreSQL same-origin HTTPS | Pendiente | Pendiente |

## Implementación y verificación inicial

- Cliente Beta 0: reconstruction/client/beta.html y beta.mjs.
- Renderer: PixiJS 8; geometría isométrica original generada por código.
- Integración: api-client.mjs, sesión autenticada same-origin, comandos idempotentes y estado del servidor.
- Build multipágina: reconstruction/client/vite.config.mjs incluye beta.html y target esnext para inicialización asíncrona de PixiJS.
- CI [run 41727141011](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41727141011): **success**. Instalación, build de navegador y suite del core finalizaron correctamente.

## Secuencia de prueba manual

1. Abrir beta.html en el despliegue same-origin HTTPS e iniciar sesión con una cuenta provisionada.
2. Crear un restaurante; seleccionar una celda libre y colocar mesa; seleccionar otra celda y colocar cocina.
3. Agregar stock y abrir el local.
4. Recibir un cliente y asignarle mesa. Avanzar ticks hasta que el cliente termine de caminar y quede sentado.
5. Crear pedido, enviarlo a cocina y avanzar ticks hasta que quede listo.
6. Servir y cobrar. Recargar la página, iniciar sesión y recuperar el ID de sesión para comprobar persistencia.

**Pendiente:** prueba manual real del flujo anterior, validación visual en escritorio y Android, y confirmación de despliegue con API/PostgreSQL same-origin HTTPS. Por eso Beta 0 sigue EN CONSTRUCCIÓN y no se declara todavía utilizable.
