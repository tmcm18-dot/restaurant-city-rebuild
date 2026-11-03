# Auditoría histórica de construcción y distribución del restaurante

**Fecha:** 2026-11-03  
**Repositorio:** tmcm18-dot/restaurant-city-rebuild  
**Estado:** PARCIAL — pasada de fuentes públicas recuperables cerrada; especificación histórica completa pendiente.

## 1. Alcance

Investigar el espacio interior, ampliaciones exteriores, editor Redecorate, inventario, colocación de objetos, superficies, puertas/paredes, stacking, rotación, layouts guardados y estrategias de circulación. Separar evidencia primaria Playfish de guías contemporáneas y Wiki comunitaria.

Se crearon tres conjuntos de datos:
- `database/construction/interior_dimensions_historical.csv`
- `database/construction/outdoor_expansions_historical.csv`
- `database/construction/construction_placement_rules_historical.csv`

## 2. Evidencia primaria oficial

### 2.1 Expansión exterior y separación de espacios

El 1 de diciembre de 2009 Playfish anunció la compra de espacio exterior mediante un cartel "For Sale". El tamaño disponible dependía del nivel del jugador. En ese lanzamiento:
- los objetos clasificados Outdoor Only solo podían colocarse fuera;
- el suelo de baldosas aún no podía utilizarse en el área exterior;
- el área exterior era un espacio distinto de la fachada del edificio.

Fuente: https://officialrestaurantcity.wordpress.com/2009/12/01/let-the-festivities-begin/

El 13 de enero de 2010, Playfish anunció que la expansión exterior ya admitía tileado. La publicación también anunciaba una promoción del 50% sobre el área exterior.

Fuente: https://officialrestaurantcity.wordpress.com/2010/01/13/its-the-wild-wild-west/

### 2.2 Layouts múltiples

El 26 de enero de 2010 Playfish anunció que se podían guardar hasta tres instancias de la distribución y cambiar entre ellas desde Redecorate:
- segundo layout: nivel 10;
- tercer layout: nivel 20.

Fuente: https://officialrestaurantcity.wordpress.com/2010/01/26/here%C2%B4s-an-offer-you-cant-refuse/

El 2 de febrero de 2010, la publicación oficial "It is the year of the Tiger" anunció una acción para mover todos los objetos del restaurante al inventario en una sola operación, evitando guardarlos uno por uno.

Fuente: https://officialrestaurantcity.wordpress.com/tag/valentine/

### 2.3 Stacking y orientación

La publicación oficial del 26 de enero de 2010 dice que los nuevos objetos de la temática Gangster eran stackable y que los bloques antiguos recibirían esa capacidad en una actualización posterior. No se especifican altura máxima, pares compatibles ni colisiones verticales. Por lo tanto, stacking es una propiedad por objeto/versión, no una regla global.

La publicación oficial del 29 de enero de 2010 confirma que el Magical Cupid Statue podía girarse para mirar hacia el restaurante desde ambos lados. Esto demuestra una operación de orientación en ese objeto, pero no un control universal ni rotación de 90 grados para todos los objetos.

Fuentes:
- https://officialrestaurantcity.wordpress.com/2010/01/26/here%C2%B4s-an-offer-you-cant%C2%B4-refuse/
- https://officialrestaurantcity.wordpress.com/2010/01/29/romance-comes-early-to-restaurant-city/

## 3. Editor y flujo de colocación documentado por Gamezebo

La guía de Gamezebo describe:
- botón Redecorate para abrir Store, Playfish Cash Shop o My Inventory;
- inventario categorizado como la tienda y con cantidades por objeto;
- categorías de sillas, mesas, puertas, decoración de pared, misc decor, suelo, wallpaper, functional, Outdoor Only, kitchen appliances y awards;
- arrastrar un suelo al interior aplica el revestimiento a toda el área;
- arrastrar wallpaper a una pared cambia todas las paredes;
- el precio se descuenta al soltar el objeto;
- Empty Restaurant permite retirar todos los objetos de una vez;
- decoración exterior accesible desde Street > Decorate, con flujo similar y posibilidad de devolver objetos al inventario;
- objetos vendidos de vuelta a un tercio del precio original (mecánica económica, no regla espacial).

