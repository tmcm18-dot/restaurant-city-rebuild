# Formato de configuración de recetas e ingredientes — inspección AS3

Fecha: 2026-11-02  
Repositorio de referencia: https://github.com/Dippys/Restaurant-City-client  
Commit: `598313ba6d09173aebec7b26d61557f83f1ee789`

## Evidencia inspeccionada

Archivo: `scripts/com/playfish/games/cooking/ItemDatabase.as`

La clase `ItemDatabase` recibe un `ByteArray` y lo interpreta como XML. El elemento raíz contiene elementos `group`; cada grupo tiene un atributo `name`, puede tener un atributo `type` con una lista separada por comas y contiene elementos `item`.

### Cómo transforma los datos

- Cada grupo se convierte en un objeto con `name`, posibles `types`, otros atributos y un arreglo `items`.
- Cada elemento se convierte en un objeto asociado a su grupo.
- Los elementos reciben valores iniciales `cash = 0` y `cost = 0`, que pueden ser reemplazados por atributos XML.
- El atributo `type` se separa en una lista de tipos.
- Los textos exactos `true` y `false` se convierten a booleanos.
- El texto exacto `null` se convierte a valor nulo.
- Los demás atributos se conservan como cadenas; no hay conversión general automática a números en el código inspeccionado.
- Los nodos hijos XML del elemento se conservan en `children`.

La clase ofrece búsquedas por nombre, grupo, ID y rango de coste. La comprobación de IDs duplicados aparece dentro del bloque de depuración.

## Implicaciones para recuperar el catálogo

1. Los archivos XML/BIN de datos son la fuente necesaria para completar nombres, IDs, costes, clases, tipos y atributos; el código AS3 solo explica cómo se leen.
2. No convertir indiscriminadamente todos los atributos numéricos a partir de esta clase: el parser conserva cadenas salvo los casos booleanos, `null` y `type`.
3. Preservar el XML original sin normalizar junto con una extracción tabular derivada, para no perder atributos o nodos hijos.
4. Validar IDs duplicados, referencias a ingredientes inexistentes y recetas que nombren ingredientes ausentes.
5. La clase captura errores XML en un bloque vacío; una reconstrucción moderna debe registrar errores explícitos en vez de imitar ese silencio.

## Enlace de código

https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/ItemDatabase.as

## Límites

Este análisis describe el parser presente en el commit consultado. No contiene el XML real ni permite reconstruir el catálogo completo. Tampoco demuestra que todos los archivos de datos usados por otras versiones del juego tengan el mismo esquema.
