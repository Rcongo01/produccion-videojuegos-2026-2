# Registro de Decisión de Arquitectura (ADR)

## ADR-010: Efectos visuales con shaders controlados por la FSM del alimento

* **Estado:** Aprobado
* **Fecha:** 2026-11-10
* **Autor:** Ronaldo Congo Cancelado

### Contexto

La Guía 12 pide un contorno de interacción y una distorsión animada hechos con shaders, integrados con los estados del objeto. El alimento ya comunicaba sus estados con Tweens (Lab 6) y pistas (Lab 11).

### Decisión

* Los shaders viven en `src/shaders/` y son **genéricos** (sirven para cualquier textura): `food_outline`, `food_wave`, `plate_glow`.
* El contorno se dibuja en un **sprite auxiliar** hijo del sprite original (hereda posición y escala durante el arrastre y los Tweens).
* La FSM no cambia: un solo método, `_refresh_effects()`, decide qué efectos se ven a partir de `current_state`, `mouse_over` y la pista. Se llama en los eventos que ya existían.
* El material del contorno es **local a cada instancia** porque se modifica por alimento; el de la onda se comparte.
* El resplandor anima solo con `TIME`; el código únicamente lo muestra u oculta.

### Consecuencias

* **Positivas:** los efectos se ajustan desde el Inspector (`uniform`) sin código; agregar un efecto por estado es un caso más en `_refresh_effects()`; las reglas del juego no se tocaron (las 62 pruebas anteriores siguen pasando).
* **Negativas / Costos:** el contorno depende del margen transparente de cada textura (≈ 4 px arriba); un alimento dibujado hasta el borde de su imagen tendría el contorno cortado. Cada alimento con contorno visible hace 9 lecturas de textura por píxel, aceptable para 6 alimentos.
