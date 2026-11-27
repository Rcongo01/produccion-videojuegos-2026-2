# Sesión de depuración 3 · Un alimento rechazado sin bandeja rompe la partida (Issue #4)

* **Fecha:** 2026-10-29
* **Síntoma:** la prueba `test_rejected_returns_to_available` falla con *Invalid access to property or key 'global_position' on a base object of type 'Nil'*.

## Reproducción

Script temporal: crea un `FoodItem` suelto (sin bandeja, como en una prueba o si la bandeja se libera antes), lo lleva por `DISPONIBLE → ARRASTRANDO → RECHAZADO → DISPONIBLE`.

```bash
godot --path . -d -b res://src/scenes/plate_process/plate_game/food_item.gd:218
```

## Transcripción

```text
Historial de navegación: ["res://src/scenes/welcome/welcome_panel.tscn"]

Debugger Break, Reason: 'Breakpoint'
*Frame 0 - res://src/scenes/plate_process/plate_game/food_item.gd:218 in function 'animate_back_to_tray'
Enter "help" for assistance.
debug> *Frame 0 - res://src/scenes/plate_process/plate_game/food_item.gd:218 in function 'animate_back_to_tray'
 Frame 1 - res://src/scenes/plate_process/plate_game/food_item.gd:187 in function 'play_transition_animation'
 Frame 2 - res://src/scenes/plate_process/plate_game/food_item.gd:74 in function 'change_state'
 Frame 3 - res://zz_tester.gd:12 in function '_ready'
debug> null
debug> 1
debug> 4
debug> SCRIPT ERROR: Invalid access to property or key 'global_position' on a base object of type 'Nil'.
          at: animate_back_to_tray (res://src/scenes/plate_process/plate_game/food_item.gd:218)
          GDScript backtrace (most recent call first):
              [0] animate_back_to_tray (res://src/scenes/plate_process/plate_game/food_item.gd:218)
              [1] play_transition_animation (res://src/scenes/plate_process/plate_game/food_item.gd:187)
              [2] change_state (res://src/scenes/plate_process/plate_game/food_item.gd:74)
              [3] _ready (res://zz_tester.gd:12)

Debugger Break, Reason: 'Invalid access to property or key 'global_position' on a base object of type 'Nil'.'
*Frame 0 - res://src/scenes/plate_process/plate_game/food_item.gd:218 in function 'animate_back_to_tray'
Enter "help" for assistance.
debug> 
Debugger Break, Reason: 'Breakpoint'
*Frame 0 - res://src/scenes/plate_process/plate_game/food_item.gd:75 in function 'change_state'
Enter "help" for assistance.
debug> estado final = 1
ERROR: Tween (bound to /root/ZzTester/FoodItem): started with no Tweeners.
   at: step (scene/animation/tween.cpp:366)
```

## Análisis

* `bt` muestra el camino completo de la máquina de estados: `change_state` (línea 74) → `play_transition_animation` (187) → `animate_back_to_tray` (218).
* `p home_tray` imprime `null`; `previous_state` = 4 (`RECHAZADO`) y `current_state` = 1 (`DISPONIBLE`).
* La animación de regreso supone que siempre hay bandeja. El error detiene la función y el `Tween` queda vacío (*Tween started with no Tweeners*).

## Corrección

```gdscript
var target: Vector2 = home_tray.global_position if is_instance_valid(home_tray) else global_position
```

Commit `fix: rejected food without a tray no longer crashes (#4)`.

## Advertencias del compilador vistas en las sesiones

Al iniciar con `-d` el motor también mostró estas advertencias (se corrigieron en `refactor: fix compiler warnings found while debugging`):

```text
WARNING: The local variable "points" is shadowing an already-declared variable at line 133 in the current class.
     at: GDScript::reload (res://src/core/global_manager.gd:439)
WARNING: The function "sanitize_player_name()" is a static function but was called from an instance. Instead, it should be directly called from the type: "res://src/core/global_manager.gd.sanitize_player_name()".
     at: GDScript::reload (res://src/scenes/welcome/welcome_panel.gd:78)
WARNING: The function "is_valid_player_name()" is a static function but was called from an instance. Instead, it should be directly called from the type: "res://src/core/global_manager.gd.is_valid_player_name()".
     at: GDScript::reload (res://src/scenes/welcome/welcome_panel.gd:79)
```

* `points` se renombró a `lunch_points` (ocultaba la propiedad `points` del `GlobalManager`).
* `welcome_panel.gd` llama las funciones estáticas desde el script (`GM.sanitize_player_name`) y no desde la instancia del Autoload.
* Las advertencias *"signal declared but never explicitly used"* del `EventBus` se dejan: es lo esperado en un bus de eventos, las señales se emiten desde otros scripts.
