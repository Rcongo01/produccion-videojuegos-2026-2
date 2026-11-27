# Sesión de depuración 2 · Una lonchera vacía recibe 1 estrella (Issue #3)

* **Fecha:** 2026-10-28
* **Síntoma:** en el Día 1, si el tiempo se acaba sin poner nada en la lonchera, el resultado muestra 1 estrella. La misión dice que las estrellas son: *completa*, *cumple el pedido* y *sin ultraprocesados*.

## Reproducción

Script temporal: inicia el Día 1, vacía la lonchera y llama `GlobalManager.evaluate_lunchbox(0.0)` (lo mismo que hace el juego cuando el tiempo llega a 0).

```bash
godot --path . -d -b res://src/core/global_manager.gd:423
```

## Transcripción

```text
Historial de navegación: ["res://src/scenes/welcome/welcome_panel.tscn"]

Debugger Break, Reason: 'Breakpoint'
*Frame 0 - res://src/core/global_manager.gd:423 in function 'evaluate_lunchbox'
Enter "help" for assistance.
debug> *Frame 0 - res://src/core/global_manager.gd:423 in function 'evaluate_lunchbox'
 Frame 1 - res://zz_tester.gd:7 in function '_ready'
debug> time_left: 0.0
order: (res://src/data/orders/mateo.tres):<Resource#-9223371990096673225>
items: []
met: false
unhealthy: []
complete: false
stars: <null>
lines: <null>
time_bonus: <null>
points: <null>
debug> 
Debugger Break, Reason: 'Breakpoint'
*Frame 0 - res://src/core/global_manager.gd:424 in function 'evaluate_lunchbox'
Enter "help" for assistance.
debug> 
Debugger Break, Reason: 'Breakpoint'
*Frame 0 - res://src/core/global_manager.gd:426 in function 'evaluate_lunchbox'
Enter "help" for assistance.
debug> 
Debugger Break, Reason: 'Breakpoint'
*Frame 0 - res://src/core/global_manager.gd:428 in function 'evaluate_lunchbox'
Enter "help" for assistance.
debug> false
debug> 0
debug> 1
debug> estrellas = 1
```

## Análisis

* En la línea 423 `items` es `[]`, `complete` es `false` y `met` es `false`.
* Después de avanzar con `n`, `p stars` imprime `1`: la variable empieza en `var stars := 1`, es decir, una estrella **por entregar**, sin mirar si la lonchera tiene algo.
* Es un error de **lógica** (no hay mensaje de error): solo se ve comparando el valor con la regla del juego. Por eso se escribió primero la prueba `test_empty_lunchbox_gets_no_stars`, que falló (`Expecting: 0 but was 1`).

## Corrección

`var stars := 0` y la primera estrella se gana solo si la lonchera está completa. Commit `fix: an empty lunchbox no longer earns a star (#3)`.
