# Auditoría técnica del servidor comunitario Restaurant City — 2026-11-02

## Objetivo

Evaluar el repositorio público `Dippys/Restaurant-City-Server` como referencia para la reconstrucción de Restaurant City. Esta auditoría distingue el cliente Flash de su servidor comunitario moderno y no atribuye el trabajo comunitario a Playfish/EA.

## Repositorio examinado

- Proyecto: https://github.com/Dippys/Restaurant-City-Server
- Rama consultada: `main`
- Lenguaje principal: TypeScript
- Metadatos consultados: repositorio público, no archivado, actualizado el 2026-10-14, último push indicado el 2026-09-09.
- GitHub no informa una licencia en los metadatos del repositorio (`license: null`). Antes de copiar, adaptar o redistribuir código o recursos hay que aclarar los derechos y condiciones con sus responsables.

También se consultó el cliente relacionado:
- https://github.com/Dippys/Restaurant-City-client
- Cliente ActionScript 3 decompilado del `game.swf` versión `0.9.143a`.

## 1. Qué es y qué no es

El README del servidor lo define como un backend local/autónomo para Restaurant City Reborn. Su objetivo es permitir que el cliente `game.swf` funcione en un navegador moderno mediante Ruffle.

**No es el backend original de Playfish.** Es una implementación comunitaria que reproduce y responde a llamadas del cliente. Sus decisiones de implementación, correcciones, seguridad, sistemas sociales y reglas añadidas no deben tratarse como evidencia histórica de cómo funcionaban los servidores originales.

## 2. Arquitectura técnica observada

| Capa | Implementación documentada |
|---|---|
| Runtime | Node.js 20 o superior |
| Lenguaje | TypeScript |
| Servidor HTTP | módulo `http` nativo de Node.js |
| Persistencia | Prisma 7; SQLite en desarrollo y PostgreSQL en producción |
| Cliente Flash | SWF ActionScript 3 |
| Emulación Flash | Ruffle, con fork local fijado por el proyecto |
| Protocolo | RPC binario de Playfish |
| Recursos | SWF, XML y BIN servidos localmente |
| Operación | panel administrativo, registro de solicitudes y herramientas de mantenimiento |

El servidor declara resolver solicitudes en rutas como `/g/rpc/`, `/g/billing/` y `/g/fbfeed/`. El código `src/rpc/index.ts` analiza la solicitud, selecciona un responder por tipo de mensaje y arma la respuesta binaria. También contempla paquetes de solicitudes agrupadas con tipo 255.

## 3. Protocolo RPC: operaciones identificadas

El archivo `src/rpc/calls.ts` documenta los siguientes tipos de mensaje:

| Tipo | Nombre identificado |
|---:|---|
| 1 | init |
| 2 | getAllFriends |
| 3 | getUserProfile |
| 4 | getUsers |
| 5 | saveProfile |
| 17 | swapIngredient |
| 19 | sendMail |
| 20 | getMails |
| 25 | quizzReply |
| 32 | buyMystryBox |
| 34 | storeImage |
| 35 | rankRestaurant |
| 36 | firstTimeVisitFriend |
| 37 | getRandomStreetUsers |
| 38 | getGourmetStreetUsers |
| 39 | getHireCandidates |
| 40 | purchaseCoinsWithPfCash |
| 41 | purchaseCashItem |
| 42 | purchaseCashItemIngredients |
| 43 | waterFriendGarden |
| 44–45 | read/write bookmark count |
| 46 | sendNotification |
| 246–254 | economía, eventos, balance, hora, catálogo, token de tiempo y ping |
| 255 | batchOperation |

Esta tabla es una referencia del código comunitario inspeccionado. La semántica de cada llamada debe contrastarse con el cliente AS3 decompilado y, cuando sea posible, con capturas de tráfico o documentación histórica.

## 4. Mecánicas y datos que el servidor modela

El esquema Prisma y los módulos del servidor muestran entidades para:

- cuentas, sesiones y perfiles de jugadores;
- muebles colocados, inventario y pisos del restaurante;
- ingredientes y mercado de ingredientes;
- empleados y tareas;
- parcelas de jardín y tiempos de crecimiento/humedad;
- correo y regalos;
- visitas a amigos y créditos de visita;
- puntuaciones/ranking del restaurante;
- eventos de juego, notificaciones e imágenes;
- transacciones de moneda y tablas de economía.

El parser `src/rpc/save-profile-parser.ts` identifica acciones de guardado como mover muebles entre inventario y restaurante, comprar/vender objetos, actualizar empleados, contratar/despedir, bloquear ingredientes, agregar/mejorar recetas, comprar ingredientes, sembrar, regar y cosechar, abrir/borrar correo, guardar pisos y acreditar visitas.

