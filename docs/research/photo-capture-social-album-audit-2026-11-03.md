# Auditoría histórica: cámara, fotografías y álbum social

**Fecha:** 2026-11-03  
**Plataformas:** cliente clásico de Facebook (Flash); Gourmet Edition iOS se evalúa por separado.  
**Estado:** **PARCIAL CON EVIDENCIA PRIMARIA DE LANZAMIENTO Y ACTUALIZACIÓN**, y detalle operativo corroborado por guía contemporánea.

## Archivos y relación con investigaciones previas

- Datos específicos: `database/media/photo_capture_historical.csv` (14 registros, 13 columnas).
- Identidad/avatar: `database/identity/avatar_personalization_historical.csv`, registros AV-003, AV-018 y AV-019.
- Sistema social: `database/social/social_multiplayer_historical.csv`, registro SOC-022.
- Esta auditoría profundiza las referencias fotográficas ya existentes; no duplica esos registros en los CSV anteriores.

## 1. Lanzamiento oficial — 29 de junio de 2009

El post de Playfish **“Say cheese in Restaurant City!”** anuncia que la función de fotos acababa de incorporarse al juego. El texto explica que los jugadores podían publicar imágenes de sus restaurantes en Facebook para que sus amigos las vieran. Los ejemplos de uso incluyen mostrar una cocina nueva, pedir opinión sobre decoración o distribución de mesas y enseñar cambios del local.

Fuente primaria: https://officialrestaurantcity.wordpress.com/2009/06/29/say-cheese-in-restaurant-city/

La publicación confirma el lanzamiento y el propósito social, pero no describe el diálogo de captura, los formatos, las dimensiones, el nombre del álbum, la privacidad ni el mecanismo técnico de publicación.

## Nota cronológica: observación de jugador del 24 de junio de 2009

Un blog de jugador contemporáneo, fechado el 24-06-2009, dice que tras una ventana de mantenimiento apareció una función llamada “Photo Feed”. El autor menciona fotos del restaurante propio, de otros restaurantes y de la pantalla “Dress Yourself” del avatar.

Fuente comunitaria: https://shadowcraze.blogspot.com/2009/06/

Esta fecha antecede en cinco días al anuncio oficial de Playfish del 29-06-2009. No se puede determinar si fue una observación durante un despliegue previo, una diferencia entre disponibilidad y anuncio o una fecha imprecisa. Por eso el 24 de junio se registra como observación comunitaria provisional y el 29 de junio se conserva como fecha del anuncio primario.

## 2. Captura de restaurante — interfaz descrita por Gamezebo

La guía contemporánea describe una cámara en la parte inferior derecha de la pantalla principal. Al abrirla, el jugador puede elegir entre dos modos:

- **Full Room Photo:** captura el restaurante completo.
- **Current Screen Photo:** conserva la composición visible en ese momento; si el jugador hizo zoom sobre una zona, esa zona es la que aparece en la fotografía.

La guía explica que el diálogo permite escribir un texto de acompañamiento. Las capturas asociadas a la sección muestran el botón de cámara (RC_67), la opción Full Room y el área de caption (RC_68), y la opción Current Screen y el campo de caption (RC_69).

Fuente: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

### Observaciones visuales adicionales

Las imágenes del diálogo muestran una casilla rotulada **“Add caption link”**. La guía no explica su efecto. Se conserva como observación visual provisional y no se le atribuye comportamiento de URL, publicación o enlace sin evidencia adicional.

## 3. Destino y administración de las fotografías

Gamezebo indica que la imagen publicada aparece primero en el perfil de Facebook y también en un álbum llamado **Restaurant City Images**. También describe que el usuario puede editar, eliminar y reordenar sus fotografías.

La guía no aclara si estas tres operaciones se ejecutaban dentro de la aplicación o en la interfaz de álbumes de Facebook. Por eso se registran como administración de la colección social y no como herramientas internas del juego.

## 4. Cámara en otras escenas y retrato del avatar

La misma guía describe una cámara desde la escena exterior/calle para tomar una captura de pantalla completa del exterior o de la ubicación visitada. Esta acción no debe confundirse con la cámara del interior.

En el editor del avatar existe otra cámara, situada junto al personaje, que permite guardar una instantánea del avatar en el área de álbum de Facebook. Es un flujo distinto del retrato del restaurante.

Fuentes: Gamezebo, secciones “Outside”, “Getting Started – Build your game Avatar” y “Taking Screen Shots”.

