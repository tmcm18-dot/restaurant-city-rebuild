# Auditoría histórica: empleados, energía, descanso y camas

**Fecha de auditoría:** 2026-11-02  
**Alcance:** sistema de empleados en la versión Facebook clásica, con énfasis en el cambio oficial del 31 de mayo de 2010.  
**CSV:** [employees_energy_historical.csv](../../database/mechanics/employees_energy_historical.csv)

## 1. Conclusión principal

La discrepancia anterior entre descanso 3x y aproximadamente 5x no debe resolverse eligiendo una cifra. La evidencia muestra que el descanso era una mecánica de una etapa anterior del juego y que Playfish anunció oficialmente su eliminación el **31 de mayo de 2010**.

El anuncio oficial también redefinió las camas: dejaron de acelerar el descanso y pasaron a aumentar la velocidad de trabajo. Por ello, los valores deben versionarse y no combinarse.

## 2. Fuentes principales

### Fuente primaria: anuncio Playfish, 31 de mayo de 2010

URL: https://officialrestaurantcity.wordpress.com/2010/05/31/under-the-sea/

El anuncio indica:
- Apertura del restaurante de hasta 24 horas.
- Eliminación de alimentar y descansar empleados.
- Eliminación explícita del sistema de descanso.
- Camas convertidas en bonificaciones de velocidad de trabajo.
- Cama roja: +0,5% de velocidad.
- Cama de jengibre: +1% de velocidad.
- El efecto de las camas no se acumula.
- Los empleados con camas aparecen durmiendo cuando el restaurante está cerrado.
- Bonificación por regresar a tiempo al finalizar el turno seleccionado.

Esta es evidencia primaria suficiente para fijar el cambio de sistema a partir de la actualización anunciada el 31-05-2010. No demuestra por sí sola que todos los jugadores recibieran el cambio exactamente al mismo tiempo en cada región o cliente.

### Fuente secundaria: Gamezebo Walkthrough

URL: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/

La guía conserva una descripción detallada del sistema anterior:
- Cuatro horas de energía de trabajo.
- Cinco estados de energía y sus rangos.
- Consumo aproximado del 10% cada 24 minutos.
- Recuperación mediante alimentos o descanso.
- Descanso a tres veces la velocidad de consumo.
- Camas que aceleraban el descanso hasta un 25%.
- Camas ofrecidas por tiempo limitado alrededor de Navidad de 2009.
- Energía restablecida a cuatro horas al subir de nivel.

Es una guía secundaria, no una especificación oficial del motor. Los números se conservan como provisionales.

### Fuente comunitaria: Worker Energy Wiki

URL: https://restaurantcity.fandom.com/wiki/Worker_Energy

La Wiki indica:
- El sistema de energía es una mecánica histórica ya retirada.
- La energía completa permitía trabajar cuatro horas, frente a tres horas antes del “4 hour update”.
- La recuperación durante el descanso era aproximadamente cinco segundos de energía por segundo de descanso.
- Alimentar y descansar eran las dos formas de recuperar energía.

La página es comunitaria. Su cifra aproximada de 5x discrepa con la cifra 3x de Gamezebo. No se encontró una prueba directa de cliente que permita resolver el conflicto.

## 3. Resolución de la discrepancia de descanso y camas

| Elemento | Gamezebo | Wiki | Fuente primaria | Estado |
|---|---|---|---|---|
| Recuperación por descanso | 3x | Aproximadamente 5x | No especifica la tasa | Disputado |
| Camas antes de mayo de 2010 | Hasta 25% más rápidas al descansar | No detalla la bonificación | — | Provisional |
| Cama roja después del cambio | — | — | +0,5% velocidad de trabajo | Confirmado |
| Cama de jengibre después del cambio | — | — | +1% velocidad de trabajo | Confirmado |
| Acumulación de camas | — | — | No se acumula | Confirmado |
| Descanso después del 31-05-2010 | — | — | Eliminado | Confirmado |

**Conclusión:** el 3x y el 5x pertenecen a descripciones del sistema de descanso anterior. La diferencia entre ambas sigue abierta como discrepancia de medición o documentación. El 25% de las camas antiguas no debe confundirse con los aumentos de velocidad de trabajo de las camas posteriores.

## 4. Contratación y desbloqueos

Gamezebo documenta:
- El avatar del jugador como primer empleado.
- Selección de empleados adicionales desde la lista de vecinos.
- Un máximo de nueve empleados.
- Desbloqueos según la tabla de niveles:

| Empleado | Nivel |
|---:|---:|
| 1 | Inicio |
| 2 | Inicio / tutorial |
| 3 | 2 |
| 4 | 5 |
| 5 | 8 |
| 6 | 11 |
| 7 | 14 |
| 8 | 17 |
| 9 | 21 |