El responder contiene constantes comunitarias explícitas, por ejemplo:
- tiempo máximo de trabajo de empleado: 4 horas;
- crecimiento de jardín: 48 horas;
- humedad máxima: 9 horas.

Estos valores son **valores implementados por el servidor comunitario**; deben cotejarse con el cliente y con evidencia histórica antes de adoptarlos como especificación del juego original.

## 5. Cliente y recursos gráficos

El README del cliente relacionado indica que:
- `game.swf` versión `0.9.143a` es un SWF de código ActionScript 3;
- la clase principal es `com.playfish.games.cooking.Engine`;
- el repositorio contiene aproximadamente 799 archivos AS3 decompilados;
- los gráficos, sonidos y modelos 3D se cargan desde SWF separados, entre ellos `game_asset.swf`, `indoor_asset.swf`, `avatar_asset.swf` y `sound_asset.swf`;
- recompilar `game.swf` por sí solo no incorpora esos recursos y tampoco aporta el backend.

El README del servidor afirma que sirve versiones reconstruidas/procesadas del cliente y de nueve SWF de recursos, además de archivos de datos BIN/XML. También afirma que conserva los originales de 2010 en un directorio de archivo de su entorno de trabajo. Esa afirmación del README no equivale a que hayamos verificado o descargado esos originales. No se ha hecho una auditoría binaria de esos archivos.

## 6. Qué podemos aprovechar para nuestro proyecto

1. **Mapa de llamadas RPC:** usar la lista de tipos como índice de investigación, no como especificación definitiva.
2. **Modelo de guardado:** estudiar el parser de cambios para comprender qué datos persiste el cliente.
3. **Modelo de dominio:** comparar entidades de perfil, muebles, inventario, ingredientes, empleados, jardín, pisos, correo y visitas con nuestro esquema SQL inicial.
4. **Separación cliente/servidor/recursos:** mantener claramente separadas las responsabilidades del motor visual, protocolo, persistencia y archivos multimedia.
5. **Pruebas de compatibilidad:** estudiar sus tests y mecanismos de validación como referencia para diseñar nuestras propias pruebas.

## 7. Qué no debemos hacer todavía

- No copiar el servidor completo a nuestro repositorio.
- No asumir que las mecánicas añadidas por RC Reborn pertenecían al juego original.
- No asumir que todo lo que el servidor sirve es un archivo original sin modificar.
- No subir SWF, imágenes, sonidos, modelos o BIN protegidos por derechos de autor sin verificar autorización/licencia.
- No elegir aún Node/TypeScript/Prisma como stack definitivo solo porque este proyecto los utiliza.
- No conectar nuestro cliente a ese servidor ni ejecutar paquetes descargados sin revisar procedencia, licencia y seguridad.

## 8. Próxima auditoría recomendada

La siguiente tarea técnica es una comparación cruzada de tres piezas:

1. `Restaurant-City-client/scripts/com/playfish/games/cooking` — comportamiento del cliente AS3.
2. `Restaurant-City-Server/src/rpc/calls.ts`, `codec.ts`, `responders.ts` y `save-profile-parser.ts` — protocolo y persistencia comunitarios.
3. Nuestro `database/schema/restaurant_city_schema.sql` — cobertura y brechas del modelo de datos propio.

Prioridad inicial: `saveProfile`, colocación/movimiento de muebles, inventario, recetas/ingredientes, empleados y jardín. Para cada hallazgo, registrar archivo y clase de origen, versión, evidencia, nivel de confianza y si parece original o añadido por RC Reborn.

## Fuentes consultadas

- Servidor comunitario: https://github.com/Dippys/Restaurant-City-Server
- README del servidor: https://github.com/Dippys/Restaurant-City-Server/blob/main/README.md
- Tipos RPC: https://github.com/Dippys/Restaurant-City-Server/blob/main/src/rpc/calls.ts
- Codec RPC: https://github.com/Dippys/Restaurant-City-Server/blob/main/src/rpc/codec.ts
- Dispatch RPC: https://github.com/Dippys/Restaurant-City-Server/blob/main/src/rpc/index.ts
- Responders RPC: https://github.com/Dippys/Restaurant-City-Server/blob/main/src/rpc/responders.ts
- Parser de guardado: https://github.com/Dippys/Restaurant-City-Server/blob/main/src/rpc/save-profile-parser.ts
- Esquema de datos: https://github.com/Dippys/Restaurant-City-Server/blob/main/prisma/schema.prisma
- Cliente AS3 decompilado: https://github.com/Dippys/Restaurant-City-client
- README del cliente: https://github.com/Dippys/Restaurant-City-client/blob/main/README.md

---
**Estado de esta auditoría:** lectura documental y de código fuente remoto. No se clonó, compiló ni ejecutó el proyecto. No se descargaron ni verificaron los binarios de recursos. Fecha de consulta: 2026-11-02.
