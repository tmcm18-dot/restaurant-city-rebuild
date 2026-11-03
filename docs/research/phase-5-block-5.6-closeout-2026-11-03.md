# Etapa 5.6 — cierre de evaluación y selección del renderer

**Fecha:** 2026-11-03  
**Estado:** CERRADO EN ALCANCE DE PROTOTIPO, BENCHMARK AUTOMATIZADO Y DECISIÓN DE ARQUITECTURA  
**Workflow:** [Phase 6 Beta client validation — run 41734732661](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41734732661)

## Decisión

**Renderer objetivo: PixiJS 8.**  
**Fallback de diagnóstico: Canvas 2D.**  
**Phaser 4: evaluado, no seleccionado.**

La elección se apoya en la arquitectura del proyecto: la simulación, los ticks, los agentes, la persistencia y la autoridad del estado ya pertenecen al core/API. PixiJS aporta scene graph y render acelerado sin incorporar un segundo ciclo de juego, cámara y sistemas de simulación que compitan con el servidor. Phaser obtuvo resultados competitivos en el benchmark, pero su framework completo duplica más responsabilidades de las que necesita este cliente.

Canvas 2D queda disponible como baseline/fallback sencillo, no como renderer objetivo para la escena completa.

## Prototipos

- `canvas-prototype.html` / `canvas-prototype.mjs`
- `pixi-prototype.html` / `pixi-prototype.mjs`
- `phaser-prototype.html` / `phaser-prototype.mjs`

Los tres representan la misma grilla isométrica con placeholders procedurales y cargas de 500, 1.000 y 2.000 objetos. El prototipo Phaser valida además el input de puntero. Ninguno ejecuta lógica autoritativa de simulación ni utiliza assets extraídos del juego.

## Benchmark automatizado

El workflow [41734732661](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41734732661) terminó en **success**. Pasaron build multipágina, Chromium headless, matriz de nueve combinaciones, redimensionado responsive, smoke test de input Phaser y suite del core.

Entorno: GitHub Actions Ubuntu, Chromium headless y SwiftShader (WebGL por software). Cada combinación renderer/carga usa una página nueva y 1,8 segundos de estabilización/muestreo.

| Renderer | Objetos | FPS aprox. | Frame p95 | Heap JS aprox. |
|---|---:|---:|---:|---:|
| Canvas 2D | 500 | 54,8 | 16,8 ms | 10,0 MB |
| Canvas 2D | 1.000 | 61,1 | 16,7 ms | 10,0 MB |
| Canvas 2D | 2.000 | 60,0 | 16,7 ms | 10,0 MB |
| PixiJS 8 | 500 | 56,1 | 16,8 ms | 10,0 MB |
| PixiJS 8 | 1.000 | 45,8 | 66,7 ms | 15,2 MB |
| PixiJS 8 | 2.000 | 48,7 | 33,3 ms | 21,7 MB |
| Phaser 4 | 500 | 60,0 | 16,7 ms | 26,0 MB |
| Phaser 4 | 1.000 | 52,0 | 16,7 ms | 42,1 MB |
| Phaser 4 | 2.000 | 49,8 | 16,7 ms | 24,5 MB |

Las cifras son una referencia de regresión del runner virtual, no una comparación de GPU física. El heap depende de `performance.memory` y es aproximado; la variación entre cargas no debe tratarse como una curva exacta. Los placeholders circulares tampoco modelan el coste de atlas, animaciones o assets finales.

## Límites y trabajo posterior

- La selección queda cerrada para el cliente MVP; antes de producción se debe repetir en escritorio y móvil físicos.
- Faltan atlas/spritesheets y animaciones representativas creados por el proyecto o con licencia, así como pruebas de pérdida/restauración de contexto WebGL.
- No se afirma que Playfish haya utilizado Canvas, PixiJS o Phaser.
- No se incorporan sprites, audio ni binarios originales sin autorización.
- La elección de PixiJS no cierra la integración completa de la escena Beta 0 ni la validación UX de Etapa 6.

## Protocolo

Ver [protocolo reproducible de benchmark](phase-5-renderer-benchmark-protocol-2026-11-03.md). Para repetir localmente: `npm install`, `npm run build`, `npx playwright install chromium`, `npm run benchmark`.
