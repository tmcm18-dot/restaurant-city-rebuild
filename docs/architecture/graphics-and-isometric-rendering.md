# Sistema gráfico y perspectiva isométrica — Restaurant City (2009–2012)

> Estado: investigación preliminar documentada. Esta nota separa evidencia específica del juego de patrones genéricos de desarrollo isométrico. No debe interpretarse como una especificación completa del motor original.

## Resumen ejecutivo

La evidencia disponible confirma que una build temprana identificada como **0.9.143a** fue decompilada como cliente **ActionScript 3** y que su código contiene referencias a **Away3D**. También se identificaron bibliotecas SWF separadas para distintos grupos de recursos gráficos. Esto demuestra que no es correcto describir sin matices todo el sistema como un tilemap 2D convencional: la build examinada tenía componentes asociados a tecnología 3D/2.5D.

Todavía no se ha demostrado, mediante inspección de código o datos originales, qué algoritmo exacto usaba Restaurant City para colocar muebles, ordenar profundidad, calcular rutas o reproducir animaciones. Las fórmulas y algoritmos incluidos abajo son modelos de trabajo para orientar la ingeniería inversa, no hechos confirmados del juego.

## 1. Evidencia directa y límites

| Tema | Evidencia disponible | Alcance | Confianza |
|---|---|---|---|
| Cliente | Proyecto comunitario decompilado identifica ActionScript 3 y cientos de archivos .as | Build 0.9.143a | Alta para esa build |
| Motor gráfico | El repositorio identifica referencias/clases de Away3D | Build 0.9.143a; no extrapolar a todas las versiones | Alta para presencia, media para papel exacto |
| Código de juego | Se identifica el paquete com.playfish.games.cooking.Engine | Build 0.9.143a | Alta |
| Recursos | Se mencionan SWF separados como game_asset.swf, indoor_asset.swf, avatar_asset.swf, sound_asset.swf y otros | Estructura documentada por el repositorio comunitario | Alta |
| Builds tardías | Restaurant City Reborn documenta preservación parcial y búsqueda de archivos tardíos | 2011–2012 incompleto | Media |
| Retícula, pivotes y footprint | No se ha inspeccionado aquí una implementación original verificable | Pendiente | No confirmada |
| Profundidad / sorting | No se ha confirmado el algoritmo exacto del juego | Pendiente | No confirmada |
| Pathfinding | No se ha confirmado A*, Dijkstra u otro algoritmo | Pendiente | No confirmada |
| Formato de animaciones | Los SWF permiten contener MovieClips, vectores y bitmaps; falta inventariar los símbolos reales | Pendiente de extracción | Parcial |

## 2. Construcción del escenario

La hipótesis de trabajo es que el restaurante se representa mediante una escena con coordenadas de mundo y una proyección oblicua/isométrica. Sin embargo, la presencia de Away3D en la build 0.9.143a obliga a comprobar si el escenario se construía con geometría 3D, planos texturados, sprites billboard, una combinación de estos recursos o una capa propia de abstracción.

No se debe fijar todavía un tamaño de tile (por ejemplo 64×32), dimensiones del restaurante ni una fórmula exacta como si fueran datos históricos. Esos valores deben extraerse de constantes, clases, recursos o capturas calibradas.

### Modelo matemático de referencia (no atribuido al original)

Para un prototipo 2D isométrico, una proyección habitual es:

- screenX = originX + (x - y) * tileWidth/2
- screenY = originY + (x + y) * tileHeight/2 - z * elevationScale

La fórmula inversa y los parámetros reales deben ajustarse con puntos conocidos de una captura y, preferentemente, con el código de la build preservada.

## 3. Posicionamiento de mesas, sillas, cocinas y decoraciones

La reconstrucción necesita descubrir, para cada objeto:

- identificador estable del objeto y versión;
- dimensiones visuales y posible huella lógica;
- punto de anclaje/pivote;
- orientación permitida;
- celdas o zonas ocupadas;
- reglas de colisión y adyacencia;
- requisitos de colocación (pared, suelo, cocina, exterior, etc.).

No hay evidencia suficiente para afirmar que todos los objetos ocupaban una celda, que no podían rotarse o que el anclaje siempre era la esquina inferior. Son preguntas de inspección para el código y los datos de catálogo.

