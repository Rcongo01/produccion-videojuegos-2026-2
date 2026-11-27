# Informe de pruebas · Guía 10

* **Proyecto:** Mi Plato Saludable · Godot 4.7.2 · GdUnit4 6.2.2
* **Fecha:** 2026-10-29
* **Ejecución:** panel **GdUnit** del editor (*Run All Tests*) o por consola:

```bash
godot --path . -s -d res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests -c
```

## Resumen

| Ejecución | Casos | Pasan | Fallan | Errores | Evidencia |
|---|---|---|---|---|---|
| 1 · Antes de corregir | 49 | 45 | 1 | 3 | `doc/qa/gdunit_ejecucion_1_antes.txt` |
| 2 · Después de corregir | 49 | **49** | 0 | 0 | `doc/qa/gdunit_ejecucion_2_despues.txt` |

## Suites

| Suite | Tipo | Casos | Qué prueba |
|---|---|---|---|
| `tests/test_global_manager.gd` | Unitaria (UNI) | 11 | Mejor estrella (`get_best_bonus`, equivalente a `get_best_coupon`), caso límite subtotal = mínimo, reglas del plato, guardado y carga, archivos dañados |
| `tests/test_player_name.gd` | Unitaria | 9 | Validación del nombre: espacios, números, tildes y ñ, máximo 14 letras, avatar desconocido |
| `tests/test_lunchbox_rules.gd` | Unitaria | 18 | Catálogos (Resources), total, reglas de pedidos, estrellas, misión por días, diploma |
| `tests/test_food_item_fsm.gd` | Unitaria | 6 | Transiciones permitidas y prohibidas de la máquina de estados del alimento |
| `tests/test_eventbus_integration.gd` | Integración (INT) | 4 | `bonus_obtained`, `ingredient_selected` → `lunchbox_total_changed`, `food_placed` → `placement_evaluated` |
| `tests/test_system_flow.gd` | Sistema (SIS) | 1 | Minijuego → estrella guardada → reabrir → Lonchera Express → resumen consume la estrella |

## Casos de la guía

| ID | Caso | Prueba | Resultado |
|---|---|---|---|
| UNI-01 | La mejor estrella válida se elige y una que exige más puntos se descarta | `test_selects_highest_value_bonus` | ✅ |
| UNI-02 | Sin estrellas válidas devuelve vacío | `test_returns_empty_when_no_bonus_valid` | ✅ |
| UNI-03 | Caso límite: subtotal igual al mínimo | `test_bonus_applies_when_subtotal_equals_minimum` | ✅ |
| INT-01 | El minijuego emite `bonus_obtained` y el `GlobalManager` la guarda | `test_bonus_obtained_is_registered_and_saved` | ✅ |
| SIS-01 | Ganar → guardar → reabrir → usar la estrella | `test_minigame_star_is_saved_reloaded_and_consumed` | ✅ |

## Aislamiento

* Las pruebas unitarias crean su propio `GlobalManager` con `.new()` (no corre `_ready`).
* Ninguna prueba escribe en `user://save_data.json`: cada suite usa su propio `save_path` y lo borra en `after_test()`.
* Las de integración guardan y restauran el estado del Autoload.
* `auto_free()` libera los nodos: **0 orphans**.

## Pruebas manuales (complemento)

| Prueba | Resultado |
|---|---|
| Primera vez: pide nombre y avatar; "1234" deshabilita *¡A jugar!* | ✅ |
| Día 1 superado desbloquea el Día 2; Día 3 entrega el diploma | ✅ |
| *Borrar progreso* vuelve a la bienvenida | ✅ |
| Exportación Web sigue funcionando (las pruebas y GdUnit4 se excluyen) | ✅ |

## Guía 11 · Agente autónomo

| Suite | Tipo | Casos | Qué prueba |
|---|---|---|---|
| `tests/test_platito_helper.gd` | Unitaria + integración | 13 | `handle_click()` compartido, reglas de `is_valid_target`, energía, colores por estado y el agente completando una pista solo |

## Guía 12 · Shaders

| Suite | Tipo | Casos | Qué prueba |
|---|---|---|---|
| `tests/test_shader_effects.gd` | Unitaria + sistema | 7 | Compilación y `uniform` de los 3 shaders, efectos por estado, Reto 1, materiales independientes y resplandor del plato en la escena real |

## Guía 13 · Cámaras

| Suite | Tipo | Casos | Qué prueba |
|---|---|---|---|
| `tests/test_school_cameras.gd` | Sistema (escena real) | 7 | Una cámara habilitada, cambio con los botones, cámaras que siguen moviéndose ocultas, movimiento vertical, límites, alimentos escondidos y final con estrellas |

## Guía 14 · Exportación

| Suite | Tipo | Casos | Qué prueba |
|---|---|---|---|
| `tests/test_export_presets.gd` | Configuración | 4 | Presets Windows y Web, `.exe` con paquete incrustado, Web sin hilos ni aislamiento, exclusión de pruebas y documentación, versión 1.0.0 |

**Total del proyecto (v1.0.0): 80 casos · 80 pasan** (`doc/qa/gdunit_ejecucion_3_version_1_0.txt`).

### Pruebas de las versiones exportadas

| Prueba | Resultado |
|---|---|
| `MiPlatoSaludable.exe` es un ejecutable PE32+ x86-64 | ✅ |
| El paquete exportado con el preset de Windows arranca fuera del editor | ✅ |
| Web en Google Chrome: bienvenida, nombre, menú, cámaras CAM 01/02/03 | ✅ |
| Web: el progreso se conserva al recargar la página | ✅ |
| Doble clic en el `.exe` en un PC con Windows | Pendiente (hacerlo antes de entregar) |

