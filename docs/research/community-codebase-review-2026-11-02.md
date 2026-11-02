# Revisión de repositorios comunitarios — 2026-11-02

## Objetivo

Evaluar repositorios públicos relacionados con Restaurant City para identificar material técnico reutilizable como referencia de investigación, sin confundir una recreación comunitaria con el cliente, los assets o el backend originales de Playfish.

## 1. Cliente ActionScript 3

Repositorio: https://github.com/Dippys/Restaurant-City-client

Según su README, el proyecto contiene una decompilación reconstruible del archivo `game.swf` de Restaurant City versión `0.9.143a`, con aproximadamente 799 archivos fuente ActionScript 3. La clase documental indicada es `com.playfish.games.cooking.Engine`. El README describe el SWF como un cliente principalmente de código: los gráficos, sonidos y modelos 3D se cargaban desde SWF de recursos separados, entre ellos `game_asset.swf`, `indoor_asset.swf`, `avatar_asset.swf` y `sound_asset.swf`.

El README informa que el proyecto puede recompilarse con Apache Flex SDK y Java, y que la recompilación reportada no es idéntica byte por byte al SWF original. También advierte que ejecutar el cliente aislado no basta: necesita los SWF de recursos y un backend que responda.

**Uso para nuestra investigación:** referencia de estructura AS3, nombres de clases, lógica del cliente, flujo de juego y protocolo esperado. No asumir que los assets están incluidos ni que cada parche comunitario representa el comportamiento original.

## 2. Backend comunitario Restaurant City Reborn

Repositorio: https://github.com/Dippys/Restaurant-City-Server

Según su README, este servidor fue creado para ejecutar el cliente de Restaurant City Reborn en navegador mediante Ruffle. Describe:
- Servicio de SWF, XML y archivos BIN desde el propio repositorio.
- Decodificación y respuesta a llamadas RPC binarias del cliente.
- Persistencia de perfiles, inventario, jardín, economía y correo.
- Node.js + TypeScript, Prisma, SQLite para desarrollo y PostgreSQL en producción.
- Una capa web de cuentas, administración y herramientas de operación.

El README señala expresamente que los SWF servidos son versiones reconstruidas/procesadas y que el servidor es un backend para Restaurant City Reborn. Por tanto, **no es evidencia de que se haya recuperado el backend original de Playfish**. Sus reglas de economía, persistencia, seguridad, moderación, cuentas y parches deben tratarse como decisiones de la recreación salvo que se corroboren independientemente con el cliente original, documentación histórica o evidencia archivística.

## 3. Distinciones obligatorias

| Elemento | Qué puede aportar | Qué no demuestra |
|---|---|---|
| Cliente 0.9.143a decompilado | Código AS3 y estructura del cliente de esa versión | Assets completos, backend original o todas las versiones 2009–2012 |
| Servidor Reborn | Ejemplo de backend compatible y protocolo RPC implementado | Que el backend sea el original de Playfish |
| Assets servidos por Reborn | Referencia potencial para inventariar nombres y dependencias | Procedencia original, integridad histórica o autorización para redistribuir |
| Parches Reborn | Cambios necesarios para esa recreación | Comportamiento original de Playfish |

## 4. Próximas tareas técnicas

1. Obtener un inventario de archivos y commits de ambos repositorios; registrar fecha, hash y licencia declarada cuando esté disponible.
2. Analizar el cliente AS3 por módulos: arranque, carga de assets, RPC, mundo/isométrica, recetas, ingredientes, empleados, economía, visitas y eventos.
3. Comparar las implementaciones RPC del servidor Reborn con las llamadas y estructuras esperadas por el cliente 0.9.143a.
4. Marcar cada hallazgo como **evidencia directa del cliente**, **implementación comunitaria**, **fuente histórica externa** o **hipótesis pendiente**.
5. No copiar ni publicar SWF, imágenes, sonidos u otros recursos protegidos en nuestro repositorio sin confirmar procedencia, licencia y autorización. Registrar referencias y hashes solo cuando sea legítimo y verificable.
6. Mantener un inventario independiente de builds tardías (2.20–2.31.2) y no extrapolar datos de 0.9.143a a todo el período 2009–2012.

## Fuentes

- Cliente decompilado: https://github.com/Dippys/Restaurant-City-client
- README del cliente: https://github.com/Dippys/Restaurant-City-client/blob/main/README.md
- Servidor comunitario: https://github.com/Dippys/Restaurant-City-Server
- README del servidor: https://github.com/Dippys/Restaurant-City-Server/blob/main/README.md
- Preservación comunitaria: https://rc-reborn.uk/preserve

## Estado de verificación

Esta nota resume las declaraciones de los README consultados el 2026-11-02. No equivale a una auditoría completa del código fuente, de los archivos binarios, de la historia de commits ni de las licencias. Los detalles internos deberán verificarse mediante inspección de archivos concretos antes de usarlos como especificación.
