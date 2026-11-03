# Auditoría del catálogo histórico de objetos y recompensas (2026-11-03)

## Alcance y método

Primera extracción estructurada de objetos nombrados en publicaciones oficiales Playfish/Restaurant City. Se priorizaron publicaciones con descripciones textuales de función, disponibilidad, adquisición y recompensas, complementadas con catálogos de imagen cuyo texto alternativo/caption preserva nombres. Ventana de evidencia: noviembre de 2009–diciembre de 2011; se inspeccionaron además posts visuales de abril–mayo de 2012 para determinar recuperabilidad de imágenes.

Archivo: `database/items/item_catalog_historical.csv`.

## Resultado de esta pasada

- **219 filas de objetos**, 11 columnas.
- **0 filas mal formadas, 0 IDs vacíos, 0 IDs duplicados** en la validación local del contenido recuperado.
- Fuentes primarias: publicaciones del blog oficial Playfish/Restaurant City, URL por registro.
- Se distinguen objetos decorativos, funcionales, estaciones, coleccionables, regalos, recompensas de receta y objetos funcionales de ingreso temporizado.
- Se anotan efectos numéricos solo cuando la publicación los declara.
- Se separan adquisición por tienda, regalo, permiso de email, Mystery Box y recompensa automática.
- No se copiaron ni redistribuyeron imágenes protegidas. El CSV registra nombres y referencias; no incluye binarios, sprite sheets ni hashes de assets.

## Hallazgos consolidados

1. **Efectos funcionales explícitos:** velocidad de cocina/servicio, paciencia de clientes, popularidad máxima, duración/velocidad de baños, generación de huellas/efectos ambientales, transformación de basura y emisión de máscaras alienígenas.
2. **Ingresos temporizados:** Blue Retro Arcade Machine, Air Hockey, Ping Pong Table, Spooky Organ, Halloween Arcade Machine y Trick or Treat Monster House tienen tasas publicadas en sus posts. No se extrapolan a todos los arcades.
3. **Estaciones especializadas:** Coffee Bar combina cocina y dispensación de bebidas. Lounge Bar aparece como estación, pero su FAQ y sus efectos completos no están transcritos en esta pasada.
4. **Recompensas y coleccionables:** Trick or Treat Monster House se obtiene al completar tres series de seis figurines; las estufas de cada serie y la casa se añaden automáticamente y son gratuitas. Skeletal Reindeer se obtiene al dominar Frog's Breath; no se compra en tienda.
5. **Decoración con función o restricciones:** Eiffel Tower y Onyx Obelisk aumentan popularidad máxima; Post Impressionist Painting y Sphinx incrementan paciencia; Dark Magic Water Tile es decoración no transitable que permite crear manchas de agua sin bloquear el paso central.
6. **Re-ediciones:** las publicaciones de Wedding Week y Mystery Boxes vuelven a mostrar objetos anteriores. Se registran como reissue cuando el texto lo indica y no se afirma que sea la primera fecha de lanzamiento.

## Hallazgo importante: imágenes de 2012 no recuperables

La página oficial de despedida del 1 de mayo de 2012 conserva enlaces separados a cuatro láminas: Recipes, Collectible Item, Vintage Items y Decorations (incluye el equipo RC). La página de Trouble Makers del 19 de abril de 2012 conserva siete láminas: Recipes, Outdoor Items, Outfits, Collectible Item, Functional Items, Vintage Items, Guess the next theme y Decorational Items. Space Adventure (10 de abril) conserva seis láminas: Recipes, Outdoor Items, New Outfits, Vintage Items, Functional y Decorations. Easter (3 de abril) anuncia decoración y vintage items.

