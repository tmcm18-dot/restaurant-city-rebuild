# Restaurant City: arquitectura técnica y motor gráfico

**Estado:** investigación técnica con evidencia mixta  
**Fecha de revisión:** 2026-11-02  
**Ámbito:** distinguir la plataforma general de Playfish de los detalles demostrados específicamente para Restaurant City.

## Resumen

La evidencia pública permite sostener que Playfish utilizaba clientes Flash, backend Java organizado como una arquitectura orientada a servicios, servidores Jetty sin estado, balanceo HAProxy y MySQL particionado con almacenamiento BLOB. La infraestructura general de Playfish incluía AWS (EC2, S3, CloudFront, Hadoop/EMR, Hive y algunos componentes SQS/SimpleDB). Esta descripción procede de una entrevista técnica a responsables de ingeniería de Playfish publicada por High Scalability en 2009.

No debe asumirse que cada detalle de esa plataforma se aplicó idénticamente a cada juego o a todas las versiones de Restaurant City. La evidencia específica de Restaurant City confirma un cliente SWF ActionScript 3 para la versión beta 0.9.143a y una estructura de assets SWF separados; la decompilación incluye una biblioteca Away3D y bindings de Facebook Connect. Esto demuestra su presencia en esa build, no necesariamente en todos los builds posteriores.

## 1. Arquitectura general de Playfish

La entrevista técnica de Playfish describe el siguiente patrón:

- Clientes de juego Flash.
- Peticiones mediante una API de servicios hacia balanceadores HAProxy.
- Servidores de aplicación Jetty ejecutando backend Java.
- Arquitectura orientada a servicios (SOA).
- Servidores de aplicación sin estado.
- MySQL particionado (sharding), utilizado como almacenamiento de BLOBs.
- Transporte interno de servicios YAMI4.
- Infraestructura AWS que incluía EC2, CloudFront, S3, Hadoop/Elastic MapReduce, Hive y algunos usos de SQS y SimpleDB.
- Cambios enviados al servidor de forma asíncrona; el cliente propone una acción y el servidor comprueba su validez.

**Límite de atribución:** esta fuente describe la plataforma de Playfish en general. No es un diagrama de despliegue de Restaurant City ni prueba que todas las tecnologías enumeradas estuvieran conectadas a cada componente del juego.

### Flujo lógico documentado a nivel de plataforma

`Cliente Flash → HAProxy → Jetty/Java → MySQL shardeado`

S3 y CloudFront se citan como parte de la infraestructura de distribución/hosting de Playfish. No se ha localizado todavía un manifiesto de despliegue específico de Restaurant City.

## 2. Cliente y motor gráfico

### Evidencia específica de una build

El repositorio comunitario `Dippys/Restaurant-City-client` documenta una recuperación/decompilación de `game.swf`, identificada como Restaurant City `0.9.143a`:

- Código ActionScript 3 decompilado.
- Aproximadamente 799 archivos `.as`.
- Clase principal referida como `com.playfish.games.cooking.Engine`.
- Código de Away3D incluido en el árbol de fuentes.
- Bindings de Facebook Connect incluidos.
- El SWF principal contiene bytecode y enlaces de clase; los gráficos, sonidos y modelos se distribuían en SWF de assets separados, por ejemplo `game_asset.swf`, `indoor_asset.swf`, `avatar_asset.swf` y `sound_asset.swf`.

Esto constituye evidencia fuerte para esa build temprana. La preservación de versiones tardías sigue incompleta, por lo que no se puede afirmar que la build final de 2012 mantuviera exactamente la misma versión del motor o la misma organización interna.

### Away3D: conclusión acotada

Away3D está presente en el código decompilado de la build 0.9.143a. Es correcto documentarlo como tecnología observada en esa versión recuperada. No se debe convertir esa observación en una afirmación universal sobre todas las versiones del juego sin comparar otros SWF.

## 3. Backend, datos y escalabilidad

La entrevista de Playfish respalda Java, Jetty, SOA, HAProxy, MySQL shardeado, BLOBs y YAMI4 para la plataforma de la compañía.

