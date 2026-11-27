# Guía 10 · Depuración, Pruebas Unitarias y Aseguramiento de Calidad

**Etapa del proyecto:** `lab-10` · tags `lab-10-final` y `v0.9.0-beta`

## Lo que se arregló en el juego

* **Bienvenida:** la primera vez el juego pide el **nombre** (validado: solo letras, 2 a 14) y un **avatar** (8 animales). Desde ese momento Nutri, el plato, el minijuego y la lonchera llaman al niño por su nombre.
* **Lonchera Express con objetivo claro:** ahora es una **misión de 3 días**. Cada día tiene niños, tiempo y una **meta de estrellas** visible con una barra. Superar el día desbloquea el siguiente; el Día 3 entrega un **diploma** con el nombre del niño.
* Las 3 estrellas de cada lonchera se explican en pantalla: **completa**, **cumple el pedido**, **sin ultraprocesados**.

| Día | Niños | Tiempo por niño | Meta |
|---|---|---|---|
| 1 · Aprendiz | 3 | 50 s | 6 ★ |
| 2 · Ayudante | 4 | 40 s | 9 ★ |
| 3 · Chef | 5 | 30 s | 12 ★ |

Los días son `LevelData` (`Resource`), igual que los alimentos de la Guía 9.

## Equivalencias con la guía

| Guía | Proyecto |
|---|---|
| `get_best_coupon(subtotal)` | `get_best_bonus(subtotal)` |
| cupones `{value, minimum_purchase}` | estrellas `{value, minimum_score}` |
| UNI-01 / INT-01 / SIS-01 | ver `TEST_REPORT.md` |
| Registro de depuración | `registro_depuracion.md` + `doc/qa/sesiones_depuracion/` |
| Issues de GitHub | `doc/qa/issues_github.md` |
| Backlog | `BACKLOG.md` |

## Cómo ejecutar las pruebas

1. Abrir el proyecto en Godot 4.7.2. Verificar en *Proyecto → Configuración → Plugins* que **gdUnit4** esté activo.
2. Abrir el panel **GdUnit** (abajo a la izquierda, junto a *Sistema de archivos*).
3. Clic derecho en la carpeta `tests` → **Run Tests**. Resultado esperado: **49/49**.

Por consola:

```bash
godot --path . -s -d res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests -c
```

## Depuración

Además del depurador del editor (puntos de interrupción con clic en el margen, panel *Depurador → Pila / Variables*), se usó el depurador de consola:

```bash
godot --path . -d -b res://src/core/global_manager.gd:423
```

Comandos: `bt` pila, `lv` variables locales, `mv` variables del objeto, `p <expresión>`, `n` siguiente línea, `s` entrar, `c` continuar. Las transcripciones reales están en `doc/qa/sesiones_depuracion/`.

## Retos

* **Reto 1:** pruebas de casos límite y negativos (subtotal = mínimo, nombre vacío, transiciones prohibidas, una estrella menos que la meta).
* **Reto 2:** prueba de sistema con escenas reales (`scene_runner`).
* **Reto 3:** cada bug con su issue, su prueba y su commit `fix: ... (#n)`.
