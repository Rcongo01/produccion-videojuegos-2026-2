# Sesión de depuración 1 · La carga se detiene con `"bonuses": null` (Issue #1)

* **Fecha:** 2026-10-28
* **Herramienta:** depurador de línea de comandos de Godot (`-d` = depurador local, `-b` = punto de interrupción)
* **Síntoma:** un jugador con el archivo de guardado dañado perdió su récord: al abrir el juego `best_score` volvía a 0.

## Reproducción

Archivo `user://debug_issue1.json` con el contenido `{"bonuses": null, "best_score": 90}` y un script temporal (`res://zz_tester.gd`, cargado como Autoload solo para la sesión, no se sube al repositorio) que llama `GlobalManager.load_progress()`.

```bash
godot --path . -d -b res://src/core/global_manager.gd:662
```

Comandos usados: `bt` (pila de llamadas), `lv` (variables locales), `p <expresión>` (imprimir), `n` (siguiente línea), `c` (continuar).

## Transcripción

```text
Historial de navegación: ["res://src/scenes/welcome/welcome_panel.tscn"]

Debugger Break, Reason: 'Breakpoint'
*Frame 0 - res://src/core/global_manager.gd:662 in function 'load_progress'
Enter "help" for assistance.
debug> *Frame 0 - res://src/core/global_manager.gd:662 in function 'load_progress'
 Frame 1 - res://zz_tester.gd:9 in function '_ready'
debug> file: <FileAccess#-9223371973856327863>
data: { "bonuses": <null>, "best_score": 90.0 }
loaded_name: <null>
loaded_avatar: <null>
loaded_levels: <null>
loaded_settings: <null>
debug> {
"best_score": 90.0,
"bonuses": null
}
debug> null
debug> SCRIPT ERROR: Unable to iterate on object of type 'Nil'.
          at: load_progress (res://src/core/global_manager.gd:662)
          GDScript backtrace (most recent call first):
              [0] load_progress (res://src/core/global_manager.gd:662)
              [1] _ready (res://zz_tester.gd:9)

Debugger Break, Reason: 'Unable to iterate on object of type 'Nil'.'
*Frame 0 - res://src/core/global_manager.gd:662 in function 'load_progress'
Enter "help" for assistance.
debug> *Frame 0 - res://src/core/global_manager.gd:662 in function 'load_progress'
 Frame 1 - res://zz_tester.gd:9 in function '_ready'
debug> 
Debugger Break, Reason: 'Breakpoint'
*Frame 0 - res://zz_tester.gd:10 in function '_ready'
Enter "help" for assistance.
debug> best_score cargado = 0
```

## Análisis

* `lv` muestra que el JSON se leyó bien: `data = { "bonuses": <null>, "best_score": 90.0 }`.
* `p data.get("bonuses", [])` devuelve `null`: el valor por defecto `[]` solo se usa cuando la clave **no existe**; aquí existe y vale `null`.
* Al ejecutar la línea 662 (`for bonus in data.get("bonuses", [])`) el motor lanza *Unable to iterate on object of type 'Nil'* y la función termina: las líneas siguientes (récord, ajustes, jugador) nunca se ejecutan. Por eso el récord queda en 0.

## Corrección

Cada campo se valida por separado (`if loaded_bonuses is Array`) y los números pasan por `_to_int()`. Prueba que lo cubre: `test_load_progress_survives_null_bonuses`. Commit `fix: validate each field when loading the saved progress (#1, #2)`.