Fuente: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

La guía no describe coordenadas, snapping, pivotes, tamaños de huella, geometría de paredes/puertas ni un botón general de rotación. La búsqueda textual dentro de la guía no encontró una instrucción general de rotación.

## 4. Evidencia visual recuperada

Se inspeccionaron las cinco capturas enlazadas por la sección "Most Efficient Layouts for Restaurants" de Gamezebo:

- RC_41: https://www.gamezebo.com/wp-content/uploads/2021/08/1866-RC_41_0-1.jpg
- RC_42: https://www.gamezebo.com/wp-content/uploads/2021/08/1866-RC_42_0-1.jpg
- RC_43: https://www.gamezebo.com/wp-content/uploads/2021/08/1866-RC_43_0-1.jpg
- RC_44: https://www.gamezebo.com/wp-content/uploads/2021/08/1866-RC_44_0-1.jpg
- RC_45: https://www.gamezebo.com/wp-content/uploads/2021/08/1866-RC_45_0-1.jpg

Observaciones visuales:
- suelo representado con celdas cuadradas en una escena de perspectiva isométrica;
- paredes perimetrales, ventanas y entradas visibles;
- distribución de mesas y sillas en agrupaciones;
- distribución tipo isla con cocina/dispensadores dentro del perímetro de mesas;
- corredores en zig-zag mediante divisores;
- una captura muestra el selector de layouts en el borde derecho de la interfaz.

Las capturas no permiten contar de forma fiable celdas por objeto, extraer coordenadas de mundo, determinar el punto de anclaje ni reconstruir colisiones. Se conservan las URLs, no se redistribuyen los binarios de imagen.

## 5. Dimensiones interiores: discrepancia por fuente

### Gamezebo

La guía dice que el restaurante comienza en 7×7, que aumenta mediante filas de cuadrados y que alcanza 18×18 en nivel 31. Su lista de niveles menciona, entre otros, 8×8 en nivel 3, 13×13 en nivel 10 y 15×15 en nivel 13.

### Restaurant City Wiki

La tabla comunitaria de niveles presenta una progresión más granular y diferente: 7×7 en nivel 1; 8×7 en nivel 3; 8×8 en nivel 4; 9×8 en nivel 6; 9×9 en nivel 7; 11×10 en nivel 9; 11×11 en nivel 10; y 18×18 en nivel 27. La página también presenta niveles hasta 90, lo que sugiere un snapshot/progresión posterior a la guía temprana, aunque no fija con precisión la fecha de ese estado.

Fuente: https://restaurantcity.fandom.com/wiki/Level_%28Restaurant%29

Las series se conservan separadas en el CSV. No se asigna una build concreta sin evidencia.

## 6. Expansiones exteriores: discrepancia por fuente

Playfish confirma el lanzamiento y que el tamaño depende del nivel, pero no publica en el artículo del 1 de diciembre de 2009 una tabla numérica de niveles, dimensiones y precios.

Gamezebo reporta desbloqueos en niveles 20, 25, 30, 35, 40, 45 y 50; tamaños 6×6, 8×8, 10×10, 12×12, 14×14, 16×16 y 18×18; precios 5.000, 15.000, 32.000, 70.000, 150.000, 310.000 y 550.000 monedas.

La Wiki reporta niveles 10, 15, 20, 25, 30, 40 y 50 para tamaños equivalentes; sus precios son 5.000, 15.000, 32.000, 70.000, 165.000, 310.000 y 550.000. El precio de 14×14 difiere: 165.000 frente a 150.000.

Fuente Wiki: https://restaurantcity.fandom.com/wiki/Outside_Expansion

No se promedian ni combinan las cifras. Es posible que reflejen una revisión de progresión, un error de guía o un cambio entre builds.

## 7. Colocación, circulación y accesibilidad

