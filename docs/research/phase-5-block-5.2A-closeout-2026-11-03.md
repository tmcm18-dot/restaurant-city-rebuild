# Etapa 5 — Bloque 5.2-A: planificador de rutas

**Estado:** incremento inicial implementado y verificado; bloque 5.2 completo todavía abierto.

## Implementación

- Nuevo módulo `reconstruction/core/src/agents.mjs`.
- Función `planCustomerRoute` reutiliza A* ortogonal del núcleo.
- Obstáculos derivados de celdas ocupadas por mobiliario.
- Admite posiciones de otros clientes si el estado ya las contiene.
- Admite bloqueos adicionales del escenario.
- Devuelve ruta determinista, cantidad de pasos o causa de inaccesibilidad.
- No modifica estado, no persiste posiciones y no simula velocidad o animaciones.

## Pruebas

- Cliente activo y ruta determinista.
- Desvío alrededor de huellas de mobiliario.
- Cliente inexistente o inactivo.
- Destino inaccesible por bloqueos dinámicos.

## Validación GitHub Actions

- [Workflow core run 41695877982](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41695877982): `success`; validación de sintaxis y suite determinista.
- [Workflow core run 41695870807](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41695870807): `success`; tests de navegación de agentes.
- [Workflow core run 41695863498](https://github.com/tmcm18-dot/restaurant-city-rebuild/actions/runs/41695863498): `success`; validación inicial del módulo.

## Archivos confirmados en main

- `reconstruction/core/src/agents.mjs` — SHA `40212f77a4c76cab5de06764a71ec245432127bf`.
- `reconstruction/core/test/agents.test.mjs` — SHA `689efb4c0199e3f5985d4971f2795d75685615f6`.
- `reconstruction/core/package.json` — SHA `2d15659b8bf80753c5bbc5c05063b6426d1d4324`.
- `docs/architecture/phase-5-expansion-plan.md` — plan actualizado y verificado.

## Lo que falta para cerrar 5.2

1. Añadir posición y destino al estado de clientes.
2. Avanzar movimiento por ticks con reglas deterministas.
3. Integrar navegación con admisión, asignación de mesa y servicio.
4. Incorporar agentes empleados y sus tareas.
5. Añadir pruebas de concurrencia espacial, bloqueos y rutas múltiples.

Este incremento es una mecánica propuesta para la reconstrucción independiente; no prueba que Restaurant City original utilizara A* ni esta política de movimiento.
