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
