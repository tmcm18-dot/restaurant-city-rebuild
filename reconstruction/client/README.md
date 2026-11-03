# Cliente isométrico — prototipo de escena

Prototipo Canvas 2D sin assets externos. Desde la raíz del repositorio, iniciar un servidor estático local; por ejemplo:

    python -m http.server 8080

Luego visitar /reconstruction/client/ en el navegador.

La escena comparte el motor de dominio y las funciones de coordenadas isométricas. Permite seleccionar celdas, colocar un mueble de prueba, rotar la próxima colocación, abrir el restaurante y simular admisiones de clientes.

Este renderer sirve para validar interacción y proyección. No representa arte histórico ni constituye una decisión definitiva entre Phaser y PixiJS.
