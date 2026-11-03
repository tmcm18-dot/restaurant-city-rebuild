# Protocolo de benchmark de renderer — Etapa 5.6

**Estado:** automatizado en CI; resultados de Chromium headless son una referencia de regresión, no una decisión de rendimiento para dispositivos reales.

## Ejecución reproducible

Desde `reconstruction/client`:

```bash
npm install
npm run build
npx playwright install chromium
npm run benchmark
```

El script `renderer-benchmark.mjs` inicia Vite Preview y Chromium headless. Usa tres páginas equivalentes: Canvas 2D, PixiJS 8 y Phaser 4. Cada combinación renderer/carga abre una página nueva para que las muestras de una carga anterior no contaminen la siguiente.

## Escenarios y medidas

- Cargas: 500, 1.000 y 2.000 placeholders.
- Viewport inicial: 1280×900, DPR 1.
- Tiempo de estabilización y muestreo: 1,8 segundos por carga.
- Métricas: FPS aproximado, p95 de frame time, heap JS cuando Chromium lo expone y tiempo de carga.
- Smoke test responsive: viewport 390×844 y canvas con ancho visible.
- Smoke test de input: click en la escena Phaser y confirmación de evento de puntero.
- El test falla ante errores de página, ausencia de métricas, canvas sin tamaño o input Phaser inactivo.

## Interpretación

La CI usa Ubuntu y Chromium con SwiftShader (renderizado WebGL por software). Las cifras dependen de runner, versión del navegador, carga de CI y driver virtual. No representan una GPU física ni permiten extrapolar a móviles. El heap es aproximado y solo aparece cuando `performance.memory` está disponible.

La decisión de renderer debe ponderar:
1. Rendimiento en hardware objetivo y navegadores reales.
2. Profundidad isométrica, selección, cámara, zoom y paneo.
3. Carga de atlas/spritesheets, animaciones y recuperación de contexto.
4. Memoria, escalabilidad y mantenibilidad del código.
5. Separación entre renderer y simulación autoritativa del servidor.

## Alcance que sigue siendo manual

- Repetir la matriz en escritorio y al menos un dispositivo móvil físico.
- Medir con atlas/sprites originales propios/autorizados y animaciones representativas; los placeholders circulares no modelan el coste final de assets.
- Validar pérdida/restauración de contexto WebGL y fallback.
- No atribuir Phaser, PixiJS ni Canvas al motor histórico de Playfish.
