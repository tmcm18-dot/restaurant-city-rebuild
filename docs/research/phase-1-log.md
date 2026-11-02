# Registro de trabajo — Etapa 1

**Fecha de corte:** 2026-11-02  
**Objetivo:** consolidar la base documental y estructurada del proyecto antes de iniciar la recuperación binaria y la reconstrucción.

## Estado al inicio de esta etapa

El repositorio ya contenía documentación inicial de cronología histórica, fuentes, estado de recuperación, arquitectura original e investigación del stack, inventario preliminar de mecánicas, esquema PostgreSQL y datos semilla. Se revisó el árbol de archivos de la rama main y se conservaron los documentos existentes sin sobrescribirlos.

## Entregables agregados en esta etapa

- database/seeds/mechanics.csv: inventario normalizado de sistemas de juego, con estado provisional y alcance temporal por verificar.
- database/seeds/assets.csv: registro de SWF/BIN identificados, diferenciando archivos no recuperados de objetivos reportados por la comunidad.
- docs/research/version-comparison.md: metodología y matriz para comparar builds 2009–2012.
- Este registro de etapa.

## Criterios de calidad

- Los datos comunitarios o secundarios permanecen como provisionales.
- La beta 0.9.143a no se presenta como versión final.
- Los archivos BIN/SWF enumerados no se consideran recuperados hasta contar con copia, procedencia, tamaño y hash.
- No se agregan assets protegidos ni código de terceros sin autorización.
- La arquitectura moderna se trata como propuesta independiente, no como descripción del sistema histórico.

## Pendientes para cerrar la etapa

1. Verificar las URL y referencias exactas de cada fuente primaria/secundaria.
2. Incorporar inventarios detallados de recetas, ingredientes y objetos con procedencia por registro.
3. Añadir capturas documentales con fecha y fuente, respetando derechos.
4. Validar que el SQL pueda ejecutarse en PostgreSQL limpio.
5. Revisar los datos semilla y añadir IDs de fuente estables.
