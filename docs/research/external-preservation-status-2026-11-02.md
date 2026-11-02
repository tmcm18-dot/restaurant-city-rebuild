# Estado de recuperación externa de SWF y assets

**Fecha:** 2026-11-02  
**Proyecto:** Restaurant City (Playfish/EA), reconstrucción e investigación histórica.

## Resultado de la búsqueda local

No se encontraron archivos `.swf` en las carpetas de usuario examinadas ni instalaciones de Flashpoint en las rutas habituales. Las carpetas encontradas (`Documents\My Games\Overcrowd` y `AppData\Local\GameAnalytics`) no aportaron evidencia de archivos de Restaurant City. El único volumen de sistema detectado fue C:.

## Fuentes de preservación verificadas

### 1. Restaurant City Reborn — convocatoria de preservación

URL: https://rc-reborn.uk/preserve

La página confirma:
- La ruta versionada histórica conocida: `static.playfish.com/game/cooking/swf/0.9.143a/`.
- Nombres de SWF buscados: `game`, `game_asset`, `avatar_asset`, `indoor_asset`, `outdoor_asset`, `ingredient_asset`, `perk_asset`, `sound_asset`, `preloader`, `preloader_asset`.
- La comunidad ya recuperó una beta temprana desde una computadora antigua.
- La prioridad de la convocatoria es hallar una build más completa y tardía, incluyendo sus gráficos y assets.
- La página recomienda contactar a la comunidad antes de intentar recuperar cachés si no se sabe cómo hacerlo.

### 2. Repositorio comunitario de cliente decompilado

URL: https://github.com/Dippys/Restaurant-City-client

El README describe el código ActionScript 3 decompilado de `game.swf` versión `0.9.143a`, con aproximadamente 799 archivos AS. También aclara que los gráficos, sonidos y modelos 3D estaban en SWF separados. El repositorio es una fuente de código y análisis del cliente; no debe confundirse con una colección completa de los SWF de assets ni con las versiones finales de 2011–2012.

### 3. Convocatoria específica para builds tardías

URL: https://www.elitepvpers.com/forum/facebook/5378606-looking-original-restaurant-city-swf-files-2-21-2-31-2-preservation.html

Publicación de septiembre de 2026 que solicita archivos originales de versiones aproximadas 2.20–2.31.2 (principios de 2012), incluidos SWF, cachés de navegador, capturas Fiddler `.saz` y archivos BIN (`restaurant.bin`, `front.bin`, `recipe.bin`, `avatar.bin`, `quiz.bin`). La publicación es una convocatoria comunitaria, no evidencia de que esos archivos ya estén recuperados.

### 4. Hilo comunitario de preservación

URL: https://www.reddit.com/r/RestaurantCity/comments/1n73lwg/need_help_archiving_restaurant_city_made_by/

La publicación de septiembre de 2025 explica cómo distinguir la beta temprana de versiones posteriores: fondos día/noche, apertura del restaurante por una cantidad de horas y decoraciones tardías como bowling alley y airport lane. También identifica la ruta y los nombres de SWF de la beta.

## Estado de cada objetivo

| Objetivo | Estado |
|---|---|
| Código AS3 decompilado de `game.swf` 0.9.143a | Referencia comunitaria disponible en GitHub |
| `game.swf` 0.9.143a | Build temprana referenciada por la comunidad; no descargada en este proyecto |
| Assets SWF de 0.9.143a | No recuperados localmente; disponibilidad por el host original sin verificar |
| Builds tardías 2.20–2.31.2 | Búsqueda comunitaria activa; no se verificó una copia completa |
| Archivos BIN de datos | Solicitados por la comunidad; no recuperados en este proyecto |

## Siguiente plan de trabajo

1. No insistir en el host histórico: DNS resuelve a `parked.ea.com` y las pruebas locales no lograron establecer conexión TCP a 80/443. Esto indica que el host no está sirviendo actualmente la ruta desde la conexión probada, pero no demuestra la eliminación de cada objeto.
2. Contactar o consultar la comunidad Restaurant City Reborn antes de intentar extraer cachés.
3. Revisar los repositorios comunitarios relacionados, separando claramente código decompilado, SWF de assets y datos BIN.
4. Priorizar la búsqueda de versiones tardías 2.20–2.31.2; no tratar la beta 0.9.143a como representación completa de 2009–2012.
5. Para cualquier archivo recuperado, registrar URL/procedencia, versión, fecha, tamaño, SHA-256 y relación con otros archivos. No subir binarios protegidos al repositorio sin aclarar permisos.

## Precauciones

- No publicar cachés completos ni capturas Fiddler sin revisar: pueden contener cookies, tokens, identificadores o datos privados.
- Compartir únicamente los archivos del juego identificados y tras revisar sus metadatos.
- No presentar convocatorias o referencias comunitarias como prueba de que los archivos ya están disponibles.
