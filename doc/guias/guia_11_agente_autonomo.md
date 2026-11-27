# Guía 11 · Agentes autónomos: percepción, decisión y acción mediante FSM

**Etapa del proyecto:** `lab-11` · tag `lab-11-final`

## La idea: Platito, el ayudante de las pistas

La guía agrega a Pizza Rush un ayudante que acelera las pizzas congeladas o en el horno. En *Mi Plato Saludable* el equivalente es **Platito**, un platico volador que vive en la partida **Armar mi plato**:

* Vuela por la mesa y **gira un sensor** (`RayCast2D`, se ve como un haz de luz) buscando alimentos.
* Cuando el rayo encuentra un alimento que **todavía no tiene pista**, vuela hacia él.
* Al llegar lo toca **3 veces**: cada toque pinta un tercio del **anillo de pista** con el color del grupo del plato; al tercero aparece el nombre del grupo (por ejemplo, *Lácteos*).
* Cada toque y cada segundo de vuelo gastan **energía**. Sin energía se pone gris y descansa hasta recargarse.
* El niño puede pedir la misma pista con **clic derecho**: jugador y ayudante usan la misma función `handle_click()`.

Platito **no ubica los alimentos**: solo da pistas. El aprendizaje sigue siendo del niño. Si el niño apaga *Pistas* en Ajustes, Platito no aparece.

## Equivalencias con la guía

| Guía (Pizza Rush) | Proyecto | Archivo |
|---|---|---|
| `PizzaHelper.tscn` (`Node2D`) | `platito_helper.tscn` (`PlatitoHelper`) | `src/scenes/plate_process/plate_game/` |
| `Sprite` con `hframes = 2` | Hoja `platito_sheet.png` (alas arriba / abajo), `hframes = 2` | `assets/platito_sheet.png` |
| `RayCast2D` | Igual; `collision_mask = 2` (capa **alimentos**), `target_position = (900, 0)` | `platito_helper.tscn` |
| `EnergyBar` (`ProgressBar`, sin porcentaje) | Igual, encima del sprite, con `StyleBoxFlat` verde → rojo | |
| `enum AgentState {BUSCANDO, MOVIENDOSE, INTERACTUANDO, SIN_ENERGIA}` | Igual | `platito_helper.gd` |
| Colores amarillo / azul / amarillo claro / gris | Iguales (sprite blanco para que el `modulate` se lea limpio) | `transition_state()` |
| `is_valid_target(pizza)`: CONGELADA o COCINANDO | `is_valid_target(food)`: `DISPONIBLE`, sin pista completa y **alcanzable** | |
| `pizza.handle_click()` acelera el temporizador | `food.handle_click()` revela un tercio de la pista | `food_item.gd` |
| `process_congelada/cocinando`: `if mouse_over and Input.is_action_just_pressed("interact")` | `process_disponible`: `if mouse_over and Input.is_action_just_pressed("hint")` (clic derecho) | `food_item.gd`, `project.godot` |
| `pizza.interact_agent()` | `food.interact_agent()` → `handle_click()` | `food_item.gd` |
| `sprite.frame = 1 - sprite.frame` al interactuar | Igual (además aletea al volar) | |
| `energy_drain`, `energy_cost`, `energy_regen` | Iguales (3, 10, 20) | |
| `pizza_rush_main.tscn` instancia el agente | `plate_game_main.tscn` instancia `PlatitoHelper` | |

## Diagrama de estados

```
             el rayo ve un alimento sin pista y hay energía
  BUSCANDO ─────────────────────────────────────────────▶ MOVIENDOSE
     ▲  ▲                                                    │
     │  └──────────── el objetivo ya no es válido ───────────┤ llegó a interact_distance
     │                                                       ▼
     │  energía llena                                  INTERACTUANDO ── toque cada 0,6 s
     │                                                       │
  SIN_ENERGIA ◀──────────── energía = 0 (desde cualquier estado activo)
```

## Percepción → decisión → acción

| Etapa | Dónde | Qué hace |
|---|---|---|
| Percepción | `RayCast2D` + `get_collider()` | Informa **qué** toca el rayo; no decide nada |
| Decisión | `is_valid_target()` + la FSM | Reglas: está en la mesa, le falta pista, se puede alcanzar y hay energía |
| Acción | `interact_agent()` | La misma lógica que el clic derecho del jugador |

## Adaptaciones al juego

* **El personaje no gira con el sensor.** En la guía el sprite rota con el rayo (es un cursor). Platito es un personaje: vuela derecho y lo que gira es el haz de luz que dibuja el rayo.
* **Capa de física "alimentos".** Los alimentos están en la capa 2 y el rayo solo mira esa capa, así no lo bloquean otros objetos. Un alimento ya ubicado en el plato sale de la capa (`collision_layer = 0`).
* **Zona de vuelo** (`play_area`): Platito no entra al panel de información.
* **Pausa y fin:** se detiene con la ayuda abierta y al terminar la partida (`stop()`).

## Reto opcional: experimentar con los parámetros

Se midió con una simulación de 60 s de juego (misma semilla aleatoria, 6 alimentos en la mesa; cuando un alimento recibe la pista completa se reinicia, como si el niño lo ubicara y llegara otro).

| Configuración | `speed` | `scan_speed` | `interact_distance` | `energy_drain` | `energy_regen` | Pistas completas | Toques | Tiempo descansando |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| A · Valores de la guía | 120 | 3 | 60 | 3 | 20 | 13 | 39 | 34,8 s |
| B · Más rápido | 180 | 4 | 70 | 4 | 20 | 13 | 39 | 36,2 s |
| C · Lento y ahorrador | 90 | 2 | 50 | 2 | 15 | 9 | 29 | 38,8 s |
| D · Más alcance y recuperación | 120 | 3 | 90 | 3 | 30 | **16** | 49 | 29,6 s |
| E · Sensor rápido | 150 | 5 | 60 | 3 | 25 | 15 | 47 | 32,1 s |
| F · Gasta el doble | 120 | 3 | 60 | 6 | 20 | 12 | 38 | 35,4 s |

**Conclusiones**

* La **energía** es el límite principal: con los valores de la guía Platito pasa más de la mitad del tiempo descansando. Por eso volar más rápido (B) no da más pistas: llega antes, pero se cansa antes.
* `interact_distance` y `energy_regen` (D) son los que más suben el resultado: menos vuelo y menos descanso.
* `scan_speed` (E) ayuda poco: con 6 alimentos alrededor el rayo los encuentra rápido igual.
* Parámetros de **percepción**: `scan_speed`, `ray_length`. De **decisión**: `energy_cost` (decide si vale la pena ir), las reglas de `is_valid_target`. De **ejecución**: `speed`, `interact_distance`, `interact_cooldown`, `energy_drain`, `energy_regen`.
* Se dejaron los valores de la guía: dar 13 pistas por minuto ya es mucha ayuda para un niño; más ayuda haría el juego demasiado fácil.

## Pruebas

`tests/test_platito_helper.gd` (13 casos): reglas de `is_valid_target`, interacción compartida, energía, colores por estado y una **prueba de integración** en la que el agente, sin ayuda, encuentra un alimento real, se acerca y completa su pista (responde la pregunta 3 de la reflexión). Total del proyecto: **62/62**.