Se intentó abrir las imágenes enlazadas desde WordPress; los enlaces redirigen de `triciaplayfish.files.wordpress.com` a `triciaplayfish.wordpress.com/wp-content/uploads/` y el proveedor devuelve error 500/no accesible. Tampoco se pudo descargar una imagen de prueba mediante el entorno de trabajo. Por ello:
- las imágenes quedan registradas como evidencia visual existente pero no inspeccionable;
- no se inventan nombres de objetos, collectible, vintage items ni miembros del equipo a partir del título de la lámina;
- no se declara recuperado el contenido de esas láminas ni se adjuntan imágenes al repositorio.

Referencias de páginas oficiales:
- https://officialrestaurantcity.wordpress.com/2012/05/01/goodbye-party/
- https://officialrestaurantcity.wordpress.com/2012/04/19/trouble-makers/
- https://officialrestaurantcity.wordpress.com/2012/04/10/8433/
- https://officialrestaurantcity.wordpress.com/2012/04/03/happy-easter/

## Límites y pendientes

- No se cubrieron todos los posts visuales de todos los meses 2009–2012. Esta es una extracción selectiva, no una captura exhaustiva de cada tienda semanal.
- La mayor parte de los catálogos de imagen no está transcrita en HTML; captions/alt text faltan o solo indican la categoría de la lámina.
- No se recuperaron SWF, BIN, sprites, IDs internos, dimensiones, animaciones ni texturas.
- No se dispone de procedencia/hash de assets originales porque no se recuperaron archivos binarios.
- Algunos objetos se clasifican como funcionales porque el post los coloca en Functional tab, pero el efecto exacto no se describe; esos registros tienen evidencia parcial.
- Las publicaciones usan ocasionalmente el símbolo "$" para tasas de arcade. El CSV conserva una nota de ambigüedad de etiqueta monetaria; validar contra capturas de UI antes de fijar el tipo de moneda.
- Fechas sin plazo explícito permanecen como fecha de publicación o ventana aproximada; no se inventa fecha final.
- No se declara completo el catálogo visual, la tienda ni la colección de recompensas.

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
- https://officialrestaurantcity.wordpress.com/2012/05/01/goodbye-party/
- https://officialrestaurantcity.wordpress.com/2012/04/19/trouble-makers/
- https://officialrestaurantcity.wordpress.com/2012/04/10/space-adventure/
- https://officialrestaurantcity.wordpress.com/2012/04/03/happy-easter/

## Estado

**PARCIAL — extracción selectiva documentada.** Se cerró la primera pasada de posts seleccionados y se registraron explícitamente los límites de recuperación de imágenes de 2012. El ciclo general de catálogo visual no puede darse por terminado: faltan publicaciones semanales no transcritas, catálogos de imágenes inaccesibles, metadatos de assets y archivos originales.


## Ampliación de fuentes funcionales y recompensas (segunda pasada)

Se amplió el CSV hasta 146 registros con evidencia oficial adicional:

- Under The Sea (31 may. 2010): Oyster Farm (400 coins/4h), Pet Sea Horse, Seashell Drink Dispenser (+15%), Mini Rock Geyser, Fish Band, Seashell Sink/Toilet, Hermit Crab y elementos exteriores.
- Hollywood (29 jun. 2010): Red Marble Toilet (4x duración, 40% más rápido), DJ Arcade Machine (850 coins/4h), Celebration Fireworks Stand, Football Wall TV, Washington Monument (+1 popularidad, no acumulable), Outdoor Fireworks Stand, Bar Drink Mixer (+15% probabilidad de propina de +2 coins) y Bar Tap (+10% velocidad del bartender).
- Toyshop/Candy Factory (nov.–dic. 2010): Arcadion (1.000/4h), Cooktommus Prime Stove (+25%), Toil O Tron (+20%, doble duración), Vintage Rocket Ride (+1 popularidad), Run Out Arcade (1.800/4h), Candy Maker (1.800/4h), Super Sweet Candy Dispenser (+16%), Bubble Gum Stove (+4%) y Shrink Ray TV (2.000/6h; reduce tamaño de clientes).
- Valentine/Chinese New Year 2011: Kung Fu Master (100 coins/h), Exquisite Centerpiece Bridge (+3 popularidad máxima y clientes caminan sobre él), Frog Bridge (transforma clientes en ranas animadas), Sleeping Princess (dos estados por dominio de recetas).
- RC Noir, Haunted House, Spicy Quest y Luxury Mall 2011: Escalator (+20% velocidad de camareros), Vault Door, Safe Cracking Arcade, Detective Tommy (blanco y negro), Victorian Wall Clock (activa objetos click-to-animate), Tragic Rendezvous Gazebo, Haunted Gramophone, Weapon Merchant, Golden Cutlery Display y Kiddy Copter Arcade. Cuando la fuente no declara el efecto exacto, el registro permanece parcial.

