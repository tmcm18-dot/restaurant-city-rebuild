# Etapa 2 — quinto bloque: sistema social e interacción entre restaurantes

**Estado:** diseño documentado; pendiente de integración y pruebas en PostgreSQL.  
**Fecha:** 2026-11-02.  
**Dependencias:** modelos de contenido, estado del jugador/restaurante, mecánicas y economía.

## Objetivo

Definir las estructuras para amistades, vecinos, visitas a restaurantes, interacciones, regalos, logros, clasificaciones, notificaciones y actividad social. Este es un diseño de reconstrucción: no afirma que todas estas funciones existieran en todas las versiones históricas.

## 1. Perfil social y relaciones

El bloque 2 ya contiene `player_relationships`, con relaciones dirigidas y tipos como amigo, bloqueado, seguido o vecino.

Este bloque agrega `social_invitations` para gestionar invitaciones pendientes, aceptadas, rechazadas, canceladas o vencidas. Al aceptar una invitación, un servicio debe crear o actualizar las relaciones correspondientes en una transacción. Las relaciones recíprocas no se deben asumir automáticamente sin comprobar la regla de la versión.

## 2. Visitas a restaurantes

`restaurant_visits` registra:
- jugador visitante;
- restaurante visitado;
- propietario anfitrión;
- modalidad de visita;
- inicio, finalización y estado;
- resumen de la visita e idempotencia.

La validación debe comprobar que el anfitrión sea propietario del restaurante y que la configuración de privacidad permita la visita. El registro no implica por sí mismo que el visitante haya recibido una recompensa.

## 3. Interacciones sociales

`social_interactions` conserva acciones realizadas durante una visita o entre jugadores. El tipo y el contenido quedan configurables para no inventar una lista cerrada de acciones históricas. Cada acción debe respetar bloqueos, privacidad, límites y reglas de la versión.

## 4. Regalos

- `social_gift_definitions`: catálogo de regalos permitidos por versión, límites y evidencia.
- `social_gifts`: envío, destinatario, estado, snapshot y reclamo.

Un regalo reclamado debe aplicar su efecto exactamente una vez. Si entrega monedas, debe generar el movimiento de wallet correspondiente; si entrega objetos o ingredientes, debe registrar el movimiento de inventario. El cambio de estado del regalo y la aplicación del premio deben ser atómicos o coordinarse con outbox e idempotencia.

Los límites diarios no se garantizan con una restricción CHECK: necesitan una transacción con bloqueo o contador atómico por remitente, destinatario, tipo y ventana temporal.

## 5. Logros

- `achievement_definitions`: nombre, descripción, criterios, recompensa y evidencia.
- `player_achievements`: progreso, finalización y reclamo.

Los criterios deben evaluarse del lado servidor a partir de eventos verificables. La recompensa se vincula a una definición versionada y no debe concederse dos veces.

## 6. Clasificaciones

- `leaderboard_definitions`: métrica, ámbito (global, amigos, regional, evento), período y dirección del ranking.
- `leaderboard_entries`: puntuación y posición calculadas.

Los resultados se calculan desde datos de servidor. La tabla conserva snapshots de cálculo para auditoría; no debe confiarse en posiciones enviadas por clientes. El alcance y la frecuencia de actualización deben corresponder a cada versión.

## 7. Notificaciones y actividad

- `player_notifications`: avisos del sistema, regalos, invitaciones, logros y eventos.
- `player_activity_events`: actividad con visibilidad privada, amigos o pública y vencimiento opcional.

La lectura de feeds debe aplicar controles de acceso. Los avisos y eventos derivados de una misma acción deben ser idempotentes para evitar duplicados.

## 8. Privacidad y seguridad

1. Respetar bloqueos y preferencias de visibilidad antes de permitir visitas o interacciones.
2. No exponer identificadores de autenticación ni datos privados en perfiles o feeds.
3. Verificar que el propietario indicado sea dueño del restaurante visitado.
4. Aplicar límites de regalos en operaciones transaccionales.
5. Calcular logros y rankings en el servidor.
6. Registrar premios sociales en los libros de economía e inventario.
7. Permitir moderación y desactivación de funciones sociales por versión/configuración.

## 9. Separación entre evidencia histórica y propuesta

El modelo soporta funciones sociales configurables, pero no fija como hecho histórico:
- cantidad máxima de amigos o vecinos;
- frecuencia y límites de regalos;
- recompensas por visitar o ayudar;
- acciones exactas disponibles en una visita;
- existencia, métrica y periodicidad de rankings;
- lista y condiciones de logros;
- privacidad y notificaciones por build.

Estos valores se cargarán únicamente cuando haya fuentes, capturas o código que los respalden.

## 10. Archivos y aceptación

- SQL: `database/schema/phase-2-social-systems.sql`
- Documento: `docs/architecture/phase-2-social-systems.md`

Criterios de aceptación documental:
- invitaciones y relaciones modeladas;
- visitas e interacciones modeladas;
- regalos con reclamo idempotente;
- logros y rankings modelados;
- notificaciones y actividad con controles de privacidad;
- límites históricos y técnicos identificados.

**Pendiente:** ejecutar SQL junto con los bloques anteriores, crear pruebas de propiedad del restaurante, privacidad/bloqueos, límites de regalos, reclamos duplicados y cálculo de rankings. Este bloque no cierra la etapa 2.