## 5. Actualización oficial del tamaño — 30 de marzo de 2010

En **“Do you need an eggsplanation?”**, Playfish informa que las fotos tomadas y publicadas al álbum de Facebook pasaban a ser mayores que 720×720 píxeles. El anuncio no publica la nueva dimensión.

Fuente primaria: https://officialrestaurantcity.wordpress.com/2010/03/30/do-you-need-an-eggsplanation/

No se infieren dimensiones exactas, relación de aspecto, compresión, resolución interna ni si todos los modos de captura fueron afectados de igual manera.

## 6. Gourmet Edition para iOS

La reseña/preview contemporánea de Gourmet Edition de agosto de 2011 no documenta un flujo de cámara, guardado de fotos ni publicación en Facebook. Esto **no demuestra que la aplicación careciera de esas funciones**. El estado se deja como desconocido y no se transfieren a iOS las reglas del cliente Flash.

Fuente de contexto de plataforma: https://sports.yahoo.com/2011-08-25-restaurant-city-gourmet-edition-ios-preview.html

## 7. Matriz de evidencia

| Elemento | Evidencia | Estado |
|---|---|---|
| Lanzamiento de foto social | Playfish, 29-06-2009 | Confirmado |
| Observación previa de Photo Feed | Blog de jugador, 24-06-2009; fecha anterior al anuncio oficial | Provisional; no sustituye la fecha primaria |
| Cámara principal del restaurante | Gamezebo | Corroborado |
| Captura de habitación completa | Gamezebo + screenshot RC_68 | Corroborado |
| Captura del viewport/zoom actual | Gamezebo + screenshot RC_69 | Corroborado |
| Texto de caption | Gamezebo + screenshot | Corroborado |
| Facebook Profile y álbum Restaurant City Images | Gamezebo | Corroborado |
| Editar, borrar y reordenar | Gamezebo; ubicación exacta de controles no aclarada | Corroborado con reserva |
| Cámara en exterior/visita | Gamezebo | Corroborado |
| Foto del avatar | Gamezebo | Corroborado |
| Salida mayor a 720×720 | Playfish, 30-03-2010 | Confirmado; dimensión exacta desconocida |
| Casilla Add caption link | Screenshot Gamezebo; función no explicada | Provisional |
| Flujo fotográfico en Gourmet Edition iOS | No documentado en la reseña consultada | Desconocido |

## 8. Preguntas abiertas y límites

1. Resolución exacta anterior y posterior a marzo de 2010.
2. Formato de imagen, compresión, relación de aspecto, metadatos y tratamiento de transparencia.
3. Si la foto se generaba en cliente o servidor y cómo se transfería a Facebook.
4. Semántica de la casilla “Add caption link”.
5. Límites de cantidad, frecuencia, tamaño y retención de fotos.
6. Configuración de privacidad y comportamiento cuando Facebook bloqueaba permisos/publicación.
7. Si la cámara de calle y la de interior compartían el mismo diálogo y opciones.
8. Cambios por build y compatibilidad con resoluciones/pantalla completa.
9. Comportamiento equivalente, si lo hubo, en Gourmet Edition iOS.

No se recuperó código ejecutable ni asset original de la función; las imágenes de Gamezebo son referencias visuales publicadas por un tercero y no deben redistribuirse como assets del remake.

## 9. Reglas para reconstrucción independiente

- Separar `restaurant_photo`, `avatar_photo` y `street_photo`.
- Ofrecer dos composiciones históricas conocidas para restaurante: habitación completa y viewport actual.
- Permitir caption como dato de publicación; dejar desactivada o sin semántica la opción equivalente a “Add caption link” hasta obtener evidencia.
- No fijar resolución histórica no publicada.
- Mantener la publicación social como integración opcional; no simular acceso a Facebook ni afirmar que el flujo moderno replica el original.
- Mantener perfil de plataforma separado para Facebook Flash e iOS.

## Cierre del ciclo

Se cerró la pasada de las fuentes públicas localizadas para el flujo de fotografía del cliente Facebook: observación comunitaria del 24-06-2009, anuncio oficial del 29-06-2009, guía operativa, capturas del diálogo y anuncio de aumento de tamaño. El sistema queda **PARCIAL**, no completamente especificado. Gourmet Edition iOS permanece **DESCONOCIDO** para este sistema. La falta de documentación sobre detalles técnicos no se convierte en una afirmación de inexistencia.
