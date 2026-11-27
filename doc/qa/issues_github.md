# Incidencias registradas (formato de GitHub Issues)

Las cuatro incidencias se encontraron con las pruebas automatizadas y el depurador de la Guía 10. Cada una tiene su commit de corrección y una prueba que evita que vuelva.

| # | Título | Severidad | Prioridad | Encontrada con | Prueba | Estado |
|---|---|---|---|---|---|---|
| 1 | La carga del progreso se detiene si `bonuses` es `null` | Alta | Alta | GdUnit4 + sesión 1 | `test_load_progress_survives_null_bonuses` | Cerrada |
| 2 | `groups_learned` con un tipo inválido interrumpe la carga | Media | Alta | GdUnit4 | `test_load_progress_survives_wrong_types` | Cerrada |
| 3 | Una lonchera vacía recibe 1 estrella | Media | Media | GdUnit4 + sesión 2 | `test_empty_lunchbox_gets_no_stars` | Cerrada |
| 4 | Alimento rechazado sin bandeja produce error | Baja | Media | GdUnit4 + sesión 3 | `test_rejected_returns_to_available` | Cerrada |

---

## Issue #1 · La carga del progreso se detiene si `bonuses` es `null`

**Etiquetas:** `bug`, `persistencia`, `severidad: alta`

**Pasos para reproducir**
1. Cerrar el juego.
2. Editar `user://save_data.json` y dejar `"bonuses": null`.
3. Abrir el juego.

**Resultado esperado:** se ignora el campo dañado y se conservan el récord, los ajustes y el jugador.
**Resultado obtenido:** `SCRIPT ERROR: Unable to iterate on object of type 'Nil'` en `global_manager.gd:662`; el récord vuelve a 0.
**Causa:** `data.get("bonuses", [])` devuelve `null` cuando la clave existe con ese valor.
**Corrección:** validar el tipo de cada campo (`is Array`, `is Dictionary`) y convertir números con `_to_int()`.

## Issue #2 · `groups_learned` con un tipo inválido interrumpe la carga

**Etiquetas:** `bug`, `persistencia`

**Pasos:** guardar `"groups_learned": "cereales"` (texto en vez de lista) y abrir el juego.
**Esperado:** lista vacía y el resto de la carga normal.
**Obtenido:** `Invalid call. Nonexistent function 'filter' in base 'String'` en `global_manager.gd:677`; los ajustes no se cargan (`show_hints` seguía en `true`).
**Corrección:** `if loaded_groups is Array` y filtrar solo textos que sean grupos válidos.

## Issue #3 · Una lonchera vacía recibe 1 estrella

**Etiquetas:** `bug`, `reglas del juego`

**Pasos:** iniciar el Día 1, no elegir nada y dejar que el tiempo llegue a 0.
**Esperado:** 0 estrellas (las 3 estrellas son: completa, cumple el pedido, sin ultraprocesados).
**Obtenido:** 1 estrella (`var stars := 1`).
**Corrección:** empezar en 0 y sumar la primera estrella solo si la lonchera está completa.

## Issue #4 · Alimento rechazado sin bandeja produce error

**Etiquetas:** `bug`, `fsm`

**Pasos:** crear un `FoodItem` sin `home_tray` y llevarlo de `RECHAZADO` a `DISPONIBLE`.
**Esperado:** el alimento se queda en su lugar.
**Obtenido:** `Invalid access to property or key 'global_position' on a base object of type 'Nil'` en `food_item.gd:218`.
**Corrección:** `is_instance_valid(home_tray)` antes de usarla.
