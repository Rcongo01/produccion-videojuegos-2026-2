<div align="center">

<img src="doc/img/logo.png" width="130" alt="Logo: plato con las 6 divisiones">

# 🍽️ Mi Plato Saludable

### Producción de Videojuegos – Sistemas Interactivos 2026

**Universidad Antonio Nariño (UAN)**<br>
Facultad de Ingeniería de Sistemas y Computación

![Godot](https://img.shields.io/badge/Godot-4.7-478CBF?logo=godotengine&logoColor=white) ![GDScript](https://img.shields.io/badge/GDScript-2.0%20tipado-355570) ![Renderer](https://img.shields.io/badge/Renderer-Compatibility-2e7d32) ![Avance](https://img.shields.io/badge/Avance-Gu%C3%ADa%2014%20de%2014-f2c14e) ![Web](https://img.shields.io/badge/Exportaci%C3%B3n-Web%20%2B%20Windows-e44d26?logo=html5&logoColor=white) ![Versión](https://img.shields.io/badge/Versi%C3%B3n-1.0.0-2e7d32) ![Pruebas](https://img.shields.io/badge/GdUnit4-80%2F80-2e7d32)

</div>

---

## 📝 Descripción del Proyecto

**Mi Plato Saludable** es un juego educativo para niños, desarrollado en **Godot Engine**, que enseña el **Plato saludable de la Familia Colombiana** de las Guías Alimentarias Basadas en Alimentos (GABA) del ICBF.

El plato aparece en el centro con sus **6 grupos de alimentos** y los alimentos alrededor. El niño ubica cada alimento en su grupo: si acierta, el juego le explica **para qué sirve ese grupo**, **por qué es importante** en la alimentación y le muestra **uno de los mensajes oficiales de las Guías Alimentarias**.

Este repositorio es el proyecto integrador del semestre 2026-2: el juego crece guía tras guía siguiendo buenas prácticas de ingeniería de software.

![Mi Plato Saludable](doc/img/mision.jpg)

## 🎮 Cómo se juega

- La primera vez el juego te pide tu **nombre** y un **compañero** (avatar). Desde ahí Nutri te llama por tu nombre.
- **Armar mi plato**: **arrastra** cada alimento hasta su división del plato. La primera vez, una **mano guía** te muestra cómo. Toca **?** para la ayuda.
- ¿Dudas? **Clic derecho** sobre un alimento pinta su anillo con el color de su grupo. **Platito**, el platico volador, también da pistas solo, mientras tenga energía.
- **Lonchera Express · Misión de 3 días**: cada día llegan niños con un pedido y poco tiempo. Toca un compartimento (bebida, fruta, plato principal o snack) y elige un alimento. ¡Ojo con los ultraprocesados y sus sellos negros!
- Cada lonchera gana hasta 3 estrellas: **completa**, **cumple el pedido** y **sin ultraprocesados**. Junta las estrellas de la **meta del día** para desbloquear el siguiente; al superar el Día 3 recibes el **Diploma de Chef de Loncheras Saludables**.
- **Ganar estrellas: Atrapa lo saludable**: atrapa frutas y verduras y esquiva gaseosas y ultraprocesados (3 vidas). Las estrellas suman puntos al plato o a la lonchera.
- **Cámaras del colegio**: mira la cocina, el comedor y la huerta por 3 cámaras que se mueven solas (CAM 01, 02 y 03) y encuentra los 9 alimentos saludables escondidos sin tocar los ultraprocesados.
- **Mis grupos del plato**: álbum de los grupos descubiertos. **Ajustes**: pistas y sonidos. Tu progreso y tus récords se guardan solos.

## 🥗 Los 6 grupos del plato

| Grupo | Color | Para qué sirve |
|---|:---:|---|
| Cereales, raíces, tubérculos y plátanos | 🟨 | Energía para el cuerpo y el cerebro |
| Frutas y verduras | 🟩 | Vitaminas, minerales y fibra |
| Leche y productos lácteos | 🟦 | Calcio y proteína para huesos y dientes |
| Carnes, huevos, leguminosas, frutos secos y semillas | 🟥 | Proteína, hierro y zinc |
| Grasas | 🩷 | Energía concentrada; en poca cantidad |
| Azúcares | 🟪 | Energía rápida; la porción más pequeña |

## 🗺️ Avance por guías de laboratorio

| Guía | Tema | Qué se agregó al juego | Estado |
|:---:|---|---|:---:|
| 1 | Entorno y arquitectura base | Proyecto inicial, estructura `src/` y primer menú. | ✅ |
| 2 | Escenas, nodos y co-localización | Menú y pantalla para conocer los 6 grupos del plato con `.bind()`. | ✅ |
| 3 | Navegación desacoplada (Event Bus) | `EventBus`, orquestador `MainApp`, Configuración y Créditos. | ✅ |
| 4 | Estado global y ButtonNav | `GlobalManager` con los datos del plato; primera versión jugable por botones. | ✅ |
| 5 | Entrada, movimiento y mecánicas | Minijuego *Atrapa frutas y verduras* y estrellas de bonificación. | ✅ |
| 6 | Máquinas de estado y Tweens | El plato interactivo: arrastrar cada alimento a su grupo. | ✅ |
| 7 | Vertical Slice, persistencia y Web | Progreso guardado, diseño final, álbum de grupos y versión Web. | ✅ |
| 8 | Evaluación y mejora de UX | Prueba de uso, Theme con estados, íconos, menú con la mascota Nutri, ayuda, mano guía, sonidos y popup de confirmación. | ✅ |
| 9 | Interfaz dinámica con Resources | *Lonchera Express*: alimentos y pedidos como `Resource`, lista generada por código, lonchera de 4 compartimentos y minijuego *Atrapa lo saludable*. | ✅ |
| 10 | Depuración, pruebas y calidad | Bienvenida con nombre y avatar, misión de 3 días con meta y diploma, 49 pruebas GdUnit4 y 4 defectos corregidos. | ✅ |
| 11 | Agentes autónomos (IA) | *Platito*: ayudante con máquina de estados, `RayCast2D` y energía que busca alimentos y les revela la pista de su grupo. | ✅ |
| 12 | Shaders 2D | Contorno que cambia según el estado del alimento, onda al arrastrar y brillo del plato (`.gdshader`). | ✅ |
| 13 | Cámaras | *Cámaras del colegio*: cocina, comedor y huerta panorámicas con una `Camera2D` cada una, recorridos con Tween y monitores CAM 01/02/03. | ✅ |
| 14 | Exportación y publicación | Ejecutable de Windows, versión Web y paquete para itch.io. | ✅ |

Cada guía se desarrolla en su propia rama `lab-N`, se fusiona en `main` y se marca con la etiqueta `lab-N-final`.

## 🏗️ Arquitectura

- Cada pantalla vive en su carpeta con su escena `.tscn` y su script `.gd` (co-localización).
- Señales conectadas por código con `@onready` + `.connect()` y un callback reutilizado con `.bind()`.
- **`EventBus`** (Autoload): señales globales; las pantallas solo emiten intenciones (patrón Observer).
- **`MainApp`**: única escena principal; instancia y libera pantallas dentro de `SceneContainer`.
- **`GlobalManager`** (Autoload): datos del plato (grupos, alimentos, mensajes GABA) y estado de la ronda.
- **`ButtonNav`**: botón de navegación reutilizable configurado desde el Inspector; historial como pila.
- El minijuego es un módulo independiente: publica `bonus_obtained` y `GlobalManager` aplica las reglas de las estrellas.
- Entrada por acciones del Input Map (`move_left`, `move_right`), no por teclas fijas.
- Cada alimento tiene una **máquina de estados finita**: `APARECIENDO → DISPONIBLE → ARRASTRANDO → UBICADO / RECHAZADO`.
- Animaciones con **Tween** elegidas según la transición (estado anterior → actual).
- **Persistencia** en `user://save_data.json` (IndexedDB en Web): estrellas, récord, grupos descubiertos y preferencias.
- **Tema global** (`plato_theme.tres`) para una apariencia consistente en todas las pantallas.
- **`ui_theme.tres`** reemplaza al tema anterior: estados Normal / Hover / Pressed / Disabled y variaciones `SecondaryButton` y `Popup*`.
- **`AudioManager`** (Autoload): reproduce los sonidos que se piden por el `EventBus`; se puede apagar en Ajustes.
- Cada alimento emite `state_changed`; el controlador de la partida muestra **instrucciones progresivas** según el estado.
- **`IngredientData`** (`Resource`): cada alimento de la lonchera es un archivo `.tres` con nombre, textura, puntos, compartimento, sellos y consejo.
- **`IngredientDatabase`** y **`OrderDatabase`**: catálogos de 31 alimentos y 9 pedidos; agregar uno nuevo es crear un `.tres`, sin tocar código.
- La lista de botones y la lonchera se **generan desde los datos**; `EventBus.ingredient_selected` y `lunchbox_total_changed` comunican la elección.
- Los días de la misión son **`LevelData`** (`Resource`); el `GlobalManager` guarda el jugador, el mejor resultado por día y desbloquea el siguiente.
- **Agente autónomo Platito** (`platito_helper.gd`): percibe con `RayCast2D`, decide con una FSM (`BUSCANDO`, `MOVIENDOSE`, `INTERACTUANDO`, `SIN_ENERGIA`) y actúa con `interact_agent()`, la misma lógica que el clic derecho del jugador.
- **Shaders 2D** en `src/shaders/`: contorno de 8 muestras (color y grosor según el estado y la pista), onda en las coordenadas UV al arrastrar y resplandor animado del plato; `_refresh_effects()` los activa desde la FSM del alimento.
- **Cámaras 2D** (`school_cameras.tscn`): tres habitaciones en regiones distintas del mundo, una `Camera2D` por habitación con recorrido en bucle (Tween) y límites iguales a su imagen; solo una habilitada a la vez; la interfaz va en un `CanvasLayer`.
- **Pruebas automatizadas** con GdUnit4 en `tests/`: unitarias, de integración (EventBus) y de sistema; las pruebas usan su propio archivo de guardado.

## 📁 Estructura de Directorios del Repositorio

```
src/
├── assets/
│   ├── audio/
│   ├── fonts/
│   ├── foods/
│   └── ui/
│       ├── icons/
│       └── seals/
├── components/
│   └── navigation/
├── core/
├── data/
│   ├── ingredients/
│   ├── levels/
│   └── orders/
├── scenes/
│   ├── album/
│   ├── config/
│   ├── credits/
│   ├── gamification/
│   │   └── catch_food/
│   ├── main/
│   ├── school_cameras/
│   ├── welcome/
│   └── plate_process/
│       ├── assets/
│       └── plate_game/
└── shaders/   Shaders 2D (Guía 12)
tests/        Pruebas automatizadas GdUnit4 (80 casos)
addons/       GdUnit4 (MIT)
doc/
├── adr/      Registros de decisiones de arquitectura (ADR)
├── guias/    Qué se aplicó de cada guía
├── ux/       Prueba de uso, análisis de interacciones e iconografía
├── qa/       Ejecuciones de pruebas, sesiones de depuración e incidencias
├── publicacion/  Datos para itch.io (Guía 14)
└── img/      Capturas para este README
DEVLOG.md     Bitácora de desarrollo
TEST_REPORT.md, registro_depuracion.md, BACKLOG.md   Calidad (Guía 10)
```

Todos los archivos y carpetas usan `snake_case`, y cada escena vive junto a su script.

## ⚙️ Tecnologías Utilizadas

- **Engine:** Godot Engine 4.7 (renderizador *Compatibility* para portabilidad web)
- **Lenguaje:** GDScript 2.0 (tipado estricto)
- **Versionamiento:** Git / GitHub con ramas por guía y Conventional Commits
- **Pruebas:** GdUnit4 6.2.2 (80 casos: unitarias, integración, sistema y exportación)
- **Documentación:** ADR + DEVLOG

## 📦 Descargas y versión Web

| Plataforma | Cómo se obtiene |
|---|---|
| **Windows** (64 bits) | `MiPlatoSaludable.exe`: un solo archivo, sin instalar. Se genera con el preset **Windows Desktop** (`build/windows/`). |
| **Web** | Preset **Web** (`build/web/index.html`), sin hilos ni cabeceras de aislamiento; se publica en itch.io como juego HTML de 1280 × 720. |

Exportar sin abrir el editor (requiere las plantillas de Godot 4.7.2):

```bash
godot --headless --path . --export-release "Windows Desktop" build/windows/MiPlatoSaludable.exe
godot --headless --path . --export-release "Web" build/web/index.html
```

La carpeta `build/` no se sube al repositorio. Pasos de publicación en [`doc/publicacion/itchio.md`](doc/publicacion/itchio.md) y en la [guía 14](doc/guias/guia_14_exportacion.md).

## ▶️ Cómo abrir el proyecto

1. Instala **Godot Engine 4.7** (versión *Standard*).
2. Clona el repositorio:
   ```bash
   git clone https://github.com/Rcongo01/produccion-videojuegos-2026-2.git
   ```
3. En el **Project Manager** de Godot: **Importar** → selecciona `project.godot` → **Importar y Editar**.
4. Presiona **F5** para jugar.

Para ver el proyecto tal como quedó al terminar una guía: `git checkout lab-N-final`.

## 🏷️ Versiones

`lab-1` · `lab-2` · `lab-2-final` · `lab-3-final` · `lab-4-final` · `lab-5-final` · `lab-6-final` · `lab-7-final` · `lab-8-final` · `lab-9-final` · `lab-10-final` · `v0.9.0-beta` · `lab-11-final` · `lab-12-final` · `lab-13-final` · `lab-14-final` · `v1.0.0`

## 📚 Documentación

- [`DEVLOG.md`](DEVLOG.md): bitácora de desarrollo, una entrada por guía.
- [`doc/guias/guia_02_colocalizacion.md`](doc/guias/guia_02_colocalizacion.md): qué pide la Guía 2 y cómo se aplicó al juego.
- [`doc/guias/guia_03_event_bus.md`](doc/guias/guia_03_event_bus.md): qué pide la Guía 3 y cómo se aplicó al juego.
- [`doc/guias/guia_04_global_manager.md`](doc/guias/guia_04_global_manager.md): qué pide la Guía 4 y cómo se aplicó al juego.
- [`doc/guias/guia_05_entrada_mecanicas.md`](doc/guias/guia_05_entrada_mecanicas.md): qué pide la Guía 5 y cómo se aplicó al juego.
- [`doc/guias/guia_06_fsm_tweens.md`](doc/guias/guia_06_fsm_tweens.md): qué pide la Guía 6 y cómo se aplicó al juego.
- [`doc/guias/guia_07_vertical_slice.md`](doc/guias/guia_07_vertical_slice.md): qué pide la Guía 7 y cómo se aplicó al juego.
- [`doc/guias/guia_08_ux.md`](doc/guias/guia_08_ux.md): qué pide la Guía 8 y cómo se aplicó al juego.
- [`doc/guias/guia_09_resources.md`](doc/guias/guia_09_resources.md): qué pide la Guía 9 y cómo se aplicó al juego.
- [`doc/guias/guia_10_calidad.md`](doc/guias/guia_10_calidad.md): qué pide la Guía 10 y cómo se aplicó al juego.
- [`doc/guias/guia_11_agente_autonomo.md`](doc/guias/guia_11_agente_autonomo.md): qué pide la Guía 11 y cómo se aplicó al juego.
- [`doc/guias/guia_12_shaders.md`](doc/guias/guia_12_shaders.md): qué pide la Guía 12 y cómo se aplicó al juego.
- [`doc/guias/guia_13_camaras.md`](doc/guias/guia_13_camaras.md): qué pide la Guía 13 y cómo se aplicó al juego.
- [`doc/guias/guia_14_exportacion.md`](doc/guias/guia_14_exportacion.md): qué pide la Guía 14 y cómo se aplicó al juego.
- [`doc/ux/`](doc/ux/): prueba de uso, análisis Situación / Mejora / Resultado e iconografía (Guía 8).
- [`TEST_REPORT.md`](TEST_REPORT.md), [`registro_depuracion.md`](registro_depuracion.md), [`BACKLOG.md`](BACKLOG.md) y [`doc/qa/`](doc/qa/): pruebas, depuración e incidencias (Guía 10).
- Decisiones de arquitectura: [ADR-001](doc/adr/ADR-001-colocalizacion.md), [ADR-002](doc/adr/ADR-002-event-bus-navegacion.md), [ADR-003](doc/adr/ADR-003-global-manager-button-nav.md), [ADR-004](doc/adr/ADR-004-gamificacion-recompensas.md), [ADR-005](doc/adr/ADR-005-fsm-animaciones.md), [ADR-006](doc/adr/ADR-006-theme-ux.md), [ADR-007](doc/adr/ADR-007-resources-interfaz-dinamica.md), [ADR-008](doc/adr/ADR-008-pruebas-automatizadas.md), [ADR-009](doc/adr/ADR-009-agente-autonomo.md), [ADR-010](doc/adr/ADR-010-shaders.md), [ADR-011](doc/adr/ADR-011-camaras.md), [ADR-012](doc/adr/ADR-012-exportacion.md).

## 📜 Créditos y licencias

- Contenido educativo: *Guías Alimentarias Basadas en Alimentos para la población colombiana mayor de 2 años* (ICBF – FAO) y su **Plato saludable de la Familia Colombiana**.
- Íconos de alimentos: generados a partir de **Noto Color Emoji** (SIL Open Font License 1.1).
- Tipografía: **Fredoka** (SIL Open Font License 1.1), licencia en `src/assets/fonts/OFL_Fredoka.txt`.
- Fondo, logo, suelo y paredes: creados para este proyecto.
- Íconos de interfaz, mascota Nutri, Platito, fondo del menú, escenarios de *Cámaras del colegio*, shaders y efectos de sonido: creados para este proyecto.
- Pruebas automatizadas: **GdUnit4** (MIT).
- Sellos de advertencia: dibujados para el proyecto a partir del etiquetado frontal de advertencia que se usa en Colombia.

## 🖼️ Galería

| | |
|:---:|:---:|
| ![Bienvenida: nombre y compañero](doc/img/bienvenida.jpg)<br>*Bienvenida: nombre y compañero* | ![Menú personalizado](doc/img/menu.jpg)<br>*Menú personalizado* |
| ![Misión de 3 días](doc/img/mision.jpg)<br>*Misión de 3 días con meta de estrellas* | ![Diploma de Chef de Loncheras](doc/img/diploma.jpg)<br>*Diploma de Chef de Loncheras* |
| ![Misión cumplida](doc/img/mision_cumplida.jpg)<br>*¡Misión cumplida!* | ![Lonchera Express: pedido con tiempo y 4 compartimentos](doc/img/lonchera.jpg)<br>*Lonchera Express: pedido con tiempo y 4 compartimentos* |
| ![Calificación del pedido (hasta 3 estrellas)](doc/img/lonchera_resultado.jpg)<br>*Calificación del pedido* | ![Día no superado](doc/img/dia_no_superado.jpg)<br>*Día no superado: inténtalo otra vez* |
| ![Atrapa lo saludable: esquiva los ultraprocesados](doc/img/minijuego.jpg)<br>*Atrapa lo saludable: esquiva los ultraprocesados* | ![¡Ronda terminada!](doc/img/popup_lonchera.jpg)<br>*¡Ronda terminada!* |
| ![Platito busca alimentos sin pista](doc/img/platito.jpg)<br>*Platito (azul: moviéndose) y su barra de energía* | ![Anillo de pista con el color del grupo](doc/img/platito_pista.jpg)<br>*¡Pista! El anillo toma el color del grupo* |
| ![Shaders: contornos y resplandor del plato](doc/img/shaders.jpg)<br>*Shaders: contornos y resplandor del plato* | ![Contorno según el estado](doc/img/shaders_contorno.jpg)<br>*Contorno: tomar · pista · arrastrando (onda) · rechazado* |
| ![CAM 01: cocina del colegio](doc/img/camaras_cocina.jpg)<br>*Cámaras del colegio · CAM 01 cocina* | ![CAM 02: comedor](doc/img/camaras_comedor.jpg)<br>*CAM 02 comedor* |
| ![CAM 03: huerta](doc/img/camaras_huerta.jpg)<br>*CAM 03 huerta escolar* | ![Resultado de la búsqueda](doc/img/camaras_resultado.jpg)<br>*¡Encontraste todo!* |
| ![Versión Web en Chrome](doc/img/web_menu.jpg)<br>*Versión Web en el navegador (progreso guardado)* | ![Cámaras en la versión Web](doc/img/web_camaras.jpg)<br>*Cámaras del colegio en la versión Web* |
| ![Plato: acierto con +10 y racha](doc/img/plato.jpg)<br>*Plato: acierto con +10 y racha* | ![Mano guía e instrucciones progresivas](doc/img/plato_guia.jpg)<br>*Mano guía e instrucciones progresivas* |

## 👨‍💻 Autor

- **Nombre:** Ronaldo Congo Cancelado
- **Código Estudiantil:** 12242622951
- **Programa:** Ingeniería de Software
- **Repositorio:** [Rcongo01/produccion-videojuegos-2026-2](https://github.com/Rcongo01/produccion-videojuegos-2026-2)
