# Registro de Decisión de Arquitectura (ADR)

## ADR-011: Varias Camera2D en una escena y un minijuego de búsqueda

* **Estado:** Aprobado
* **Fecha:** 2026-11-17
* **Autor:** Ronaldo Congo Cancelado

### Contexto

La Guía 13 pide habitaciones panorámicas observadas por cámaras que se mueven solas y una interfaz para cambiar entre ellas. El juego hasta ahora usaba la vista fija (sin `Camera2D`) y todas sus pantallas viven dentro de `MainApp/SceneContainer`.

### Decisión

* Nueva escena independiente `school_cameras.tscn`, a la que se llega desde el menú con un `ButtonNav`; no cambia `MainApp`.
* Cada habitación es un `Sprite2D` en su propia región del mundo, con su `Camera2D` hija; **una sola** cámara habilitada a la vez.
* Los recorridos son Tweens con `set_loops()` creados **una vez** en `_ready()`: al cambiar de cámara, cada una conserva su posición.
* Los límites de cada cámara se calculan desde el tamaño de su imagen.
* La interfaz va en un `CanvasLayer` para no moverse con las cámaras.
* Se agregó un objetivo de juego (buscar alimentos saludables) para que el sistema de cámaras tenga sentido educativo.

### Consecuencias

* **Positivas:** se pueden agregar habitaciones copiando un `Sprite2D` con su cámara y sus lugares en `ROOM_SLOTS`; las cámaras ocultas siguen su ritmo y el niño debe observar para encontrar los alimentos.
* **Negativas / Costos:** los Tweens de las cámaras ocultas siguen corriendo (costo mínimo, 4 Tweens); los lugares de los alimentos están en una constante del script y dependen de cada imagen.