## 4. Capas y profundidad

Un render isométrico puede combinar capas estructurales (suelo, paredes, interfaz) con ordenamiento dinámico de entidades. Una regla común para una grilla plana es ordenar por una función derivada de las coordenadas del mundo, pero los objetos grandes y las entidades que se cruzan requieren considerar su huella y punto de contacto, no solamente el centro del sprite.

**No confirmado:** que Restaurant City usara Painter's Algorithm con clave x+y+z, ni que toda la escena fuera una secuencia fija de capas.

Pruebas necesarias:
1. localizar clases de escena, contenedor, cámara y render;
2. buscar propiedades depth, z, sort, layer, renderOrder, pivot o equivalentes;
3. comparar dos personajes que se cruzan delante/detrás de una mesa;
4. comprobar si paredes y objetos se dividen en partes para permitir oclusión correcta.

## 5. Movimiento de clientes y empleados

No se ha encontrado evidencia suficiente para atribuir A* al juego. A* es solamente una alternativa habitual para navegación sobre grillas.

La inspección debe identificar:
- nodos y conexiones transitables;
- obstáculos estáticos y dinámicos;
- destinos asociados a mesas, cocina, caja y entrada;
- reglas de reserva de asiento/estación;
- movimiento interpolado entre posiciones;
- comportamiento cuando el camino queda bloqueado;
- diferencias entre cliente, camarero y cocinero.

Para el prototipo moderno se puede comparar A* sobre grilla con navegación por waypoints, pero la decisión debe esperar a conocer la estructura real del mapa y las interacciones.

## 6. Sprites, modelos y animaciones

La estructura de SWF separados sugiere una organización modular de recursos. El siguiente paso no es asumir spritesheets PNG: hay que inventariar los símbolos y tipos de recursos dentro de cada SWF.

Inventario propuesto por archivo:
- nombre del SWF y hash SHA-256;
- versión/ruta de origen y fecha de captura;
- símbolos exportables y nombres de clases vinculadas;
- bitmaps, vectores, MovieClips y sonidos;
- dimensiones, frame rate y número de fotogramas cuando corresponda;
- dependencias entre bibliotecas;
- estado de extracción y evidencia de procedencia.

Un SWF puede contener recursos vectoriales y/o rasterizados, así como clips temporizados. La existencia de un atlas PNG externo o de una estructura concreta de filas por dirección todavía no está confirmada.

## 7. Diferencias entre versiones

La build 0.9.143a es una referencia técnica concreta, pero no representa automáticamente el cliente final de 2011–2012. La preservación comunitaria informa recuperación parcial y búsqueda de archivos tardíos. Cada hallazgo debe registrar su versión y origen para evitar mezclar datos de builds diferentes.

## 8. Plan de ingeniería inversa

1. Obtener una copia verificable y legalmente utilizable de los SWF disponibles; conservar URL, versión, fecha y SHA-256.
2. Abrir game.swf y las bibliotecas de recursos con JPEXS/FFDec; exportar código y metadatos para análisis local, respetando derechos de terceros.
3. Buscar en ActionScript clases de escena, cámara, objetos colocables, colisión, navegación, profundidad y animación.
4. Examinar los SWF de assets y generar un catálogo de símbolos, dimensiones, pivotes y dependencias. No publicar ni redistribuir los binarios o assets protegidos.
5. Comparar capturas de distintas versiones con coordenadas y medidas reproducibles.
6. Implementar un prototipo técnico desacoplado del juego final: grilla/proyección configurable, colocación con footprint, oclusión, navegación y animación.
7. Elegir Phaser/PixiJS/Godot/Three.js solamente después de determinar si la escena original era predominantemente sprite 2D o geometría 3D.

## 9. Referencias

