# Registro de Decisión de Arquitectura (ADR)

## ADR-012: Exportación a Windows y Web

* **Estado:** Aprobado
* **Fecha:** 2026-11-24
* **Autor:** Ronaldo Congo Cancelado

### Contexto

La entrega final pide un ejecutable y la publicación en itch.io. El juego usa el renderizador *Compatibility*, guarda el progreso en `user://` e incluye GdUnit4 y pruebas que no deben llegar al jugador.

### Decisión

* **Windows Desktop** x86_64, versión sin depuración, con el paquete **incrustado** en el `.exe` (un solo archivo fácil de entregar y de abrir).
* **Web** sin hilos y sin cabeceras de aislamiento de origen, para que funcione en itch.io sin configurar el servidor.
* Filtro de exclusión común: `tests/*`, `addons/gdUnit4/*`, `reports/*`, `doc/*`, `*.md`.
* `config/version = 1.0.0`, visible en Créditos; tag `v1.0.0`.
* La configuración de exportación se valida con una prueba automatizada.
* `build/` no se versiona: los ejecutables se entregan como ZIP (y en Drive si la plataforma no acepta su tamaño).

### Consecuencias

* **Positivas:** el niño solo hace doble clic; la versión Web abre en cualquier navegador; las pruebas no aumentan el tamaño del juego.
* **Negativas / Costos:** el `.exe` pesa ≈ 112 MB (casi todo es el motor) y no está firmado, por lo que Windows SmartScreen puede pedir confirmación; sin `rcedit` el ejecutable conserva el ícono de Godot.