La entrevista describe MySQL como una base de datos shardeada de tipo clave-valor para almacenar BLOBs, con usuarios distribuidos entre clusters y réplicas. También describe una evolución desde una arquitectura con un maestro y numerosas réplicas de lectura hacia varios maestros y réplicas, motivada por el perfil intensivo en escrituras.

### Tecnologías no confirmadas para Restaurant City

No se debe presentar como hecho el uso específico de los siguientes componentes en Restaurant City:

- Redis o Memcached.
- RabbitMQ.
- JSON como formato interno del BLOB.
- Un registro único por usuario con exactamente los campos `userId` y `blobData`.
- Una topología exacta de microservicios por dominio de juego.
- Un protocolo REST/HTTPS concreto para cada operación.

La fuente de Playfish menciona BLOBs, YAMI4 y algunos servicios AWS; no respalda por sí sola la lista anterior. Se dejan como preguntas abiertas hasta encontrar evidencia directa.

## 4. Sincronización y simulación

La entrevista de Playfish sí respalda un modelo de acciones enviadas asíncronamente: el cliente puede determinar la acción propuesta y el servidor la valida. Esto no demuestra que toda la simulación económica o de clientes de Restaurant City se ejecutara íntegramente en el cliente, ni que el juego implementara una simulación offline de esa forma en todas las versiones.

La experiencia observable de Restaurant City incluía restaurantes que podían permanecer abiertos durante un número limitado de horas y generar monedas durante ese período. Una guía contemporánea describe esa mecánica; su implementación interna exacta sigue sin estar demostrada.

Para la reconstrucción se recomienda:
- calcular tiempos y recompensas en servidor;
- usar el cliente para animaciones y predicción visual;
- guardar timestamps de inicio y fin de tareas;
- validar límites, inventarios, costes y recompensas en servidor;
- hacer la resolución de tareas idempotente para evitar cobros o premios duplicados.

## 5. Integración con Facebook y moneda virtual

La decompilación de la build 0.9.143a incluye bindings de Facebook Connect, lo que confirma integración técnica en esa versión. La documentación disponible no basta para afirmar qué flujo OAuth, permisos, endpoints o versión de Graph API se usó en cada etapa.

Un anuncio oficial de Playfish publicado el 19 de abril de 2011 informa la transición desde Playfish Cash hacia monedas específicas por juego, utilizando Facebook Credits como plataforma de compra. Restaurant City adoptó Cooking Cash.

Por lo tanto:
- La transición Playfish Cash → Cooking Cash está documentada.
- Facebook Credits como plataforma de compra está documentado en el anuncio.
- Los detalles exactos de OAuth, signed_request, endpoints de invitaciones, publicaciones en el muro y permisos deben verificarse por versión.
- No se debe afirmar que las microtransacciones fueran la única o principal fuente de ingresos sin una fuente financiera directa.
- La afirmación de que no existían anuncios dentro del juego queda pendiente de evidencia.

## 6. Persistencia: modelo lógico para la reconstrucción

El esquema de entidades Jugador, Restaurante, Empleado, Mueble, Ingrediente, Receta y Transacción es una propuesta conceptual útil. No debe confundirse con el esquema físico original.

La entrevista de Playfish respalda el uso de BLOBs en MySQL a nivel de plataforma, pero no publica el esquema completo de Restaurant City ni la estructura JSON interna de sus datos.

Para el proyecto nuevo se propone conservar un modelo híbrido:
- tablas relacionales para economía, inventario, recetas, transacciones y auditoría;
- JSONB para atributos variables de decoración, estado visual y extensiones versionadas;
- historial de eventos para cambios económicos y operaciones críticas;
- snapshots periódicos para restaurar el estado del restaurante.

## 7. Stack moderno: propuesta independiente

Esta tabla es una recomendación de ingeniería para una reconstrucción nueva, no una descripción de la tecnología histórica.

| Capa | Opción inicial | Motivo |
|---|---|---|
| Cliente | TypeScript + Phaser o PixiJS | Juego web 2D/2.5D y escenas isométricas |
| Render 3D opcional | Three.js | Solo si el prototipo necesita geometría 3D real |
| Backend | Node.js + TypeScript | Reutilización del lenguaje y APIs asíncronas |
| Persistencia | PostgreSQL + JSONB | Transacciones y datos estructurados/variables |
| Cache opcional | Redis | Incorporar solo si mediciones lo justifican |
| Tiempo real | WebSocket opcional | No necesario para el loop principal asíncrono |
| Hosting | Vercel/servicio de aplicaciones + PostgreSQL gestionado | Prototipo con operación reducida |
| Assets | almacenamiento de objetos + CDN | Distribución eficiente de recursos propios |