- Dippys, Restaurant-City-client (decompilación comunitaria de la build 0.9.143a): https://github.com/Dippys/Restaurant-City-client
- Restaurant City Reborn, preservación y búsqueda de builds/archivos: https://rc-reborn.uk/preserve
- Away3D (contexto técnico del framework; no prueba por sí solo cómo lo utilizó el juego): https://away3d.com/
- Game Development Stack Exchange, ordenamiento de sprites isométricos (referencia general, no evidencia del código original): https://gamedev.stackexchange.com/questions/8151/how-do-i-sort-isometric-sprites-into-the-correct-order
- Game Development Stack Exchange, conversión de coordenadas en mundos isométricos multinivel (referencia general): https://gamedev.stackexchange.com/questions/33075/a-multilevel-isometric-world

## Conclusión

La prioridad técnica es analizar los SWF y el ActionScript de 0.9.143a, no codificar todavía una grilla asumida. La evidencia confirma AS3, Away3D y bibliotecas de recursos separadas en esa build; las reglas exactas de escena, colocación, profundidad, navegación y animación siguen pendientes de demostración. Las versiones tardías deben estudiarse por separado.


---

# 10. Primera inspección del código decompilado (build 0.9.143a)

**Fuente analizada:** Dippys/Restaurant-City-client, revisión Git `598313ba6d09173aebec7b26d61557f83f1ee789`. El propio README del proyecto indica que se trata de ActionScript 3 recuperado con JPEXS/FFDec. También advierte que la fuente de la rama incorpora parches acotados de RC Reborn. Por lo tanto, la estructura de clases y las rutinas aquí observadas son evidencia útil, pero antes de atribuir cada modificación a Playfish hay que comparar los parches con la salida original decompilada.

## 10.1 Coordenadas y tamaño de la retícula — confirmado en código

En `WorldRestaurant.as` aparecen estos valores:

- `tileWidth = 80`
- `ratio = 2`
- `tileHeight = tileWidth / ratio = 40`
- `tileWidthHalf = 40`
- `tileHeightHalf = 20`
- `MAX_NUM_TILES_X = 20` (la constante aparece en la misma clase; verificar también el límite Y al documentar dimensiones completas).

La transformación de coordenadas de tile a pantalla está implementada así:

- `screenX = (tileX - tileY) * 40`
- `screenY = (tileX + tileY) * 20`

Por tanto, en esta build la celda proyectada tiene proporción 2:1 (80 × 40), no el ejemplo provisional 64 × 32 de la nota anterior. La conversión inversa codificada es:

- `tileX = (screenX + 2 * screenY) / 80`
- `tileY = (2 * screenY - screenX) / 40`

Estas funciones están implementadas en `WorldRestaurant.getScreenX/getScreenY/getTileIndexX/getTileIndexY`. La coordenada de pantalla no incluye origen de cámara; el desplazamiento del contenedor del restaurante se aplica por separado durante la inicialización/visualización.

## 10.2 Construcción y ocupación de objetos — confirmado en código

La clase `RoomItem` calcula inicialmente su tamaño lógico a partir de los bounds del MovieClip, usando medios tiles; luego permite que la configuración del objeto sobrescriba el tamaño con `sizeX` y `sizeY`. Conserva `numTilesX/numTilesY`, `fullGridSizeX/fullGridSizeY`, `itemHeight`, rotación y datos de subobjetos.

La creación de objetos contempla al menos dos estructuras:

1. **Subobjetos explícitos:** si el MovieClip contiene instancias `sub0`, `sub1`, etc., crea RoomItems hijos, calcula sus offsets de tile y guarda el conjunto en `subItems`.
2. **División automática:** para objetos con huella superior a 1×1, `RoomItem.createRoomItems` puede dividir el arte en piezas enmascaradas por fila o mitad, asignando offsets por tile.

Esto es evidencia directa de que el objeto lógico y su representación gráfica podían ser compuestos. No se debe asumir que un mueble grande se dibujaba como un único sprite indivisible.

La configuración de objetos también incluye posiciones y rotaciones de ejemplo en `DEFAULT_RESTAURANT_ITEMS` de `WorldRestaurant.as`, que constituye una fuente directa para estudiar colocación inicial.

## 10.3 Orden de profundidad — confirmado en código

La clase `BaseObject` mantiene una lista `newObjects` ordenada por `drawPriority`. Al insertar un objeto, busca el primer objeto con prioridad mayor y lo inserta antes; si no existe, lo agrega al final. Cuando cambia `drawPriority`, solicita al contenedor que vuelva a insertar el objeto.