La frase resumida de Gamezebo sobre niveles de contratación omite el nivel 8, pero su tabla de progresión sí muestra al quinto empleado en nivel 8. Se usa la tabla de niveles como referencia principal, con estado provisional hasta cotejo visual o de cliente.

## 5. Responsabilidades de los roles

- **Chef:** prepara comida; la Wiki indica una estufa por chef y aproximadamente diez segundos de cocción por plato. Este tiempo no se eleva a confirmado.
- **Waiter:** transporta platos de la estufa a los clientes, sirve bebidas y retira platos usados. La Wiki indica que necesita mesa, silla, chef y estufa; para bebidas necesita dispensador.
- **Janitor:** limpia basura y puede reparar baños y máquinas arcade. La Wiki aclara que esas acciones también podían ejecutarse manualmente haciendo clic en los objetos.

URLs:
- https://restaurantcity.fandom.com/wiki/Chef
- https://restaurantcity.fandom.com/wiki/Waiter
- https://restaurantcity.fandom.com/wiki/Janitor

## 6. Energía y alimentos del sistema anterior

Gamezebo describe cinco estados según tiempo de trabajo restante:

| Estado | Tiempo restante |
|---|---:|
| Dynamic | 2 h 25 min – 3 h |
| Energetic | 1 h 49 min – 2 h 24 min |
| Okay | 1 h 13 min – 1 h 48 min |
| Drowsy | 36 min – 1 h 12 min |
| Exhausted | 0 – 36 min |

La guía estima un consumo de alrededor del 10% cada 24 minutos y considera óptimo mantener al empleado por encima de 2 h 25 min.

Alimentos estándar descritos por Gamezebo:
- Water: 25%, 45 minutos, 60 monedas.
- Apple: 50%, 90 minutos, 110 monedas.
- Banana: 75%, 135 minutos, 160 monedas.
- Sandwich: 100%, 180 minutos, 200 monedas.

La guía también enumera alimentos especiales de San Valentín de 2010. Se conservan fuera del conjunto estándar porque fueron una variante temporal.

## 7. Cambio de mayo de 2010 y turnos

El anuncio oficial reemplaza el ciclo antiguo de agotamiento, alimentación y descanso por un sistema en el que el jugador selecciona cuánto tiempo mantener abierto el restaurante, hasta 24 horas, y recibe una bonificación al regresar a tiempo.

Una ficha de MobyGames describe una evolución posterior hacia turnos de duración específica elegida por el jugador. La fecha exacta y los parámetros de esa transición deben investigarse en otro bloque de versiones:
https://www.mobygames.com/game/47101/restaurant-city/

No modelar simultáneamente el sistema antiguo de cuatro horas y el sistema posterior de turnos seleccionables como si fueran una sola regla.

## 8. Datos estructurados y estado

El CSV registra 34 hallazgos con:
- identificador estable;
- sistema y campo;
- valor y unidad;
- alcance de versión;
- tipo de fuente y URL;
- estado de verificación;
- notas de interpretación.

Los datos numéricos de Gamezebo y Wiki permanecen provisionales o disputados. Los cambios de 31-05-2010 publicados por Playfish se registran como confirmados.

## 9. Pendientes

1. Recuperar capturas históricas de la interfaz de energía y descanso de 2009–principios de 2010.
2. Identificar la fecha y los parámetros del “4 hour update” mencionado por la Wiki.
3. Verificar si la tasa de descanso era 3x o aproximadamente 5x en builds distintas.
4. Identificar el comportamiento de las camas en clientes posteriores y el momento de transición al sistema de turnos seleccionables.
5. Contrastar el máximo de nueve empleados y niveles de desbloqueo con capturas o datos de cliente.
6. Verificar si el rol Bartender se incorporó como rol general o solo como asignación para estaciones especiales.

## 10. Fuentes

1. Playfish, “Under The Sea”, 2010-05-31: https://officialrestaurantcity.wordpress.com/2010/05/31/under-the-sea/
2. Gamezebo, “Restaurant City Walkthrough”: https://www.gamezebo.com/walkthroughs/restaurant-city-walkthrough/
3. Restaurant City Wiki, “Worker Energy”: https://restaurantcity.fandom.com/wiki/Worker_Energy
4. Restaurant City Wiki, “Chef”: https://restaurantcity.fandom.com/wiki/Chef
5. Restaurant City Wiki, “Waiter”: https://restaurantcity.fandom.com/wiki/Waiter
6. Restaurant City Wiki, “Janitor”: https://restaurantcity.fandom.com/wiki/Janitor
7. MobyGames, “Restaurant City”: https://www.mobygames.com/game/47101/restaurant-city/
