# Guía 13 · Cámaras 2D: vigilancia panorámica y cambio de vista

**Etapa del proyecto:** `lab-13` · tag `lab-13-final`

## La idea: "Cámaras del colegio"

La guía arma un sistema de cámaras de vigilancia con ambientación de suspenso. Para un juego de niños se cambió el tono, no la técnica: **Cámaras del colegio** es un minijuego nuevo del menú.

* Hay **3 zonas** del colegio: la **cocina**, el **comedor** y la **huerta escolar** (imágenes panorámicas de 1920 × 960).
* Cada zona tiene su **cámara**, que patrulla sola de un lado a otro.
* Con los monitores **CAM 01, CAM 02 y CAM 03** el niño elige qué cámara ver.
* En cada zona hay **3 alimentos saludables** escondidos y **2 ultraprocesados**. Hay que encontrar los 9 saludables tocándolos cuando la cámara pasa por ellos. Tocar un ultraprocesado no lo elimina: cuenta como error y Nutri explica por qué.
* Al final: tiempo, errores y de 1 a 3 estrellas (0 errores = 3, hasta 2 errores = 2).

## Equivalencias con la guía

| Guía | Proyecto | Archivo |
|---|---|---|
| `main.tscn` con `RoomA` y `RoomB` (`Sprite2D`) | `school_cameras.tscn` con `RoomA` (cocina), `RoomB` (comedor) y `RoomC` (huerta) | `src/scenes/school_cameras/` |
| `assets/backgrounds/` (imágenes 1920 × 960 generadas con IA) | `assets/backgrounds/cocina.jpg`, `comedor.jpg`, `huerta.jpg`, **dibujadas por código** para el proyecto (`gen_rooms_lab13.py`, estilo plano para niños) | |
| Habitaciones lado a lado | Centros en x = 960, 3280 y 5600 (separadas 400 px: una cámara nunca ve otra zona) | |
| `CameraA` (`enabled`), `CameraB` (deshabilitada) hijas de cada habitación | Igual, más `CameraC` | |
| `animate_camera_a()`: Tween `set_loops()`, `TRANS_SINE`, `EASE_IN_OUT`, ±480 en 4 s | Igual, con **±320**: el viewport del juego es 1280 × 720, así que el recorrido es (1920 − 1280) / 2 | `school_cameras.gd` |
| `animate_camera_b()`: ±480 en 5 s | ±320 en 5 s **más** un Tween vertical paralelo de 3 s (Reto 1) | |
| — | `animate_camera_c()`: recorre las 4 esquinas con una pausa en cada una (Reto 1 y Reto 2) | |
| `CanvasLayer` `UI` con `BtnCameraA` / `BtnCameraB` ("CAM 01" / "CAM 02") | `UI/Cameras` con `BtnCameraA`, `BtnCameraB`, `BtnCameraC` (`ButtonGroup`, el activo en amarillo) | |
| `_on_camera_a_pressed()`: `camera_a.enabled = true`, la otra `false` | `_on_camera_a/b/c_pressed()` → `_select_camera(i)`, que habilita solo una | |
| Reto 2: tercera habitación | La huerta escolar con `CAM 03` | |

## Lo que se agregó a la técnica de la guía

* **Límites de cámara** (`limit_left/right/top/bottom`) iguales al borde de cada imagen. Con `stretch aspect = expand`, una ventana más ancha que 16:9 muestra más mundo; los límites garantizan que **nunca se vea una zona vacía** ni la habitación vecina (es el problema frecuente "la cámara muestra una zona vacía").
* **Shader de monitor** (`src/shaders/monitor.gdshader`, conocimientos de la Guía 12) en una `ColorRect` del `CanvasLayer`: viñeta, líneas que bajan con `TIME` y "estática" al cambiar de cámara (el `uniform static_amount` se anima de 1 a 0 con un Tween).
* Los alimentos escondidos (`hidden_food.tscn`, `Area2D`) **reutilizan el shader de contorno** de la Guía 12 al pasar el puntero.
* Indicadores de monitor: "● REC" que parpadea, nombre de la cámara y alimentos encontrados por cámara en cada botón.

## Coordenadas: mundo y pantalla

* Los alimentos se ubican en **coordenadas de la imagen** (por ejemplo, el mesón de la cocina en y = 555) y se pasan a coordenadas locales de la habitación restando la mitad del tamaño (el `Sprite2D` está centrado).
* Los botones y textos están en el `CanvasLayer`: se posicionan en **coordenadas de pantalla** (1280 × 720) y no se mueven con la cámara.
* Los lugares de los alimentos se eligieron para quedar **entre la barra superior y los monitores** cuando la cámara pasa: un alimento sobre la nevera quedaba tapado por el mensaje y se cambió al alféizar de la ventana.
* Al salir del minijuego la cámara se libera con la escena y la vista vuelve a (0, 0); se comprobó que el menú se ve normal.

## Pruebas

`tests/test_school_cameras.gd` (7 casos): arranca en CAM 01 con una sola cámara habilitada, los botones cambian la cámara, las cámaras **siguen moviéndose ocultas y no reinician su recorrido**, CAM 02 y 03 se mueven en vertical, los límites coinciden con cada imagen, hay 15 alimentos dentro de las imágenes y el final con estrellas. Total del proyecto: **76/76**.