Gamezebo recomienda:
- no bloquear la puerta de entrada;
- no colocar mesas contra paredes o bordes si eso impide llegar a las sillas;
- crear, cuando el tamaño lo permita, pasillos en zig-zag mediante room dividers o rose trellises;
- colocar cocina y dispensadores dentro de un conjunto de mesas para reducir los recorridos del camarero;
- dejar una fila libre entre estufas y mesas para el desplazamiento del camarero;
- ubicar máquinas arcade cerca de la entrada para entretener a quienes esperan.

Estas son recomendaciones estratégicas de una guía secundaria, no una especificación exhaustiva del motor de navegación.

La Wiki Waiter dice que el camarero busca posiciones alternativas alrededor de la estufa y no aparece si las siete posiciones candidatas están bloqueadas. Este detalle queda provisional hasta comprobarlo con cliente o código.

Fuente: https://restaurantcity.fandom.com/wiki/Waiter

La Wiki Outside Expansion describe que la expansión exterior abre una conexión por la que los clientes pueden entrar; barreras/objetos no transitables pueden bloquear ese acceso, y clientes atrapados en el exterior pueden salir insatisfechos. Es una observación comunitaria, no confirmación oficial completa.

## 8. Matriz de estado por mecánica

| Tema | Estado |
|---|---|
| Tres layouts y desbloqueos nivel 10/20 | Confirmado por Playfish |
| Retirar todos los objetos al inventario | Confirmado por Playfish |
| Expansión exterior comprable | Confirmado por Playfish |
| Tileado del área exterior | Confirmado por Playfish desde enero de 2010 |
| Restricción Outdoor Only | Confirmado por Playfish en lanzamiento |
| Stacking de lote Gangster | Confirmado para ese lote; reglas generales desconocidas |
| Orientación del Magical Cupid Statue | Confirmado para ese objeto |
| Editor drag-and-drop, suelo y wallpaper | Corroborado por Gamezebo |
| Tamaños interiores por nivel | Disputado entre Gamezebo y Wiki |
| Niveles/precios de expansión exterior | Disputado entre Gamezebo y Wiki |
| Grid cuadrado en perspectiva isométrica | Corroborado visualmente; coordenadas desconocidas |
| Huella y pivote de cada objeto | Pendiente |
| Rotación universal | Pendiente |
| Colisiones verticales y stacking universal | Pendiente |
| Geometría exacta de paredes, puertas y ventanas | Pendiente |
| Algoritmo de navegación y pathfinding | Pendiente |

## 9. Consecuencias para la reconstrucción técnica

El esquema propuesto en `database/schema/phase-2-items-layout-construction.sql` sigue siendo adecuado como contenedor de investigación, pero no se deben poblar con valores inventados:
- `item_footprint_profiles`: ancho/alto, pivote y huella por orientación;
- `item_function_profiles`: bloqueos y reglas de tránsito;
- `item_visual_profiles`: ancla, offsets y draw priority;
- `surface_definitions` y `restaurant_surface_placements`: segmentos reales de paredes y celdas;
- `restaurant_expansion_definitions`: requisitos y precios por versión;
- `placed_item_cells`: ocupación real.

Las capturas solo permiten justificar una escena de perspectiva isométrica con suelo cuadriculado. No permiten inferir que todos los objetos ocupen una celda, que todas las rotaciones sean de 90 grados o que la geometría de la fachada sea la misma que la del interior.

## 10. Límites de cierre

La pasada de fuentes públicas recuperables queda documentada, pero la investigación global del editor permanece **PARCIAL**. Para convertir el modelo en una especificación histórica precisa se necesita:
1. un cliente ejecutable de una build identificada;
2. capturas de la interfaz de colocación y orientación;
3. archivos de datos de objetos o código que exponga huellas y pivotes;
4. capturas de los niveles de expansión y precios por versión;
5. pruebas de colisiones, stacking y accesibilidad con un procedimiento reproducible.

No se ha recuperado ni afirmado recuperar un SWF/BIN de construcción, ni se atribuye la geometría propuesta a Playfish como implementación original.
