# Inspección inicial del código AS3 — cliente 0.9.143a

Fecha: 2026-11-02

Repositorio consultado: https://github.com/Dippys/Restaurant-City-client

Commit inspeccionado: `598313ba6d09173aebec7b26d61557f83f1ee789`

## Alcance

Se inspeccionaron los archivos `Engine.as`, `Recipe.as`, `Ingredient.as` y `RpcResponse.as`. El repositorio declara que contiene código decompilado y recompilable del cliente 0.9.143a, pero también incorpora un conjunto acotado de parches de Restaurant City Reborn. Por eso, los hallazgos describen el código de ese commit y no deben atribuirse automáticamente al binario original sin una comparación independiente.

## Hallazgos verificados en los archivos

### 1. Identidad de la versión y escenario

Archivo: `scripts/com/playfish/games/cooking/Engine.as`

- Constante `GAME_VERSION = "0.9.143"`.
- Escenario declarado: `STAGE_WIDTH = 760` y `STAGE_HEIGHT = 600`.
- La clase `Engine` extiende `PFEngine` y mantiene referencias globales al mundo y al contenedor del mundo.
- El código inspeccionado contiene una modificación comentada como parche RC Reborn para gestionar el rectángulo de pantalla completa en Ruffle. Este fragmento es explícitamente una modificación comunitaria, no debe registrarse como comportamiento original de Playfish.

### 2. Categorías de recetas

Archivo: `scripts/com/playfish/games/cooking/Recipe.as`

El cliente define cuatro categorías en este orden:

| Constante | Valor | Nombre |
|---|---:|---|
| `MENU_RECIPE_STARTER` | 0 | Starter |
| `MENU_RECIPE_MAIN` | 1 | Main |
| `MENU_RECIPE_DESSERT` | 2 | Dessert |
| `MENU_RECIPE_DRINK` | 3 | Drink |

La clase `Recipe` recibe un objeto de configuración y lee:
- `className`
- `name`
- `cost`
- `group.name`
- `ingredients`

La categoría se determina buscando `group.name` dentro del arreglo `["Starter", "Main", "Dessert", "Drink"]`. La lista de ingredientes se separa por comas, tolerando espacios alrededor de cada elemento. Cada identificador se resuelve en `GameWorld.ingredientItemDatabase`, dentro del grupo `Ingredient`.

Cuando un ingrediente aparece repetido en la cadena de configuración, la clase incrementa el contador de ese ingrediente en vez de crear otra entrada separada. Esto es una regla de lectura del cliente; todavía no demuestra cantidades de mejora por nivel ni la fórmula completa de cocción.

### 3. Estructura de ingrediente en RPC

Archivo: `scripts/com/playfish/rpc/cooking/Ingredient.as`

La estructura de datos del cliente contiene:
- `globalItemId:Number`
- `isLocked:Boolean`
- `number:Number`

El método `toString()` imprime el identificador, cantidad y estado de bloqueo. El texto del método llama por error o inconsistencia descriptiva a `isLocked` como `isSelected`; para el modelo de datos debe prevalecer el nombre real de la propiedad `isLocked`.

### 4. Perfil recibido por RPC

Archivo: `scripts/com/playfish/rpc/cooking/RpcResponse.as`

El método `readProfile()` lee un nivel de detalle y, según ese valor, incorpora bloques progresivos de información. En el fragmento inspeccionado:
- Nivel 1: nombre, nombre completo, URL de imagen, URL de perfil y género.
- Nivel 2: nombre del restaurante, créditos, contadores/puntuaciones, estado de calle, última fecha de guardado, fecha de encuesta, premios opcionales, nivel y racha.
- Nivel 3: objetos colocados (`ownedItem`).
- Nivel 4: datos de pisos, empleados, ingredientes y jardín.
- Nivel 5: inventario y listas de amistades visitadas.

Este esquema muestra que el cliente espera perfiles con secciones condicionales. La interpretación de cada campo y los bytes exactos del protocolo deben contrastarse con los métodos de escritura de solicitudes y con el backend de referencia antes de implementar compatibilidad.

## Consecuencias para nuestro catálogo y modelo de datos

1. Mantener las categorías del cliente como valores de referencia: `Starter`, `Main`, `Dessert`, `Drink`. Si la interfaz en español usa otros rótulos, guardar el valor original y una etiqueta traducida por separado.
2. Separar la receta de sus ingredientes y cantidades. El código observado agrupa ingredientes repetidos, pero no contiene en este archivo las cantidades por nivel.
3. Modelar ingrediente con identificador global, cantidad y bloqueo como propiedades independientes.
4. No mezclar datos de perfil, inventario y jardín en una sola tabla genérica; el protocolo los entrega como secciones diferenciadas.
5. No usar los parches de Reborn como especificación histórica sin etiquetarlos y contrastarlos.

## Pendientes inmediatos

- Inspeccionar la definición y carga de `ingredientItemDatabase` y los archivos XML/BIN de configuración.
- Localizar la implementación que asigna y aumenta niveles de receta para identificar requisitos de mejora.
- Inspeccionar `RpcRequest`, `RpcClient` y el mapa de tipos de mensaje para reconstruir el contrato RPC con precisión.
- Comparar los archivos analizados contra una fuente binaria original o una decompilación sin parches, si aparece una copia verificable.

## Referencias directas

- `Engine.as`: https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/Engine.as
- `Recipe.as`: https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/games/cooking/Recipe.as
- `Ingredient.as`: https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/rpc/cooking/Ingredient.as
- `RpcResponse.as`: https://github.com/Dippys/Restaurant-City-client/blob/598313ba6d09173aebec7b26d61557f83f1ee789/scripts/com/playfish/rpc/cooking/RpcResponse.as
- README y advertencia de parches comunitarios: https://github.com/Dippys/Restaurant-City-client/blob/main/README.md