En `WorldRestaurant` la prioridad base de una celda es:

- `tileIndex = tileY * MAX_NUM_TILES_X + tileX`
- `tileDrawPriority = tileIndex << 8` (equivalente a multiplicar el índice por 256).

Para subpiezas de un objeto compuesto se asigna:

- prioridad del padre + prioridad del tile offset + altura actual de la subpieza.

La clase también aplica reglas específicas para suelo, puertas y decoraciones de pared, por lo que el orden no es simplemente una única fórmula global para todo. Hay prioridades especiales para sombras, UI y elementos superpuestos.

**Conclusión técnica:** el cliente utiliza un sistema de orden de dibujo explícito basado en prioridad entera y orden de inserción dentro de contenedores Flash. La clave espacial deriva de un índice lineal de tile. No corresponde describirlo como un sorting genérico por coordenada Y sin matices.

## 10.4 Navegación — algoritmo A* confirmado

La clase `PathFinder.as` implementa una búsqueda A* sobre la grilla:

- lista abierta y lista cerrada;
- nodos con `g`, `fScore`, padre y coordenadas;
- coste recto 10;
- coste diagonal 14;
- heurística Manhattan: (|dx| + |dy|) × 10;
- explora vecinos en un entorno de 8 direcciones;
- valida los movimientos mediante `WorldRestaurant.isWalkableFrom`;
- impide ciertos cortes diagonales cuando las celdas ortogonales adyacentes no son transitables;
- permite un modo `stopNextToDestTile`, usado para alcanzar la posición delante de una silla y no necesariamente la celda ocupada por ella.

`WorldRestaurantPlay.getPathToCustomer` intenta primero llegar a la celda que queda frente a la silla del cliente; si no hay camino, vuelve a intentar con la propia celda de la silla. Esto confirma una navegación consciente de la orientación del mobiliario y de las posiciones de servicio.

## 10.5 Movimiento de actores — confirmado en código

`RestaurantActor` mantiene `tileX/tileY`, posición de pantalla, destino, velocidad X/Y y una ruta de nodos. Al recibir la ruta, convierte cada tile a pantalla y avanza por tramos; cada tick actualiza posición según velocidad y tiempo transcurrido. Al llegar al destino de un tramo, fija la coordenada exacta y pasa al siguiente nodo.

`Waitor` contiene estados diferenciados para ir a buscar pedidos, servir, volver, recoger platos vacíos y preparar bebidas. Registra sillas atendibles y cocinas/bebidas alcanzables. `ChefActor` queda asociado a una cocina concreta, ocupa la posición de trabajo determinada por la rotación de esa cocina y alterna animaciones idle/cooking.

## 10.6 Personajes 3D y animación — confirmado en código, con matiz

`Avatar3D` importa `away3d.animators.SkinAnimation`, utiliza un modelo `ObjectContainer3D`, actualiza la animación `default` por tiempo y define una tabla de animaciones con rangos de frames. Entre los estados codificados aparecen idle, walk, sit, eat, waiter walk/working, cooking, cleaning, cleaner walk/idle/repair y acciones de contratación.

La clase también usa `IsoCacher` y tablas de direcciones de caché (ocho direcciones en el caso general; algunas animaciones usan subconjuntos). Esto indica una estrategia híbrida: los personajes parten de modelos/animación 3D y se generan representaciones cacheadas para las direcciones isométricas. La clase `CachedAvatar3D` presenta un `Bitmap` como representación visual en el escenario. Esto es una evidencia mucho más específica que afirmar simplemente “Away3D”: el motor 3D se utiliza en el pipeline de avatares, mientras que la escena del restaurante usa contenedores Flash, objetos y prioridades de dibujo.

**No se ha demostrado todavía** que todos los muebles/decoraciones fueran modelos 3D. La documentación del proyecto dice que los assets están en SWFs separados, pero hace falta obtener y examinar esas bibliotecas para clasificar los recursos reales.

## 10.7 Mapa de clases confirmado

