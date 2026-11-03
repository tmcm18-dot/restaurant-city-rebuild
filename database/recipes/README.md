# Transcripción histórica ampliada de recetas

Fuente: https://restaurantcity.fandom.com/wiki/Recipes (consulta 2026-11-02). Wiki comunitaria, no volcado oficial ni tabla de una build concreta.

## Archivos
- `starter_recipes_historical.csv`: transcripción Starter auditada y corregida el 2026-11-02; mantiene marcadas las filas incompletas/ambiguas.
- `main_recipes_historical.csv`: transcripción Main auditada y normalizada el 2026-11-02; 125 filas visibles, con celdas incompletas/ambiguas marcadas y filas fuera del extracto previo apartadas.
- `dessert_recipes_historical.csv`: transcripción Dessert auditada y normalizada el 2026-11-02; 108 filas visibles, con celdas incompletas y una fila duplicada de la fuente señaladas.
- `drink_recipes_historical.csv`: transcripción ampliada y auditoría inicial Drink del 2026-11-02; 72 filas, 10 columnas. Mantiene estados diferenciados para conflictos, índice-only y celdas ambiguas; no es catálogo cerrado.
- `smoothie_station.csv`: cadena especial de diez recetas y efectos de dominio.
- `special_access_events.csv`: registro de Gourmet King, Fan Freebies y promociones con fechas y evidencia; distingue recetas de ingredientes/objetos gratuitos.
- `availability_rules.md`: reglas y cautelas de clasificación.

## Semántica
- `free_start`: entregada al iniciar.
- `free_unlock_level_9`: bebida entregada al desbloquear servicio de bebidas en nivel 9.
- `permanent`: sin asterisco en la tabla actual de la wiki.
- `limited`: con asterisco en la tabla actual; no representa fecha exacta ni build.
- `smoothie_station`: vinculada a la estación especial; no implica disponibilidad actual.

Los ingredientes se serializan en orden y separados por punto y coma. Se conservan duplicados como slots independientes. No son cantidades para subir de nivel.

## Limitaciones
Esta carga **no es todavía un catálogo histórico cerrado**. La extracción HTML de la wiki pierde celdas o presenta ingredientes/cookbooks incompletos. Ejemplos: Tomato and Basil Soup, Carolina Hush Puppies, Waldorf Salad, Lobster y varias recetas limitadas. No completar huecos por intuición.

El asterisco clasifica la tabla comunitaria actual, no fecha la disponibilidad entre 2009 y 2012. Para fechar eventos se necesitan anuncios archivados, posts oficiales, capturas o datos de cliente/servidor.

- `../docs/research/recipe-audit-drink-2026-11-02.md`: auditoría Drink del 2026-11-02; documenta cobertura, conflictos de extracción, celdas ambiguas y próximos cotejos individuales.
- `../docs/research/recipe-audit-special-access-2026-11-02.md`: evidencia de acceso por Gourmet King, Fan Freebies y eventos/promociones; separa fuentes oficiales y comunitarias.

## Validación pendiente
1. Corregir filas incompletas mediante páginas individuales/capturas originales.
2. Recuperar filas restantes de Drink y recetas de eventos/promociones no visibles en el extracto.
3. Consultar páginas individuales para desbloqueos y requisitos de mejora a nivel 10.
4. Contrastar con SWF/BIN originales si se recuperan, registrando hash, versión y procedencia.
5. Asignar fechas/builds solo con evidencia primaria o secundaria fechada.


## Estaciones especiales

- `../stations/special_stations_unlocks_historical.csv`: índice de nueve estaciones especiales, sus requisitos iniciales, roles, capacidades, cadenas/recompensas y disponibilidad temporal. No reemplaza los CSV por categoría de receta ni convierte datos de Wiki en evidencia oficial.


## Progresión de dominio y costes de mejora

- recipe_mastery_progression_historical.csv: 21 requisitos de nivel 10 de páginas individuales y 6 registros de recompensas de dominio/Cookbooks. No es catálogo exhaustivo ni fuente primaria Playfish.
- dish_levels.csv: niveles, títulos, GP por plato y GP por mejora según Wiki; se conserva provisional y en conflicto con la escala Gamezebo.
- recipe_ingredients.csv: slots de ingredientes para aprender una receta. No representa los costes de subirla de nivel.
- Auditoría: docs/research/recipe-mastery-progression-audit-2026-11-03.md.
