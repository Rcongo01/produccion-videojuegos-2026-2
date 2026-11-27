# Registro de Decisión de Arquitectura (ADR)

## ADR-008: Pruebas automatizadas con GdUnit4 y aislamiento del progreso

* **Estado:** Aprobado
* **Fecha:** 2026-10-29
* **Autor:** Ronaldo Congo Cancelado

### Contexto

Con la misión por días, el perfil del jugador y la persistencia, las reglas del juego crecieron y ya no era posible revisarlas todas a mano en cada cambio. La Guía 10 pide pruebas unitarias, de integración y de sistema, depuración con evidencia y registro de incidencias.

### Decisión

* Se usa **GdUnit4 6.2.2** (MIT) en `addons/gdUnit4`, con el plugin activo para el panel del editor.
* Las pruebas viven en `tests/` (fuera de `src/`), una suite por responsabilidad.
* Las funciones de reglas que no dependen de la escena (`sanitize_player_name`, `is_valid_player_name`, `date_text`) son `static` para probarlas sin instanciar nada.
* `GlobalManager` tiene `save_path` configurable: cada prueba usa su propio archivo y lo borra; nunca se toca el progreso real.
* Las pruebas unitarias crean un `GlobalManager` con `.new()`; las de integración usan los Autoloads reales y restauran su estado.
* Cada corrección de un bug va acompañada de la prueba que lo detecta, en commits separados (`test:` y `fix: ... (#n)`).
* `addons/gdUnit4/*`, `tests/*` y `reports/*` se excluyen de la exportación.

### Consecuencias

* **Positivas:** 49 casos en segundos; los 4 defectos encontrados no pueden volver sin que falle una prueba; la exportación no crece.
* **Negativas / Costos:** el repositorio incluye el addon (≈ 2 MB); las pruebas de escena dependen de rutas de nodos y deben actualizarse si cambia la interfaz.
