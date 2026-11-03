# Cliente isométrico — prototipo de escena

Prototipo Canvas 2D sin assets externos. Desde la raíz del repositorio, iniciar un servidor estático local; por ejemplo:

    python -m http.server 8080

Luego visitar /reconstruction/client/ en el navegador.

La escena comparte el motor de dominio y las funciones de coordenadas isométricas. Permite seleccionar celdas, colocar mobiliario, reponer stock, abrir el restaurante y ejecutar el ciclo de cliente: llegada, asiento, pedido, preparación, avance de tiempo, servicio y cobro. El contenido de prueba se carga desde el perfil versionado provisional.

Este renderer sirve para validar interacción y proyección. No representa arte histórico ni constituye una decisión definitiva entre Phaser y PixiJS.
