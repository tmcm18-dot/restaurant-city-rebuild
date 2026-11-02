# Arquitectura original: hipótesis de trabajo

## Lo que puede afirmarse inicialmente

Restaurant City fue un juego social de navegador integrado en Facebook. El cliente histórico estuvo basado en tecnología Flash; el repositorio comunitario de decompilación disponible contiene código ActionScript 3 y referencias a Away3D para una beta temprana.

## Lo que todavía no está demostrado

- Que todas las versiones usaran el mismo motor o renderer.
- Que Away3D se utilizara de igual manera en la versión final.
- La topología exacta de los servidores, servicios de autenticación y persistencia.
- El formato completo y la semántica de todos los archivos BIN.
- El protocolo de red y el modelo de consistencia del estado del restaurante.

## Modelo lógico a investigar

1. Cliente: interfaz, escena del restaurante, personajes, animaciones, inventario y navegación.
2. Servicios remotos: identidad/social graph, estado del jugador, economía, recetas, mercado, regalos y eventos.
3. Datos de contenido: objetos, ingredientes, recetas, avatares, misiones y preguntas.
4. Plataforma: integración Facebook, telemetría, publicación de contenido y operación del servicio.

Este modelo es una descomposición funcional para guiar la investigación, no una afirmación sobre la infraestructura interna exacta.

## Reconstrucción independiente

La nueva implementación debe reproducir comportamientos observables sin copiar código o assets protegidos. Se recomienda separar:
- simulación/reglas del juego;
- API y persistencia;
- renderer y escena isométrica;
- catálogo de contenido versionado;
- adaptadores de identidad/social;
- herramientas de importación y validación.

La selección de Phaser, PixiJS u otra tecnología queda pendiente de una prueba comparativa de escenas isométricas, sprites, animación, pathfinding y rendimiento.
