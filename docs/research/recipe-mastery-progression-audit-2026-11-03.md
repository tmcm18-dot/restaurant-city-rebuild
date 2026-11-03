# Auditoría histórica: niveles de recetas, ingredientes y recompensas de dominio

**Fecha:** 2026-11-03  
**Ámbito:** Restaurant City clásico de Facebook, principalmente 2009–2012.  
**Estado:** fuentes públicas recuperables revisadas; catálogo de requisitos y recompensas **PARCIAL**.

## 1. Resultado ejecutivo

La mejora de recetas tiene dos capas que deben modelarse por separado: (1) nivel de plato hasta nivel 10, con nueve mejoras posteriores a la obtención inicial; (2) dominio y colecciones. En septiembre de 2011 Playfish añadió Cookbooks: cada receta dominada podía otorgar un boost de monedas, Gourmet Points o popularidad al servirla. Completar un libro aumentaba 50% la velocidad de los camareros.

Fuente primaria: https://officialrestaurantcity.wordpress.com/2011/09/16/introducing-new-cookbooks-in-restaurant-city-d/

## 2. Niveles y costes

Gamezebo describe que al reunir ingredientes se puede aprender o mejorar una receta; al pulsar Learn/Level Up se consumen del inventario. La guía presenta nueve mejoras y nivel máximo 10: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

Se registraron 21 páginas individuales de recetas con cantidades de nivel 10. Las excepciones a diez unidades por ingrediente incluyen Cafe Viennois (20 Coffee Beans), Lemon Fizz (20 Fizzy Powder), Rainbow Sushi (20 Tuna) y Texas Barbecued Brisket (20 Beef). No se debe inferir una regla universal de diez unidades.

Las páginas individuales son fuentes comunitarias retrospectivas, no un dump oficial ni una build fechada. Los requisitos se guardan en database/recipes/recipe_mastery_progression_historical.csv.

## 3. Prerequisitos y cadenas

Las páginas individuales describen dependencias: Hazelnut Latte abre Coffee Bar; la secuencia de bebidas continúa por Almond Cappuccino, Cafe Viennois, Lemon and Ginger Tea y Frappe Mocha. Coco Colada abre Lounge Bar. Pizza Vegetariana precede a Fritto Misto y Tartufo. Memphis Ribs precede a Carolina Pulled Pork. Vegetarian Platter precede a Rainbow Sushi. Sushi Bar habilita Yakibuta Ramen.

Estos prerequisitos no forman un árbol completo: faltan páginas y algunas cadenas corresponden a estaciones o ventanas temporales.

## 4. Recompensas de dominio

### Evidencia primaria Playfish

- 2011-08-23: dominar Bacon-Wrapped Asparagus desbloquea una escalera mecánica que hace a los camareros 20% más rápidos. Archivo oficial: https://officialrestaurantcity.wordpress.com/author/dbolland/page/3/
- 2011-09-16: cada receta dominada recibe uno de tres boosts (monedas, GP o popularidad) al servirla; completar un cookbook aumenta 50% la velocidad de los camareros. https://officialrestaurantcity.wordpress.com/2011/09/16/introducing-new-cookbooks-in-restaurant-city-d/
- 2011-10-12: Playfish anuncia que dominar recetas de Candy Shop da monedas, GP, paciencia y popularidad adicionales. No publica valores por receta. https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/

### Evidencia comunitaria por estación

Coffee Bar Wiki describe bonos de velocidad de bebidas de 5%, 15% y 30%; indica que se reemplazan y no se acumulan. Lounge Bar Wiki enumera asientos, personal, paciencia, velocidad del bartender y propinas. Son valores comunitarios; algunas funciones coinciden con anuncios Playfish.

