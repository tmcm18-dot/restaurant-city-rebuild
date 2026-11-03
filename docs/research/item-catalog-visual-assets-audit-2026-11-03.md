# Auditoría del catálogo histórico de objetos y recompensas (2026-11-03)

## Alcance

Primera extracción estructurada de objetos identificables en publicaciones del blog oficial Playfish/Restaurant City. Se priorizaron posts que describen explícitamente funciones, recompensas, coleccionables y artículos de tienda entre noviembre de 2009 y diciembre de 2011. No se pretende representar todos los objetos de todas las semanas.

Archivo: `database/items/item_catalog_historical.csv`.

## Resultado de esta pasada

- 62 filas de catálogo (incluye un registro de referencia de cobertura, no un objeto individual; excluirlo de conteos de objetos).
- Fuentes: publicaciones oficiales Playfish enlazadas fila por fila.
- Clases separadas: decorativo, funcional, estación funcional, recompensa funcional, coleccionable y decoración funcional.
- Se registraron explícitamente efectos cuantificados cuando el post los declara: velocidad de cocina/servicio, paciencia, popularidad máxima, monedas por intervalo y duración/velocidad de baños.
- Se distinguió disponibilidad en tienda, regalo gratuito, recompensa automática y desbloqueo por dominar recetas.
- No se descargaron ni copiaron imágenes protegidas. El CSV conserva URL de fuente y nombres textuales; no incluye binarios de imágenes ni hashes de assets.

## Hallazgos relevantes

1. Los objetos con apariencia decorativa pueden tener efectos sistémicos: Eiffel Tower y Onyx Obelisk afectan popularidad máxima; Post Impressionist Painting y Sphinx aumentan paciencia; árboles y objetos ambientales tienen efectos descritos en sus posts.
2. Las estaciones no deben modelarse como decoración genérica: Coffee Bar combina cocina y dispensación de bebidas; Lounge Bar requiere expediente funcional propio.
3. Los objetos de recompensa tienen procedencia distinta de los artículos comprados: Sunny Kitchen Stove, Skeletal Reindeer y Trick or Treat Monster House.
4. Los objetos de arcade pueden generar ingreso temporizado (Blue Retro Arcade Machine, Air Hockey, Ping Pong Table, Trick or Treat Monster House), pero no debe extrapolarse a todos los arcades.
5. Los nombres visibles en imágenes no bastan para establecer función, ubicación o disponibilidad. Los casos parciales se marcan explícitamente.

## Límites y pendientes

- El blog oficial publica catálogos en imágenes que no se han transcrito completamente. Los nombres/categorías de varias imágenes y los assets originales no están disponibles en el texto recuperado.
- No se recuperó el SWF de objetos, archivos BIN, sprite sheets ni inventario interno de IDs.
- Las imágenes del post de despedida de mayo de 2012 (recetas, collectible, vintage items, decorations y equipo RC) no tienen OCR/transcripción textual completa; se conserva como pendiente.
- Hay fechas de lanzamiento sin fecha final: no inferir duración de tienda.
- Algunas publicaciones usan “$” para los ingresos de arcade; este registro mantiene notas de ambigüedad de etiqueta monetaria en vez de normalizar silenciosamente.
- No se consolidan re-ediciones/reissues con primera publicación sin prueba.
- No se declara completo el catálogo visual ni el catálogo de tienda 2009–2012.

## Fuentes oficiales revisadas

- https://officialrestaurantcity.wordpress.com/2009/12/01/let-the-festivities-begin/
- https://officialrestaurantcity.wordpress.com/2009/11/24/autumn-comes-to-restaurant-city/
- https://officialrestaurantcity.wordpress.com/2009/12/08/a-reindeers-favourite/
- https://officialrestaurantcity.wordpress.com/2010/03/23/lets-go-to-outer-space/
- https://officialrestaurantcity.wordpress.com/2010/04/07/its-time-to-blossom/
- https://officialrestaurantcity.wordpress.com/2010/04/27/its-fiesta-time-in-rc/
- https://officialrestaurantcity.wordpress.com/2010/05/18/here-comes-the-bride/
- https://officialrestaurantcity.wordpress.com/2010/06/08/oh-the-possibilities/
- https://officialrestaurantcity.wordpress.com/2010/06/14/lounging-around/
- https://officialrestaurantcity.wordpress.com/2010/08/17/sporting-a-new-look/
- https://officialrestaurantcity.wordpress.com/2010/09/14/paris-love-lights-and-cafe/
- https://officialrestaurantcity.wordpress.com/2010/09/21/two-green-thumbs-up/
- https://officialrestaurantcity.wordpress.com/2010/10/27/whats-halloween-without-a-little-mystery/
- https://officialrestaurantcity.wordpress.com/2011/09/06/its-the-maggie-show/
- https://officialrestaurantcity.wordpress.com/2011/12/

## Estado

**PARCIAL — primera pasada de catálogo visual y objetos funcionales.** El ciclo no se cierra como catálogo exhaustivo: faltan imágenes de 2012, posts visuales de otros meses, nombres individuales de coleccionables, atributos de numerosos objetos y recuperación de assets originales.
