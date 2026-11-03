# Decisión preliminar de renderer — Etapa 5.6

**Fecha:** 2026-11-03  
**Estado:** ADR preliminar; la selección queda condicionada a un prototipo comparativo medido.  
**Candidatos:** Phaser 4.1.x y PixiJS 8.x.

## Contexto del proyecto

El núcleo de simulación ya es independiente del navegador y tiene comandos, ticks y persistencia autoritativos en PostgreSQL. El cliente no debería ejecutar una segunda simulación autoritativa ni acoplar reglas de dominio a un framework gráfico. El renderer debe representar el estado, gestionar sprites/atlas, profundidad isométrica, animaciones visuales, cámara, selección e input.

## Comparación

| Criterio | Phaser 4 | PixiJS 8 |
|---|---|---|
| Enfoque | Framework de juego 2D completo | Renderer 2D acelerado y scene graph |
| Organización | Scenes, display lists, cámaras, input, loader, tiempo y físicas | Containers, sprites, graphics, assets y ticker |
| Ciclo de juego | Proporciona infraestructura de escenas/update | El proyecto controla el ciclo y sincroniza el renderer con el estado remoto |
| Render | WebGL con alternativas de Canvas según configuración/documentación | WebGL2 estable/recomendado; WebGPU aún experimental |
| Integración con core remoto | Requiere limitar el uso de sistemas de simulación propios de Phaser | Encaja como capa de presentación sobre core/API existente |
| Complejidad propia | Menor al construir un juego autónomo; mayor riesgo de duplicar infraestructura | Más trabajo de cámara/escenas/input, pero menor acoplamiento de dominio |

## Evidencia técnica consultada

- Phaser se define como framework HTML5 2D con WebGL y Canvas y documenta scenes, game objects, physics, input, cameras y loader: https://www.phaser.io/oss/docs/
- La documentación de Phaser 4.1.0 describe una Scene como unidad con display list, update loop, cámaras, input y loader propios: https://docs.phaser.io/api-documentation/class/scene
- El changelog de Phaser 4 describe su renderer WebGL reescrito y cambios de arquitectura: https://github.com/phaserjs/phaser/blob/master/changelog/v4/4.0/CHANGELOG-v4.0.0.md
- PixiJS 8 documenta Containers como scene graph y un sistema de Assets y Ticker: https://pixijs.com/8.x/guides/concepts/architecture
- La guía de PixiJS recomienda WebGL/WebGL2 para producción y advierte que WebGPU sigue madurando: https://pixijs.com/guides/components/renderers/

## Recomendación

**Probar PixiJS 8 como renderer de producción**, manteniendo el core de simulación independiente. Motivo: el proyecto ya posee su propio reloj lógico, navegación, agentes, persistencia y contrato API; incorporar un framework de juego completo duplicaría responsabilidades. PixiJS ofrece una capa de escena/render más estrecha y deja al servidor como autoridad del estado.

No se declara todavía selección definitiva. La decisión se confirma únicamente después de un prototipo que compare rendimiento, carga de atlas, orden de profundidad, escalado, input y recuperación de contexto en escritorio y móvil. Mantener Canvas 2D como fallback de diagnóstico mientras se valida WebGL2; no depender de WebGPU en el primer release.

## Prototipo requerido para cerrar 5.6

1. Reproducir la misma grilla isométrica y el mismo catálogo de objetos ficticios en Canvas 2D, Phaser y PixiJS.
2. Probar 500, 1.000 y 2.000 entidades visuales sin alterar el estado del core.
3. Medir frame time p50/p95, memoria aproximada, tiempo de carga y estabilidad al redimensionar.
4. Verificar profundidad, atlas/spritesheets, animaciones, selección de celdas, zoom y paneo.
5. Probar navegadores de escritorio y móvil, pérdida/restauración de contexto WebGL y fallback.
6. No incluir imágenes, sprites ni audio extraídos del juego sin permiso; usar placeholders originales.

## Riesgos y límites

- No se recuperó evidencia que permita afirmar qué framework/motor interno usó Playfish para la build histórica.
- Phaser/PixiJS son decisiones modernas de reconstrucción, no atribuciones al juego original.
- No se ha realizado aún benchmark ejecutable; no publicar cifras de rendimiento.
- La compatibilidad de WebGPU y el soporte de Canvas en PixiJS deben verificarse contra la versión concreta fijada en el prototipo.


## Estado del spike — 2026-11-03

- PixiJS: `reconstruction/client/pixi-prototype.html` y `pixi-prototype.mjs`.
- Baseline Canvas 2D equivalente: `reconstruction/client/canvas-prototype.html` y `canvas-prototype.mjs`.
- Ambos ofrecen cargas de 500, 1.000 y 2.000 placeholders, misma grilla y coordenadas de escena, FPS aproximado y frame p95.
- Vite produce builds multipágina de cliente remoto, PixiJS y Canvas. No se registran números de benchmark en CI porque el rendimiento debe medirse en el mismo navegador/dispositivo de referencia.
- Phaser permanece como candidato documental, sin tercer prototipo ejecutable todavía.


## Tercer prototipo — Phaser 4

Se agregó `reconstruction/client/phaser-prototype.html` y `phaser-prototype.mjs`, con la misma grilla isométrica, placeholders, cargas de 500/1.000/2.000 entidades, orden de profundidad, entrada de puntero y métricas de frame time que los prototipos existentes. Vite incluye la página en el build multipágina.

El build de cliente pasó en [workflow 41732452966](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41732452966). Esto valida integración y compilación, no rendimiento medido ni estabilidad real del navegador. Los tres prototipos siguen siendo spikes visuales; la elección PixiJS continúa siendo preliminar hasta benchmark controlado y QA en dispositivos de referencia.


## Decisión final de 5.6 — 2026-11-03

**PixiJS 8 queda seleccionado como renderer objetivo del MVP; Canvas 2D se conserva como baseline/fallback de diagnóstico; Phaser 4 no se selecciona.**

La validación automatizada comparó las tres implementaciones en Ubuntu/Chromium headless con SwiftShader, cargas de 500/1.000/2.000 placeholders, frame p95, FPS aproximado, heap disponible, resize y input Phaser. [Workflow 41734732661](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41734732661): success.

Los resultados mostraron Canvas con el menor consumo y buen frame time en esta escena simplificada; Phaser fue competitivo y tuvo menor p95 en la matriz; PixiJS mantuvo rendimiento cercano a Phaser a 2.000 objetos con menor heap observado que Phaser. La selección PixiJS no se basa en ganar todas las métricas, sino en su ajuste arquitectónico: render/scene graph sin duplicar el loop de juego y la cámara/sistemas de un framework completo. El core/API sigue siendo autoridad.

Las cifras de CI no son GPU real ni predicen móviles. La selección queda cerrada para el MVP, condicionada a repetir pruebas en hardware físico, cargar atlas/animaciones propios y validar recuperación de contexto antes de producción. Ver [cierre 5.6](../research/phase-5-block-5.6-closeout-2026-11-03.md) y [protocolo](../research/phase-5-renderer-benchmark-protocol-2026-11-03.md).