Otros ejemplos individuales: Rainbow Lollipop (+1 moneda por plato Candy Shop); Carolina Pulled Pork (+1 GP en platos BBQ); Rainbow Sushi (+2 GP por cliente según Wiki); Texas Barbecued Brisket desbloquea un arcade de 600 monedas cada cuatro horas; Tartufo/Fritto Misto desbloquean elementos Pizzeria; Pizza Prosciutto e Funghi desbloquea Dough Boy.

## 5. Discrepancia en GP por plato

| Fuente | Nivel 1 | Nivel 10 | Regla publicada |
|---|---:|---:|---|
| Gamezebo | 1.0 GP | 2.8 GP | +0.2 por nivel |
| Restaurant City Wiki | 2.5 GP | 5.5 GP en su tabla | texto: +0.3 por nivel |

La tabla Wiki contiene una incoherencia aritmética interna: la secuencia visible es 2.5, 2.8, 3.1 … 4.9 y luego 5.5 en nivel 10. Aplicar +0.3 nueve veces desde 2.5 daría 5.2, no 5.5. Se conserva 5.5 como cifra literal publicada, no como regla calculada. Gamezebo también tiene discrepancias en su guía respecto de los niveles de desbloqueo de bebidas, por lo que no se asigna una build única.

Fuentes: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/ y https://restaurantcity.fandom.com/wiki/Level_%28Dish%29

## 6. GP por mejorar una receta

Gamezebo presenta Learn/nivel 1 = 25; nivel 2 = 50; 3 = 100; 4 = 200; 5 = 300; 6 = 400; 7 = 500; 8 = 600; 9 = 700; 10 = 800 GP. Wiki presenta 250; 500; 1.000; 2.000; 3.000; 4.000; 5.000; 6.000; 7.000; 8.000. Las series no se fusionan. Puede tratarse de diferencias de versión, errores de guía o interpretación de Learn; falta prueba primaria. database/recipes/dish_levels.csv permanece sin cambios y provisional.

## 7. Premios por cantidad de platos dominados

Wiki atribuye Classy Cook a 1 receta nivel 10, Culinary Artist a 5 y Gourmet Chef a 20. Se conservan como umbrales comunitarios pendientes de confirmación primaria. No confundir awards acumulativos con completar un cookbook.

## 8. Límites

- Requisitos individuales de nivel 10 proceden de páginas Wiki; no de BIN/SWF.
- Solo se incorporan 21 páginas individuales: muestra, no cobertura exhaustiva.
- No se conocen costes incrementales exactos de niveles 2–9 por receta; no repartir linealmente los requisitos de nivel 10.
- recipe_ingredients.csv representa slots para aprender una receta, no costes de mejora.
- Playfish no publicó en el anuncio de Cookbooks la asignación o magnitud de cada boost individual.
- No se atribuyen estas reglas a Gourmet Edition iOS ni a un build concreto.

## 9. Datos estructurados

database/recipes/recipe_mastery_progression_historical.csv: 27 registros; 21 requisitos individuales y 6 registros de recompensas/colecciones. Cada fila conserva su fuente y nivel de evidencia.

## 10. Fuentes

- Playfish Cookbooks (2011-09-16): https://officialrestaurantcity.wordpress.com/2011/09/16/introducing-new-cookbooks-in-restaurant-city-d/
- Playfish Recipe Madness (2011-09-20): https://officialrestaurantcity.wordpress.com/author/dbolland/page/3/
- Playfish Candy Shop (2011-10-12): https://officialrestaurantcity.wordpress.com/author/dbolland/page/2/
- Gamezebo walkthrough: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
- Wiki individual pages: Garlic and Butter Prawns; Miso Soup; Key Lime Pie; Lemon Fizz; Rainbow Lollipop; Full English; Cafe Viennois; Frappe Mocha; Mapo Tofu; Carolina Pulled Pork; Chili con Carne; Tartufo; Fritto Misto; Love Potion; Kiwi Twist; Coco Colada; Yakibuta Ramen; Nasi Lemak; Pizza Prosciutto e Funghi; Rainbow Sushi; Texas Barbecued Brisket.