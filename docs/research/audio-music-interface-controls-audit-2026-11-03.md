# Auditoría histórica: audio, música y controles de interfaz

Fecha de investigación: 2026-11-03  
Plataforma principal: cliente clásico de Facebook (Flash)  
Estado: **PARCIAL**. Se cerró la pasada de las fuentes públicas localizadas y consultables para este ciclo; no se recuperaron el cliente ejecutable tardío, los archivos de audio originales ni capturas completas que permitan reconstruir el comportamiento de cada control.

## Archivos de datos

- Datos estructurados: `database/audio/audio_music_interface_historical.csv` (21 registros).
- Esquema moderno relacionado: `database/schema/phase-2-audio-music-sound.sql`. Ese SQL es una propuesta de reconstrucción, no evidencia histórica.

## Hallazgos respaldados

### Controles del cliente Facebook

Gamezebo enumera cinco controles verticales en el menú de controles: sonidos del juego, música, calidad de imagen, modo pantalla completa/ventana y guardar. La guía dice que el botón se vuelve rojo cuando está activado. Es evidencia secundaria y no identifica el nombre técnico de cada botón, sus estados internos ni las opciones de calidad. Fuente: [Gamezebo — Restaurant City Walkthrough](https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/).

La misma guía ubica en la carpeta azul las opciones de avatar, música y Awards. El reproductor se abre desde la opción Music, identificada por un CD con notas musicales.

**No se deduce** que el control Save sea una orden de persistencia síncrona ni que la ausencia de interacción requiriese guardado manual. La guía solo prueba que existía un control rotulado/identificado como Save. No se recuperaron autosave interval, confirmación visual, reintentos, transacciones, comportamiento offline ni alcance de los datos guardados.

### Reproductor y catálogo musical

Gamezebo describe:
- Música predeterminada gratuita.
- Cuatro pistas adicionales: Pineapple Overture, My Irish Heart, Delicate Spring y Fiesta Brothers.
- Precio indicado: 4.000 monedas por cada pista de pago.
- Vista previa de cada pista antes de comprarla.
- Posibilidad de poseer más de una pista, pero solo una activa/reproduciéndose a la vez.
- Cambio manual de la pista activa.
- Los visitantes escuchan la música elegida por el restaurante anfitrión, salvo que tengan desactivado su propio sonido.

Las descripciones de estilo de las cuatro pistas se conservaron como texto de la guía, no como análisis auditivo. No se recuperaron archivos de audio, duración, codec, sample rate, canales, loop points, autoría, licencia ni metadatos de composición. No se afirma que la lista de cinco pistas represente todo el catálogo de cualquier build entre 2009 y 2012.

Fuente: [Gamezebo — Changing the Music in your Restaurant](https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/).

### Cambios oficiales de interfaz y música

El post oficial de Playfish del **19 de enero de 2010**, “Ahoy, Mateys! Yaargh!”, anuncia:
- Una interfaz más ancha y más baja, para reducir el scroll vertical en pantallas pequeñas.
- Reubicación de algunos botones y un diseño descrito como menos recargado.
- Posibilidad de comprar música sin poseer un music player.

El anuncio confirma el cambio de enero de 2010, pero no explica la regla previa de adquisición, si el reproductor seguía siendo necesario para seleccionar/reproducir canciones ni el mecanismo de propiedad. Fuente: [Playfish — Ahoy, Mateys! Yaargh!](https://officialrestaurantcity.wordpress.com/2010/01/19/ahoy-mateys-yaargh/).

El post oficial **“Rock On!”**, del 2 de marzo de 2010, diferencia claramente dos objetos temáticos:
- **Music Note:** genera notas musicales visuales dentro del restaurante; Playfish aclara expresamente que no hay sonido.
- **DJ Stove:** objeto funcional que acelera la cocción de los chefs un 5%.

No deben confundirse la animación visual de Music Note, la función de DJ Stove y la música ambiental seleccionable en el reproductor. Fuente: [Playfish — Rock On!](https://officialrestaurantcity.wordpress.com/2010/03/02/rock-on/).

### Pantalla completa y comunicación

La guía Gamezebo también indica que no se pueden responder mensajes desde el modo de pantalla completa. Esto se registra como una limitación funcional de la interfaz, ya documentada en el ciclo de comunicación, y no como una propiedad del sistema de audio.

## Separación de plataformas

La edición iOS **Restaurant City: Gourmet Edition** es un cliente/producto distinto del juego Facebook. La guía consultada de Gourmet Edition no contiene coincidencias para “music” o “sound”. Eso no demuestra que la aplicación careciese de música o controles de audio. El CSV deja el caso como pendiente y no importa a iOS la lista de canciones ni los controles del cliente Flash.

Fuente consultada: [Gamezebo — Restaurant City: Gourmet Edition Walkthrough](https://www.gamezebo.com/walkthroughs/restaurant-city-gourmet-edition-walkthrough/).

## Límites y preguntas abiertas

1. No se recuperaron los SWF/SWF assets tardíos ni el archivo `sound_asset` de una build identificada. La Wiki de preservación menciona `sound_asset` entre los posibles SWF de la beta `0.9.143a`; esa mención no prueba que se haya descargado el archivo ni que represente una versión tardía. Fuente: [Restaurant City Wiki — Help us archive the game!](https://restaurantcity.fandom.com/wiki/Help_us_archive_the_game%21).
2. No se conoce el catálogo musical completo, su evolución, fechas de alta/baja ni si las cuatro pistas de pago estuvieron disponibles en todas las versiones.
3. No se conocen los valores/presets de calidad gráfica, ni el impacto en resolución, antialiasing, animaciones, FPS o consumo de memoria.
4. No se conocen el volumen por canal, sliders, persistencia de preferencias, estado por visitante, prioridad, mezcla, ducking, límite de voces ni comportamiento al perder foco.
5. El botón Save no permite inferir arquitectura de guardado, autosave ni sincronización con servidor.
6. No se recuperaron formatos, duración, sample rate, canales, loop points ni hashes de pistas originales.
7. No se recuperó documentación primaria sobre el comportamiento de audio en Gourmet Edition iOS.
8. No se puede reconstruir con precisión la ubicación y apariencia de cada botón a partir de texto; se necesitan capturas originales con fecha/build o cliente recuperado.

## Reglas para la reconstrucción

- Mantener separados `game_sounds_enabled` y `music_enabled`; son dos controles documentados.
- Representar la calidad de imagen como un ajuste histórico no especificado, sin presets inventados.
- Representar full/window como preferencia de presentación; no asumir que el modo fullscreen habilita todas las funciones.
- Mantener la acción Save como control histórico observado, pero no asignarle semántica de persistencia hasta obtener evidencia adicional.
- El reproductor debe admitir, como hipótesis de reconstrucción basada en la guía, una colección de pistas y una selección activa individual; conservar el precio 4.000 solo como dato de la guía y sujeto a versión.
- No crear automáticamente assets de audio ni reutilizar música protegida. Los archivos originales requieren procedencia, licencia/derechos y verificación técnica.
- Mantener Facebook Flash e iOS Gourmet Edition en perfiles de plataforma separados.
- El objeto Music Note es un efecto visual sin sonido; DJ Stove es un objeto de cocina con bonus del 5%, no un reproductor.

## Cierre de ciclo

Se cerró la revisión de las fuentes públicas recuperables identificadas para controles, reproductor, canciones y anuncios oficiales de interfaz. El ciclo global queda **PARCIAL**, no completo: la evidencia disponible no sustituye el cliente original ni permite afirmar la especificación exacta de audio, persistencia o evolución de todas las builds.
