# Etapa 6 — Beta 0 jugable y validación con usuarios

**Estado:** iniciada; no declarada completada.  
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

**Estado:** Beta 0 EN CONSTRUCCIÓN. Cliente inicial en reconstruction/client/beta.html y beta.mjs; compilar y probar en navegador antes de declarar usable la beta.
