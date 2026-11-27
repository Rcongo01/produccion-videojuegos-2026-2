# Guía 12 · Shaders 2D: contorno, distorsión y resplandor

**Etapa del proyecto:** `lab-12` · tag `lab-12-final`

## Qué se ve en el juego

| Efecto | Cuándo aparece | Qué le comunica al niño |
|---|---|---|
| **Contorno amarillo** | El puntero está sobre un alimento que se puede tomar | "Este lo puedes arrastrar" |
| **Contorno del color del grupo** (más grueso) | Puntero encima de un alimento con la pista completa | Refuerza el color del grupo que ya descubrió |
| **Contorno rojo** | El alimento fue rechazado (grupo equivocado) | "Ese no era su grupo" |
| **Onda** | Mientras se arrastra el alimento | El alimento "está en camino" |
| **Resplandor del plato** (Reto 2) | Mientras haya un alimento arrastrándose | "Suéltalo en el plato" |

## Equivalencias con la guía

| Guía (Pizza Rush) | Proyecto | Archivo |
|---|---|---|
| `src/shaders/pizza_outline.gdshader` | `food_outline.gdshader` (mismo algoritmo de 8 muestras, `discard`) | `src/shaders/` |
| `src/shaders/pizza_heat.gdshader` | `food_wave.gdshader` (`sin(UV.y * wave_frequency + TIME * wave_speed)` desplaza `UV.x`) | `src/shaders/` |
| `OutlineSprite` hijo del sprite, `z_index` negativo, escala 1.01 | Igual, escala **1.02** | `food_item.tscn` |
| `heat_material = sprite.material; sprite.material = null` | `wave_material = sprite.material; sprite.material = null` | `food_item.gd` |
| `_refresh_effects()` | Igual | `food_item.gd` |
| `is_interactable()`: CONGELADA, DISPONIBLE, COCINANDO, LISTA | `DISPONIBLE` (el único estado en que el niño puede tomar el alimento) | `food_item.gd` |
| Distorsión solo en `COCINANDO` | Onda solo en `ARRASTRANDO` | |
| `_refresh_effects()` en `_on_mouse_entered/exited` y en `change_state()` | Igual, y también al completar la pista | |
| Reto 1: color y grosor por estado | `_update_outline_style()`: amarillo 4 / color del grupo 5 / rojo 5 | `food_item.gd` |
| Reto 2: glow del horno | `plate_glow.gdshader` en `Plate/PlateGlow` (`ColorRect`), visible mientras haya un alimento en `ARRASTRANDO` | `plate.gd`, `plate_game_main.gd` |

## Cómo funciona cada shader

**Contorno.** Para cada píxel transparente, el shader mira 8 vecinos a `outline_size` píxeles de distancia (`TEXTURE_PIXEL_SIZE * outline_size`). Si alguno es visible (`alfa > 0`), ese píxel está justo afuera de la silueta y se pinta con `outline_color`; todo lo demás se descarta con `discard`. Por eso el sprite auxiliar va **detrás** del original: solo aporta el borde.

**Onda.** No mueve el alimento: cambia **dónde se lee** la textura. Cada fila (`UV.y`) se desplaza en X según una onda seno que avanza con `TIME`.

**Resplandor.** No usa textura: con `distance(UV, vec2(0.5))` calcula qué tan lejos del centro está cada píxel del rectángulo y con dos `smoothstep` forma un anillo justo en el borde del plato. La intensidad late con `sin(TIME * pulse_speed)`; GDScript solo lo muestra u oculta.

## Problemas encontrados

* **Todos los contornos cambiaban de color a la vez.** El `ShaderMaterial` del contorno es un sub-recurso de `food_item.tscn` y todas las instancias lo **compartían**: al poner rojo el contorno de un alimento rechazado, se ponían rojos todos. Solución: `resource_local_to_scene = true` en ese material (cada alimento recibe su copia). El material de la onda sí se comparte, porque no cambia por alimento.
* **El contorno de la guía (1 píxel, escala 1.01) casi no se veía** en texturas de 128 px reducidas al 62 %. Se probó escala 1.06 (quedaba un hueco oscuro entre el alimento y el borde) y se dejó escala 1.02 con grosor 4–5 texeles.
* **El resplandor se apagaba al aparecer un alimento nuevo** mientras el niño arrastraba otro. Se cambió la condición: brilla si **algún** alimento está en `ARRASTRANDO`.

## Pruebas

`tests/test_shader_effects.gd` (7 casos): los shaders compilan y exponen sus `uniform`, los efectos empiezan apagados, el contorno aparece solo en estados interactuables, la onda solo al arrastrar, el estilo del Reto 1, materiales independientes por alimento y el resplandor del plato en la escena real. Total del proyecto: **69/69**.
