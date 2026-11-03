# Bloque 26 — Telemetría del jugador y analítica de comportamiento

**Estado:** documentación de arquitectura publicada; implementación pendiente.

## Objetivo
Definir analítica de producto para estudiar actividad, progresión y uso de funciones del juego. Se diferencia de la observabilidad operativa del bloque 19 (logs, métricas técnicas, trazas, salud e incidentes) y de las métricas internas de simulación del bloque 10.

## Modelo incorporado
El SQL complementario define:
- Catálogo versionado de eventos y propiedades tipadas.
- Políticas de finalidad/consentimiento y preferencias por jugador.
- Sesiones analíticas con identificadores pseudónimos.
- Ingestión por lotes idempotentes y eventos individuales.
- Métricas diarias agregadas y versionadas.
- Definiciones, pasos y ejecuciones de embudos.
- Definiciones y membresías temporales de cohortes.
- Controles de calidad y políticas de retención.

## Métricas que podrá soportar
DAU/WAU/MAU, duración de sesión, retención D1/D7/D30, progresión, adopción de recetas, uso de funciones y participación social. Cada indicador debe declarar población elegible, denominador, ventana, zona horaria y versión de cálculo. La inactividad no demuestra abandono definitivo; solo permite estimar un indicador proxy.

## Eventos de ejemplo
`session_started`, `session_ended`, `restaurant_opened`, `recipe_learned`, `recipe_served`, `item_placed`, `restaurant_visited`. Son ejemplos de diseño, no un catálogo histórico confirmado. Deben validarse contra la implementación y cada build.

## Privacidad y autoridad
- Usar claves pseudónimas; mantener cualquier correspondencia de identidad fuera del almacén analítico.
- No almacenar chats, contraseñas, tokens, datos de pago, datos de contacto ni ubicación precisa.
- Aplicar minimización, finalidad, retención limitada, retiro, eliminación y anonimización tras revisión legal aplicable.
- Los eventos del cliente son señales de comportamiento; economía, recompensas y progresión se contrastan con comandos y ledgers del servidor.
- Evitar dimensiones de cardinalidad ilimitada e identificadores de jugadores como etiquetas métricas.
- Reutilizar feature flags del bloque 22 para experimentos futuros; no inventar experimentos ni asignaciones.

## Dependencias y límites
Reutiliza `players`, `player_client_sessions`, `client_build_registrations` y `game_versions`. No duplica observabilidad del bloque 19, simulación del bloque 10 ni recibos/ledgers existentes.

Este modelo es una propuesta moderna de reconstrucción, no evidencia de que Playfish utilizara estas tablas o políticas. No hay collector, almacén analítico, dashboard ni jobs operativos implementados. El SQL es un artefacto documental y todavía no está validado en PostgreSQL.
