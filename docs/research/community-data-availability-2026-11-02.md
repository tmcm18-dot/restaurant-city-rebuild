# Disponibilidad real de los datos del servidor comunitario — 2026-11-02

## Resultado ejecutivo

El repositorio público `Dippys/Restaurant-City-Server` documenta y utiliza archivos de datos como `public/data/recipe.xml` y `public/data/ingredient.xml`, pero esos archivos **no están disponibles como archivos versionados recuperables en el commit inspeccionado** mediante la API de contenidos de GitHub. La razón visible es que su `.gitignore` excluye explícitamente `public/data` (junto con `public/swf`, `public/ruffle` y `public/assets`).

Por tanto, el README describe los recursos presentes en el entorno de trabajo/despliegue del proyecto, pero no implica que estén publicados dentro del repositorio Git. No debemos decir que ya descargamos o recuperamos los XML originales.

## Fuentes y revisión

Repositorio: https://github.com/Dippys/Restaurant-City-Server  
Commit inspeccionado: `cdef695a4332464b25270c6b0a4b39a64feb3b8d`

Archivos de texto consultados:

- `.gitignore`
- `README.md`
- `src/db/recipe-catalog.ts`
- `src/db/ingredient-data.ts`
- `src/db/item-catalog.ts`
- `src/db/ingredient-catalog.ts`
- `src/db/cash-catalog.ts`
- `src/daily-ingredients/catalog.ts`
- `src/db/defaults.ts`

## Evidencia concreta

### 1. Archivos de datos declarados por el README

El README describe `public/data/` como ubicación de archivos de juego `.bin` (por ejemplo `lang_en[1].bin`) y vistas XML descomprimidas, incluyendo `recipe.xml` e `ingredient.xml`. También afirma que los originales de 2010 se conservan en modo de solo lectura en el directorio de trabajo `original/`.

En el mismo README se indica que el servidor comunitario sirve archivos reconstruidos/procesados y que el `game.swf` servido es una reconstrucción con parches y bloqueo de dominio. Esto no equivale a publicar el archivo original sin modificar.

### 2. Exclusión de los recursos en Git

El `.gitignore` del commit contiene estas entradas:

```
public/swf
public/ruffle
public/data
public/assets
```

La lectura de rutas como `public/data/recipe.xml` y `public/data/ingredient.xml` en el repositorio devuelve 404 en la API de contenidos para el commit consultado. La combinación de la exclusión explícita y la ausencia de los archivos en el endpoint consultado indica que los recursos de datos no están versionados en ese commit.

### 3. Qué sí está publicado en forma de código

**Parser de recetas — `src/db/recipe-catalog.ts`:**

- Lee `recipe.xml` y `ingredient.xml` desde `public/data/`.
- Para cada receta obtiene `id`, `hash` e `ingredients`.
- Resuelve cada nombre de ingrediente contra el mapa de nombres/IDs de `ingredient.xml`.
- El parser de catálogo de recetas del servidor solo devuelve ID, hash e IDs de ingredientes; no es por sí solo una exportación completa de nombres, categorías, costes ni niveles.

**Catálogo de ingredientes — `src/db/ingredient-data.ts`:**

- Se presenta como una extracción literal del archivo de datos del cliente `ingredient.xml`.
- En el commit inspeccionado contiene 62 entradas, con IDs consecutivos desde `4000000` hasta `4000061`.
- Cada entrada publicada incluye ID, hash opaco, rareza y banderas de exclusión de canales de recompensa.
- Esta tabla no incluye nombres visibles de ingredientes ni sus atributos completos.

**Catálogo general — `src/db/item-catalog.ts`:**

El servidor declara que construye un catálogo a partir de `front.xml`, `restaurant.xml`, `ingredient.xml`, `recipe.xml`, `perk.xml`, `avatar.xml` y `appointment.xml`. Los XML son necesarios para reconstruir las etiquetas y atributos completos.

### 4. Datos de inicio de usuario

`src/db/defaults.ts` declara tres recetas iniciales:

- Garden Salad — ID 5000008.
- Burger and Fries — ID 5100003.
- Fruit Selection — ID 5200000.

También declara siete ingredientes iniciales:

- Beef — 4000005.
- Egg — 4000013.
- Potato — 4000031.
- Salad — 4000034.
- Strawberry — 4000036.
- Tomato — 4000040.
- Apple — 4000047.

El código atribuye estos ingredientes a marcadores `initial="1"/"2"` en `ingredient[1].bin`. Estos datos son una declaración del proyecto comunitario y deben contrastarse con el archivo BIN original antes de tratarlos como verificación primaria independiente.

## Qué podemos aprovechar ahora

| Dato | Estado | Uso correcto |
|---|---|---|
| IDs de 62 ingredientes | Publicados en código comunitario | Índice provisional de IDs y hashes; nombres pendientes |
| Rareza y banderas de recompensa | Publicadas en código comunitario | Documentar mecánicas de recompensa como implementación comunitaria |
| Tres recetas iniciales y siete ingredientes iniciales | Publicados en código comunitario | Pista de datos iniciales; verificar contra BIN |
| Recetas completas y sus ingredientes | XML no versionado en el commit consultado | No completar catálogo todavía |
| Nombres, costes, clases y atributos de todos los ítems | XML no versionado en el commit consultado | Pendiente de exportación verificable |
| BIN originales | README dice que existen en el workspace | No descargados ni inspeccionados |

## Próxima acción recomendada

Solicitar a los responsables de Restaurant City Reborn una exportación **solo de texto** de los XML de catálogo (o un CSV derivado con atribución, hash de origen y versión), y confirmar:

1. Si los XML proceden de los archivos originales de 2010 o de una reconstrucción posterior.
2. Qué build/versiones representan.
3. Si los XML han sido modificados para el servidor Reborn.
4. Si autorizan compartir los datos textuales derivados para investigación y preservación.
5. Si pueden proporcionar hashes SHA-256 de los BIN originales y de las exportaciones XML para verificar integridad.

No solicitar ni republicar SWF, imágenes, sonidos u otros binarios protegidos. No subir a nuestro repositorio recursos de terceros sin autorización.

## Referencias

- README del servidor: https://github.com/Dippys/Restaurant-City-Server/blob/cdef695a4332464b25270c6b0a4b39a64feb3b8d/README.md
- `.gitignore`: https://github.com/Dippys/Restaurant-City-Server/blob/cdef695a4332464b25270c6b0a4b39a64feb3b8d/.gitignore
- Parser de recetas: https://github.com/Dippys/Restaurant-City-Server/blob/cdef695a4332464b25270c6b0a4b39a64feb3b8d/src/db/recipe-catalog.ts
- Datos de ingredientes publicados en código: https://github.com/Dippys/Restaurant-City-Server/blob/cdef695a4332464b25270c6b0a4b39a64feb3b8d/src/db/ingredient-data.ts
- Catálogo general: https://github.com/Dippys/Restaurant-City-Server/blob/cdef695a4332464b25270c6b0a4b39a64feb3b8d/src/db/item-catalog.ts
- Valores iniciales: https://github.com/Dippys/Restaurant-City-Server/blob/cdef695a4332464b25270c6b0a4b39a64feb3b8d/src/db/defaults.ts

## Limitación de la revisión

Esta revisión se basa en archivos de texto versionados del commit indicado. No inspecciona el contenido de los directorios locales ignorados, no verifica los BIN ni los XML que el responsable pueda tener fuera de Git, y no establece por sí sola la procedencia histórica de esos recursos.
