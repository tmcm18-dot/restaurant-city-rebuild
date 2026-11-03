# Etapa 2 — estaciones especiales y progresión

**Estado:** modelo de reconstrucción; evidencia histórica parcial.  
**Fecha:** 2026-11-03.

## Separación de dominios

Las estaciones especiales no deben modelarse como una única clase de "cocina". La evidencia histórica muestra al menos cuatro comportamientos:

- Producción/servicio de alimentos: Sushi Bar, Pizzeria, Gourmet BBQ Grill.
- Servicio de bebidas: Lounge Bar, Coffee Bar, Smoothie Station.
- Entretenimiento del cliente: Karaoke Bar, Bowling Alley.
- Mostrador funcional con progresión/recompensas: Candy Shop.

## Modelo propuesto

- `special_stations`: identidad, categoría funcional, fecha de introducción, estado y perfil visual.
- `station_unlock_rules`: condición, tipo de condición (dominio de receta, NPC, reclamo gratuito, nivel), fecha de vigencia y versión.
- `station_recipe_links`: relación de receta con estación, orden reportado y disponibilidad temporal.
- `station_mastery_rewards`: recompensa desbloqueada, efecto, magnitud, unidad, stacking y duración.
- `station_staffing_rules`: roles aceptados, número de empleados, automatización y restricciones.
- `station_capacity_rules`: asientos, clientes simultáneos, chefs concurrentes y huella de espacio, todos versionados.
- `station_availability_windows`: fechas de inicio/fin, región y razón de caducidad.
- `station_evidence`: URL, fuente primaria/secundaria, fecha de publicación, cita/extracto, estado de confianza.

## Reglas históricas que deben preservarse

- Sushi Bar: desbloqueo por Salmon Sashimi nivel 10; el anuncio Playfish describe ocho Royal Dishes de nivel 10 y dos personas en la barra. Un comentario oficial aclara que solo sirve platos japoneses.
- Lounge Bar: Coco Colada nivel 10; asignación de Bartender; recetas posteriores desbloquean asientos, personal, snacks y taps. Boston Cooler da una decoración exterior y no una mejora del bar.
- Coffee Bar: Hazelnut Latte; aparato combinado de cocina y bebidas. Un chef se asigna a la estación; la accesibilidad para camareros es otra condición.
- Bowling Alley: P.F.C. Family Meal dominado entrega la estación; otras recetas añaden retorno, pista y estantes.
- Pizzeria: Pizza Vegetariana dominada entrega la estación; la recompensa Pizza Chef dependió de dominar recetas antes del 12 abril 2011.
- Smoothie Station: NPC Joe la entrega gratis; la cadena de diez recetas y recompensas está en una fuente comunitaria, no en el anuncio oficial.
- Karaoke Bar: booth asociado a visitantes celebridad; ventana de dos semanas para aprender recetas en enero 2011; el requisito inicial exacto no está recuperado.
- Candy Shop: Playfish la anunció gratuita para todos en octubre 2011; las recetas la mejoran.
- Gourmet BBQ Grill: Wiki comunitaria reporta estación gratuita; Playfish confirma funciones y empleados auxiliares, pero no se recuperó el trigger inicial.

## Validaciones de implementación

1. Un unlock no se concede dos veces por reintentos.
2. La recompensa no se activa antes de cumplir el nivel de receta requerido.
3. La fecha de disponibilidad se valida antes de aprender una receta limitada.
4. Los efectos temporales/limitados se representan con intervalos y no como valores permanentes.
5. Las bonificaciones acumulables y no acumulables declaran stacking explícito.
6. La capacidad de estación y la cantidad de empleados se validan en servidor.
7. Una recompensa cosmética no se interpreta automáticamente como efecto operativo.
8. La UI refleja el estado confirmado del servidor y no crea desbloqueos localmente.

## Límite histórico

Este diseño no afirma que el juego original tuviera tablas con estos nombres. Es un modelo moderno para preservar las reglas observadas. Las reglas incompletas o provenientes de Wiki deben quedar configurables y con su evidencia vinculada.
