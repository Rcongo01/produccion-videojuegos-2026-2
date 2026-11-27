# Registro de depuración · Guía 10

Bitácora de los problemas encontrados al aplicar pruebas y depuración a *Mi Plato Saludable*. Cada entrada sigue el método de la guía: **síntoma → hipótesis → herramienta → evidencia → causa → corrección → verificación**.

| Fecha | Problema | Herramienta | Evidencia | Corrección | Verificación |
|---|---|---|---|---|---|
| 2026-10-28 | Récord en 0 con `"bonuses": null` (#1) | `-d -b global_manager.gd:662`, `lv`, `p` | [sesión 1](doc/qa/sesiones_depuracion/sesion_01_carga_bonuses_null.md) | Validar cada campo al cargar | `test_load_progress_survives_null_bonuses` ✅ |
| 2026-10-28 | Ajustes no cargan con `groups_learned` de texto (#2) | GdUnit4 (Godot Runtime Error) | `doc/qa/gdunit_ejecucion_1_antes.txt` | `is Array` + filtro de tipos | `test_load_progress_survives_wrong_types` ✅ |
| 2026-10-28 | Lonchera vacía con 1 estrella (#3) | `-d -b global_manager.gd:423`, `n`, `p stars` | [sesión 2](doc/qa/sesiones_depuracion/sesion_02_lonchera_vacia.md) | `var stars := 0` | `test_empty_lunchbox_gets_no_stars` ✅ |
| 2026-10-29 | Error al regresar un alimento sin bandeja (#4) | `-d -b food_item.gd:218`, `bt`, `p home_tray` | [sesión 3](doc/qa/sesiones_depuracion/sesion_03_alimento_sin_bandeja.md) | `is_instance_valid(home_tray)` | `test_rejected_returns_to_available` ✅ |
| 2026-10-29 | Advertencia: `points` oculta una propiedad | Advertencias del compilador (`-d`) | sesión 3 | Renombrar a `lunch_points` | Sin advertencia al iniciar |
| 2026-10-29 | Advertencia: función estática llamada desde instancia | Advertencias del compilador (`-d`) | sesión 3 | `const GM := preload(...)` en `welcome_panel.gd` | Sin advertencia al iniciar |

## Lo que aprendí

* Un error con mensaje (#1, #2, #4) se encuentra rápido con `bt`: la pila dice exactamente qué línea y qué llamada lo causó.
* Un error de **lógica** (#3) no da mensaje. Ahí sirve escribir primero la prueba con el valor correcto y luego usar `n` y `p` para ver en qué línea el valor se aleja de la regla.
* Los datos que vienen de afuera (el archivo de guardado) no se pueden suponer correctos: hay que validar el tipo de cada campo.