Las publicaciones originales indican que algunos nombres y elementos podían cambiar antes de que el build se publicara. Los casos con esta advertencia se mantienen como nombres de publicación, no como certeza del nombre final en cliente.


## Tercera pasada: objetos de 2009–2011 y correcciones de clasificación

Se añadieron ocho objetos con funciones explícitas o parcialmente descritas: Crazy Planets Pinball (1 coin por uso), Deep Sea Arcade (1 coin por uso y minijuego), Mirror of Gluttony (1.500 coins/4h; se rompe cada 15 usos), Magic Broom (+1 janitor, solo basura, disponibilidad 48h), Magic Staircase (+1 popularidad máxima), Hamster Wheel Arcade (ingreso por uso sin tasa recuperada), Wurst and Sauerkraut Stall (850 coins/4h) y Frau Drink Dispenser (+5% velocidad de servicio de bebidas).

Se agregaron registros de Tuscany y Arabian Nights: Italian Brass Stove (+15%), Pot-Washer (limpia platos 10% más rápido), Fruit Press Dispenser (+12%), Meat/Fish Smoker (función exacta no cuantificada), Dazzling Oasis (+1 popularidad), Arabic Stove (+1%), Well Dispenser (+1%), animales/performers y decoraciones de tema. Se mantuvo como provisional el nombre Italian Chrome Stove porque procede de un comentario de usuario en el post, no del texto oficial del artículo.

**Corrección de clasificación:** el post oficial de Arabian Nights declara expresamente que Sands of Time y Clothes Line no son objetos funcionales. Se corrigió Sands of Time de functional a decoration y se mantuvo Clothes Line como decoration. El texto promocional sobre medir la velocidad del personal no se convirtió en una mecánica demostrada. Elephant y Camel se clasificaron como atracciones animales porque el post menciona ofrecer paseos a los clientes, sin atribuirles un efecto numérico.

Se consolidó Oyster Farm en un único registro: 400 coins cada 4 horas, fecha de lanzamiento 31 de mayo de 2010 y retiro de tienda el 13 de junio de 2010.


## Cuarta pasada: transcripción de catálogos decorativos oficiales (2026-11-03)

El CSV se amplió a **219 registros** incorporando nombres que el HTML/caption oficial conserva aunque la imagen no esté disponible: Garden Cafe (Glasshouse Roof/Tile/Doors/Windows, Provincial Cafe Sign, shrubs/trees, flower beds, Birdbath, Garden Gnome, Marble Garden Statue), Paris Bistro (Bistro Chalkboard/Clock, Impressionist Print, Flowered Trellis, Hanging Pans, Delicatessen Shelves, lamps, vases, Bistro Waiter) y Tuscany (Tuscany Cafe Entrance, Rustic Painted Sign, Farmer and Pig, Grape Trestles, Cow, chairs, tables, counters, shelves y pillar).

Estas filas documentan el nombre y la categoría/ubicación descrita por el post; no implican recuperación de textura, sprite, dimensiones o ID interno. La publicación oficial de Garden Cafe explica que los árboles ubicados alrededor del restaurante reducen las necesidades de aire acondicionado interior, pero esa observación no se convirtió en un efecto de objeto individual sin un vínculo inequívoco entre el texto y cada árbol.