### Decisión del motor gráfico

No elegir Unity, Godot, Phaser, PixiJS o Three.js solo por similitud nominal con el stack histórico. Primero construir una escena de prueba con:
- grilla isométrica;
- colocación y rotación de muebles;
- capas y orden de profundidad;
- personajes caminando con pathfinding;
- animaciones en sprites;
- zoom, cámara y selección;
- rendimiento con una cantidad representativa de objetos.

Comparar Phaser y PixiJS para 2D/2.5D; evaluar Three.js o Godot si la evidencia visual exige geometría 3D real. Away3D queda documentado como tecnología de una build histórica, no como elección para la reconstrucción.

## 8. Riesgos y cuestiones abiertas

1. Recuperar SWF y BIN de versiones tardías (especialmente 2.x, 2011–2012).
2. Comparar el cliente 0.9.143a con las versiones finales antes de atribuirles la misma arquitectura.
3. Encontrar documentación primaria sobre el despliegue específico de Restaurant City.
4. Determinar formatos y semántica de los BLOBs y archivos BIN.
5. Separar lógica ejecutada en cliente de validaciones del servidor.
6. Documentar cambios de integración con Facebook y pagos.
7. No redistribuir código o assets de terceros sin autorización.

## 9. Fuentes

1. High Scalability, “Playfish's Social Gaming Architecture - 50 Million Monthly Users and Growing” (entrevista a Jodi Moran y Martin Frost, 2009):  
   https://highscalability.com/playfishs-social-gaming-architecture-50-million-monthly-user/  
   **Uso:** arquitectura general de Playfish: Flash, Java, Jetty, HAProxy, AWS, MySQL shardeado/BLOB, YAMI4 y operaciones asíncronas.

2. Dippys, “Restaurant City game.swf — decompiled, rebuildable source”:  
   https://github.com/Dippys/Restaurant-City-client  
   **Uso:** evidencia directa de la build 0.9.143a, ActionScript 3, Away3D, Facebook Connect y SWF separados.

3. Restaurant City Reborn, “Help Preserve Restaurant City”:  
   https://rc-reborn.uk/preserve  
   **Uso:** nombres de SWF, ruta versionada conocida y estado de la búsqueda de builds tardías.

4. Playfish / Restaurant City Blog, “Playfish launches game-specific currency!” (19 de abril de 2011):  
   https://officialrestaurantcity.wordpress.com/tag/playfish-cash/  
   **Uso:** transición de Playfish Cash a moneda específica de cada juego y adopción de Facebook Credits.

5. EA, “EA’s Playfish and Chef Jamie Oliver Cook Up an Online Feast in Restaurant City Social Game” (19 de mayo de 2011):  
   https://news.ea.com/press-releases/press-releases-details/2011/EAs-Playfish-and-Chef-Jamie-Oliver-Cook-Up-an-Online-Feast-in-Restaurant-City-Social-Game/default.aspx  
   **Uso:** descripción oficial de Restaurant City, su carácter social y sus funciones de restaurante, menú y empleados.

6. MeriStation, “Videojuegos Facebook” (26 de julio de 2011):  
   https://as.com/meristation/2011/07/26/reportajes/1311660000_037961.html  
   **Uso:** observación contemporánea de apertura por horas, ganancias, recetas, ingredientes y progresión. Fuente secundaria.

## Conclusión

La arquitectura de plataforma de Playfish está razonablemente documentada por una entrevista técnica. La build 0.9.143a demuestra el uso de ActionScript 3, Away3D y bindings de Facebook Connect en el cliente recuperado. No existe todavía evidencia suficiente para atribuir todos los detalles de infraestructura descritos aquí a cada versión de Restaurant City. La reconstrucción debe basarse en comportamientos verificables y en una arquitectura nueva, segura y mantenible.
