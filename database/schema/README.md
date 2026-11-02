# Esquema de datos

El esquema PostgreSQL propuesto separa entidades canónicas de datos variables por versión.

## Entidades previstas

- `game_versions`: versiones/builds identificados.
- `sources`: referencias y evidencia.
- `assets`: archivos, hashes, procedencia y derechos.
- `items` y `item_version_data`: catálogo de objetos y atributos por versión.
- `ingredients`, `recipes`, `recipe_ingredients`: sistema de cocina.
- `employee_roles`: roles de empleados.
- `levels`, `achievements`, `mechanics`, `events`, `quests`: progresión y sistemas.
- `record_sources`: trazabilidad entre registros y fuentes.

## Principios

1. No mezclar datos confirmados con datos de prueba.
2. Cada registro debe indicar versión o rango de versiones.
3. Los atributos que cambian entre versiones deben estar versionados.
4. Mantener procedencia y nivel de confianza.
5. Guardar hashes de archivos recuperados; no asumir que el nombre identifica su contenido.