| Responsabilidad | Clase / archivo | Evidencia |
|---|---|---|
| Entrada principal del cliente | `Engine.as` | Document class; versión 0.9.143; escenario 760×600 a 25 FPS |
| Mundo y proyección isométrica | `WorldRestaurant.as` | dimensiones de tile, transformaciones, prioridades, walkability |
| Objetos colocables | `RoomItem.as` | huella, altura, rotación, subobjetos y máscaras |
| Contenedores y orden de dibujo | `BaseObject.as` | inserción y reordenamiento por drawPriority |
| Pathfinding | `PathFinder.as`, `PathFinderNode.as` | A* con costes y heurística |
| Movimiento base | `actors/RestaurantActor.as` | ruta por tiles, interpolación por velocidad |
| Clientes | `actors/Customer.as` | estados y animaciones de cliente |
| Camareros | `actors/Waitor.as` | servicio, rutas y sillas alcanzables |
| Cocineros | `actors/ChefActor.as` | estación de cocina y ciclo de preparación |
| Avatares 3D | `Avatar3D.as`, `CachedAvatar3D.as` | Away3D SkinAnimation, IsoCacher y bitmap cacheado |

## 11. Localización de los archivos SWF de recursos

La ruta versionada documentada por el proyecto de preservación es:

`http://static.playfish.com/game/cooking/swf/0.9.143a/`

Nombres de archivo a buscar:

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

El repositorio decompilado explica que `game.swf` es esencialmente código y que los recursos gráficos/modelos están en SWFs externos. Restaurant City Reborn indica que la build beta temprana fue recuperada, pero que la búsqueda de archivos tardíos continúa. Por ello, **no se puede dar por hecho que el conjunto completo de SWF esté disponible en el repositorio de código**.

Para recuperar assets de una máquina antigua, la recomendación de preservación es no limpiar la caché ni compartir perfiles completos del navegador: podrían contener datos privados. Deben aislarse únicamente los archivos del juego y calcularse sus hashes antes del análisis.

## 12. Próxima acción local con el usuario

La parte de código fuente de 0.9.143a ya se puede estudiar sin descargar binarios adicionales. Para avanzar con los recursos visuales, necesitamos que el usuario compruebe si tiene una copia de los SWF de assets o una caché antigua.

En Windows, crear una carpeta de trabajo separada, por ejemplo `C:\RestaurantCity\original-swf\`, y colocar allí únicamente los archivos SWF identificados. No subir los binarios originales a GitHub. Si no hay archivos locales, el siguiente camino es consultar al equipo de preservación de Restaurant City Reborn y revisar dispositivos/cachés antiguos con su orientación.

Con los SWF disponibles, abrir primero `avatar_asset.swf`, `indoor_asset.swf` y `game_asset.swf` en JPEXS/FFDec. Registrar nombres de símbolos, dimensiones, tipos de etiqueta, clases vinculadas y dependencias; exportar metadatos para análisis privado sin redistribuir el arte protegido.

## 13. Referencias de código y preservación

Todas las rutas de código siguientes apuntan a la revisión analizada del repositorio Dippys:

- [README y descripción del SWF](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/README.md)
- [Engine.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/Engine.as)
- [WorldRestaurant.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/WorldRestaurant.as)
- [RoomItem.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/RoomItem.as)
- [BaseObject.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/BaseObject.as)
- [PathFinder.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/PathFinder.as)
- [RestaurantActor.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/actors/RestaurantActor.as)
- [Waitor.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/actors/Waitor.as)
- [ChefActor.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/actors/ChefActor.as)
- [Avatar3D.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/Avatar3D.as)
- [CachedAvatar3D.as](https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/CachedAvatar3D.as)
- [Restaurant City Reborn — preservación](https://rc-reborn.uk/preserve)

## 14. Conclusión revisada

Ya se confirmaron en código fuente las dimensiones de la retícula 80×40, las transformaciones isométricas, la huella y división gráfica de objetos compuestos, el ordenamiento por `drawPriority`, el A* de ocho vecinos con costes 10/14, el movimiento por nodos y el pipeline de avatares 3D cacheados en direcciones isométricas.

El trabajo pendiente se concentra ahora en recuperar e inventariar los SWF externos de recursos, verificar sus símbolos/modelos y contrastar esta build beta con una versión tardía. No corresponde elegir ni implementar todavía un motor de reconstrucción final.
