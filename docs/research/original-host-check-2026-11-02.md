# Verificación del servidor original de assets (0.9.143a)

**Fecha de comprobación:** 2026-11-02  
**Estado:** servidor original no accesible desde la prueba realizada; no se confirmó disponibilidad de los SWF.

## Resultado de las pruebas locales

Se consultó el host `static.playfish.com` desde PowerShell.

- `Resolve-DnsName static.playfish.com` resolvió el nombre como CNAME hacia `parked.ea.com`, con dirección IPv4 `159.153.113.136`.
- `Test-NetConnection static.playfish.com -Port 80`: `TcpTestSucceeded = False`.
- `Test-NetConnection static.playfish.com -Port 443`: `TcpTestSucceeded = False`.
- Una solicitud HTTP HEAD a `http://static.playfish.com/game/cooking/swf/0.9.143a/game.swf` terminó por tiempo de espera.
- Las solicitudes HEAD HTTPS previas tampoco permitieron verificar los archivos.

## Interpretación

La resolución DNS hacia `parked.ea.com` y la falta de conexión TCP en los puertos 80 y 443 son consistentes con que el host histórico ya no esté sirviendo el contenido en esa dirección. No constituyen una respuesta HTTP 404 y no demuestran por sí solas que cada archivo haya sido eliminado. Tampoco permiten descartar un bloqueo de red intermedio, aunque la respuesta DNS de estacionamiento hace más probable que la ruta original esté retirada.

**Conclusión operativa:** suspender nuevos intentos repetidos contra el host original. No registrar los SWF como recuperados ni como inexistentes; su disponibilidad queda **sin verificar / host original no accesible**.

## Archivos buscados

Ruta histórica documentada:

`http://static.playfish.com/game/cooking/swf/0.9.143a/`

Nombres identificados por la comunidad:

- `game.swf`
- `game_asset.swf`
- `avatar_asset.swf`
- `indoor_asset.swf`
- `outdoor_asset.swf`
- `ingredient_asset.swf`
- `perk_asset.swf`
- `sound_asset.swf`
- `preloader.swf`
- `preloader_asset.swf`

## Siguiente vía de recuperación

1. Revisar copias locales y cachés de Flash/Flashpoint en otros discos, perfiles y respaldos.
2. Consultar a la comunidad de preservación Restaurant City Reborn, que mantiene una convocatoria para localizar archivos y versiones posteriores.
3. Examinar repositorios comunitarios de cliente/servidor para determinar qué archivos están realmente disponibles y cuáles siguen faltando.
4. Registrar versión, procedencia, tamaño y SHA-256 de cada archivo recuperado. Mantener los binarios originales fuera del repositorio público hasta aclarar derechos y permisos.

## Fuentes

- Restaurant City Reborn, convocatoria de preservación y lista de SWF: https://rc-reborn.uk/preserve
- Dippys, repositorio de cliente de Restaurant City 0.9.143a; su README indica que los gráficos, sonidos y modelos se cargan desde SWF de assets separados: https://github.com/Dippys/Restaurant-City-client
- Publicación comunitaria que identifica la ruta versionada y los nombres de los archivos: https://www.reddit.com/r/RestaurantCity/comments/1n73lwg/need_help_archiving_restaurant_city_made_by/

## Nivel de confianza

- **Alto:** las pruebas aportadas por el usuario muestran resolución a `parked.ea.com` y fallo de conexión TCP en los puertos 80 y 443 en el momento de la comprobación.
- **Medio:** el host histórico ya no sirve los SWF en esa ruta; es una interpretación consistente con los resultados, no una prueba de eliminación individual de los archivos.
