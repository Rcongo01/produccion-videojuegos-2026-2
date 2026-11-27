# Bitácora de Desarrollo (DEVLOG) - Mi Plato Saludable

## [2026-10-03] - Laboratorio 2: Refactorización a Arquitectura Modular

### Actividades Realizadas

* Inicialización de la rama de trabajo `lab-2` para aislar el desarrollo técnico.
* Organización co-localizada: `src/scenes/main/` (menú) y `src/scenes/simulation/` (pantalla de grupos del plato).
* Eliminación de carpetas vacías heredadas (`src/scripts/`, `src/assets/`, `src/components/`).
* Composición del menú con `VBoxContainer` y de la pantalla de grupos con `GridContainer` de 2 columnas (6 grupos del Plato saludable de la Familia Colombiana).
* Referencias a nodos con `@onready` y tipado estático; señales conectadas con `.connect()`.
* Uso de `.bind()` para reutilizar un único callback (`_on_grupo_selected`) con el nombre y la función de cada grupo.
* Experimento: botón de créditos que muestra y oculta un panel mediante señales programáticas.

### Desafíos y Soluciones

* *Desafío:* Mostrar información distinta para seis grupos sin escribir seis funciones.
* *Solución:* Un solo callback recibe `nombre_grupo` y `funcion` gracias a `.bind()`.

## [2026-10-03] - Laboratorio 3: Arquitectura de Navegación Desacoplada

### Actividades Realizadas

* Inicialización de la rama de trabajo `lab-3`.
* Implementación de `EventBus` como Autoload con `navigation_requested` y `parameter_changed`.
* Creación de `MainApp` + `SceneContainer` como escena principal y único responsable de instanciar pantallas.
* Fondo persistente en `MainApp` que se conserva durante la navegación.
* Menú y pantalla de grupos del plato refactorizados para emitir solicitudes al bus.
* Paneles de Configuración (opción "Mostrar pistas") y Créditos (autor y fuente GABA).
* ADR movidos a `doc/adr/`; creación de ADR-002.

### Desafíos y Soluciones

* *Desafío:* Entender la comunicación indirecta entre paneles y orquestador.
* *Solución:* Las pantallas solo emiten intenciones; `MainApp` es el único que sabe cargar escenas.

## [2026-10-03] - Laboratorio 4: Gestión de Estado Global y Componentes de Navegación Reutilizables

### Actividades Realizadas

* Inicialización de la rama de trabajo `lab-4`.
* `GlobalManager` como Autoload con los datos del Plato saludable (6 grupos, 34 alimentos, 9 mensajes GABA) y el estado de la ronda.
* Nuevas señales del `EventBus`: `next_food_requested`, `food_placed`, `food_changed`, `placement_evaluated`, `score_changed`, `hints_toggled`, `round_restart_requested`.
* Primera versión jugable: elegir el grupo de cada alimento; al acertar se muestra la función del grupo, su importancia y el mensaje GABA.
* Rondas de 12 alimentos que imitan las proporciones del plato (3-3-2-2-1-1).
* Componente `ButtonNav` con `target_scene` y `discard_previous`; historial de navegación como pila en `MainApp`.
* Eliminación de `credits_panel.gd`; la preferencia de pistas pasa a `GlobalManager.settings`.

### Desafíos y Soluciones

* *Desafío:* Separar la evaluación de respuestas de la interfaz.
* *Solución:* La interfaz solo emite `food_placed`; `GlobalManager` decide si es correcto y responde con `placement_evaluated`.
* *Desafío:* El botón "Siguiente" permitía saltar alimentos y dejar la ronda incompleta.
* *Solución:* Se deshabilita hasta que el niño responde.

## [2026-10-03] - Laboratorio 5: Integración de Gamificación y Sistema de Recompensas

### Actividades Realizadas

* Reorganización: `simulation/` → `plate_process/` y `step_1_base` → `plate_panel`.
* Pantalla `bonus_event` (participación voluntaria) y entrada "Ganar estrellas" en el menú.
* Minijuego "Atrapa frutas y verduras": canasta (`CharacterBody2D`), frutas y verduras con físicas (`RigidBody2D`), suelo y embudo (`StaticBody2D`), 5 spawners con Timer y parábola.
* Input Map con `move_left` / `move_right` y botones táctiles que presionan las mismas acciones.
* Señal `bonus_obtained` en el `EventBus`; `GlobalManager` guarda estrellas y aplica las reglas (`get_best_bonus`, `remove_bonus`).
* Pantalla `plate_summary` con aciertos por grupo, estrella aplicada y total; confirmar consume la estrella y reinicia el plato.

### Desafíos y Soluciones

* *Desafío:* Entregar recompensas sin acoplar el minijuego al resumen del plato.
* *Solución:* El minijuego solo emite `bonus_obtained`; `GlobalManager` administra y el resumen consulta.
* *Desafío:* Que el reto fuera alcanzable por niños.
* *Solución:* Meta de 8 frutas; se verificó con un bot automatizado que es ganable.

## [2026-10-03] - Laboratorio 6: Máquina de Estado Finito y Animaciones Programáticas

### Actividades Realizadas

* Minijuego anterior movido a `gamification/catch_food/`.
* Nuevo juego principal "Arma tu plato": el Plato saludable de la Familia Colombiana dibujado con sus 6 divisiones y 8 puestos de alimentos alrededor.
* FSM por alimento (`APARECIENDO`, `DISPONIBLE`, `ARRASTRANDO`, `UBICADO`, `RECHAZADO`) con transiciones validadas en `change_state()`.
* Animaciones `Tween` por transición (aparición, tomar, volver, servir en el plato, rechazo).
* Panel lateral: al acertar muestra la función del grupo, por qué es importante y el mensaje GABA; al fallar, una pista.
* Controlador con temporizador de 150 s, contador, panel de resultado y estrella por plato perfecto vía `EventBus`.
* `SceneContainer` con `mouse_filter = pass` e input `interact`.

### Desafíos y Soluciones

* *Desafío:* Al empezar una partida nueva algunos alimentos aparecían en la escena anterior, que seguía un fotograma en el árbol tras `queue_free()`.
* *Solución:* Buscar bandejas entre los hijos de la propia escena (`$Trays`) y filtrar spawners con `is_ancestor_of()`.
* *Desafío:* En el minijuego, las frutas laterales salían del embudo y no se podían atrapar.
* *Solución:* Rango de impulso exportado por spawner para lanzarlas siempre hacia adentro.

## [2026-10-03] - Laboratorio 7: Vertical Slice, Persistencia y Publicación Web

### Actividades Realizadas

* Persistencia en `GlobalManager` con `FileAccess` + JSON en `user://save_data.json`: estrellas, récord, grupos descubiertos y preferencia de pistas. La ronda en curso se mantiene como estado temporal.
* Tema global con la tipografía Fredoka, botones y tarjetas consistentes; fondo persistente con siluetas de alimentos.
* Menú rediseñado con logo y estadísticas; nueva pantalla "Mis grupos del plato"; opción para borrar el progreso.
* Preset Web (sin hilos, sin cabeceras de aislamiento, release) y exportación a `build/web/index.html`.
* Prueba de la build en Chromium: juego, arrastre con mouse y persistencia en IndexedDB al cerrar y reabrir.
* Build Web lista para comprimir y subir a itch.io (contenido de `build/web/`).

### Desafíos y Soluciones

* **Desafío:** Las estrellas desaparecían al cerrar el juego.
* **Solución:** Persistencia con FileAccess y JSON; se normalizan los enteros (JSON los devuelve como float) y se usa `assign()` para el Array tipado.
* **Desafío:** El proyecto debía ejecutarse desde un navegador.
* **Solución:** Exportación Web sin hilos y validación en Chromium, incluida la persistencia.
* **Desafío:** Algunos símbolos (→, ◀, ▶) no existen en la tipografía elegida.
* **Solución:** Reemplazo por texto e íconos dibujados.
* **Desafío:** Al abrir el proyecto por primera vez, el tema intentaba cargar la fuente `.ttf` antes de que Godot la importara y mostraba un error.
* **Solución:** La fuente se guardó como recurso nativo de Godot (`fredoka.res`), que no depende de la importación.
* **Desafío:** `export_presets.cfg` estaba excluido en `.gitignore`, así que el preset Web se perdía al clonar el repositorio.
* **Solución:** Se dejó versionado; solo contiene rutas relativas (`build/web/index.html`). Se excluye `build/` en su lugar.

### Publicación

**Repositorio:** https://github.com/Rcongo01/produccion-videojuegos-2026-2

**URL itch.io:** [PEGAR URL SECRETA DEL PROYECTO EN ITCH.IO]

### Estado Final

El Vertical Slice fue integrado, refinado y exportado para Web; queda listo para publicarse en itch.io.

## [2026-10-16] - Laboratorio 8: Evaluación y Mejora de UX

### Actividades Realizadas

* Se escribió el test de usuario y el protocolo de observación (`doc/ux/prueba_de_usuario.md`) y se registraron los hallazgos de la versión del Lab 7.
* Se analizaron las interacciones del plato interactivo (tomar, arrastrar, soltar bien, soltar mal, ayuda, terminar) con el formato Situación / Mejora / Resultado (`doc/ux/analisis_interacciones.md`).
* Se aplicaron convenciones visuales e iconografía: 16 íconos propios (X, flecha, engranaje, play, papelera, ✓, ?, i, estrella, libro, plato…) integrados en los botones (`doc/ux/iconografia.md`).
* Se creó `src/assets/ui/ui_theme.tres` con estados Normal / Hover / Pressed / Disabled y variaciones (`SecondaryButton`, `PopupCard`, `PopupOverlay`, `PopupTitle`, `PopupText`), asignado en la raíz de todas las escenas de interfaz.
* Se refinó la jerarquía visual: acción principal amarilla, acciones secundarias verdes, título sobre banda de contraste.
* Se decoró el menú principal: fondo ilustrado (mantel con alimentos) y la mascota Nutri, que se anima y da consejos de las Guías Alimentarias.
* Se agregó `PlateSuccessPopup` al resumen del plato: aparece al confirmar, conserva la lógica de consumir la estrella y vuelve al menú con *Continuar*.
* Retos: instrucciones progresivas según el estado del alimento, mano guía la primera vez, ayuda que pausa el tiempo, aviso de poco tiempo, invitación tras inactividad, popup refinado.
* Más entretenido: sonidos (`AudioManager`), racha de aciertos, "+10" flotante, confeti y cursores.

### Desafíos y Soluciones

* **Desafío:** El fondo del menú no se veía.
* **Solución:** Con `z_index = -1` quedaba debajo del fondo de `MainApp`; los fondos de `MainApp` se bajaron a `z_index = -10`.
* **Desafío:** Los íconos oscuros desaparecían en los botones secundarios oscuros.
* **Solución:** Íconos blancos y colores de ícono por estado definidos en el Theme.
* **Desafío:** La barra de instrucciones tapaba los alimentos de la fila inferior.
* **Solución:** Se movió a la esquina inferior izquierda, donde no hay bandejas.
* **Desafío:** Mientras la ayuda estaba abierta, el tiempo seguía corriendo.
* **Solución:** `timer_gameover.paused = true` al abrirla y `false` al cerrarla.

### Estado Final

Se realizó una evaluación de la experiencia de usuario y se aplicaron mejoras visuales y de comunicación sobre el proyecto.

## [2026-10-19] - Laboratorio 9: Interfaz Dinámica y Representación de Datos

### Actividades Realizadas

* Se creó `IngredientData` mediante `Resource` (`id`, `display_name`, `texture`, `price` = puntos saludables, más `kind`, `healthy`, `seals`, `icon`, `group_id` y `tip`).
* Se crearon recursos para 31 alimentos: primero los 19 saludables y luego 12 ultraprocesados y de comida rápida sin modificar el código (Reto 1).
* Se creó el catálogo `IngredientDatabase` (`ingredient_database.tres`) y el acceso `GlobalManager.ingredients`.
* Se crearon los pedidos de los niños como Resources (`OrderData`, `OrderDatabase`, 9 pedidos con reglas).
* Se implementó una interfaz auto-poblada: `lunchbox_interactive` genera un botón con ícono, nombre, puntos y sellos por cada alimento del compartimento elegido (Retos 2 y 3).
* Se implementó la selección de los cuatro compartimentos de la lonchera (`LunchboxComposition`, botones planos, Flip H).
* Se incorporó la selección de alimentos con `EventBus.ingredient_selected` y el estado `lunchbox_selection` / `lunchbox_total`.
* Se actualizó visualmente la composición de la lonchera y se reconstruye al volver a la escena (Reto 4).
* Se incorporó retroalimentación visual mediante `Tween` (destello de selección, aparición del alimento, llegada del niño, estrellas una a una, reacción de Nutri y aviso de poco tiempo).
* **Lonchera Express:** ronda de 4 pedidos con tiempo límite, calificación de 1 a 3 estrellas, bonificación por pedido y por rapidez, resultados con la estrella del minijuego, récord guardado y `LunchboxSuccessPopup`.
* **Atrapa lo saludable:** el minijuego ahora también lanza ultraprocesados del catálogo; quitan vidas, el juego se acelera y una partida perfecta da una estrella dorada.

### Desafíos y Soluciones

* **Desafío:** Los íconos de los alimentos se veían como siluetas oscuras en los botones.
* **Solución:** El Theme del Lab 8 tiñe los íconos; en los botones generados se anulan los colores de ícono con blanco.
* **Desafío:** Con muchos alimentos, el botón para entregar quedaba fuera de la vista dentro del `ScrollContainer`.
* **Solución:** El scroll solo envuelve la lista y además se filtra por compartimento; el total y los botones quedan fijos.
* **Desafío:** En el minijuego cada spawner dejaba de lanzar alimentos al llegar a su límite y, si el niño no atrapaba lo suficiente, la partida nunca terminaba.
* **Solución:** Cada alimento libera su cupo al salir del árbol (`tree_exited`) y la partida termina al lanzar 30 alimentos.
* **Desafío:** Al abrir el proyecto por primera vez, el Theme intentaba cargar los íconos de los interruptores antes de que Godot los importara.
* **Solución:** Los íconos de los interruptores se asignan en la escena de Ajustes y no en el Theme.

### Estado Final

Se implementó una interfaz dinámica para seleccionar alimentos y modificar visualmente la composición de una lonchera, convertida en el juego de pedidos Lonchera Express.

## [2026-10-29] - Laboratorio 10: Depuración, Pruebas Unitarias y Aseguramiento de Calidad

### Actividades Realizadas

* Se agregó la **bienvenida**: nombre validado (`sanitize_player_name`, `is_valid_player_name`) y avatar; el juego se personaliza con `display_name()`.
* Se convirtió Lonchera Express en una **misión de 3 días** con `LevelData`, meta de estrellas visible, desbloqueo de días, récord por día y **diploma**.
* Se instaló **GdUnit4 6.2.2** y se escribieron **49 pruebas**: 44 unitarias, 4 de integración y 1 de sistema (`TEST_REPORT.md`).
* La primera ejecución dio **45/49**: las 4 fallas eran defectos reales (#1 a #4). Se depuraron con el depurador de consola (`-d -b`, `bt`, `lv`, `p`, `n`) y se documentaron en `doc/qa/`.
* Cada defecto se corrigió en su propio commit; la segunda ejecución dio **49/49**.
* Se corrigieron dos advertencias del compilador (variable que ocultaba una propiedad y funciones estáticas llamadas desde una instancia).
* Se escribieron `registro_depuracion.md`, `BACKLOG.md`, `doc/qa/issues_github.md` y el ADR-008.

### Desafíos y Soluciones

* **Desafío:** las pruebas borraban el progreso real del jugador.
* **Solución:** `save_path` configurable; cada suite usa su propio archivo y lo elimina en `after_test()`.
* **Desafío:** `assert_object` no acepta diccionarios.
* **Solución:** usar `assert_dict` para los diccionarios de estrellas.
* **Desafío:** el error de la lonchera vacía no mostraba ningún mensaje.
* **Solución:** escribir primero la prueba con el valor esperado y seguir el valor de `stars` línea a línea con `n` y `p`.

### Retrospectiva

* **Qué funcionó:** escribir la prueba antes de corregir; la prueba fallida es la evidencia del bug y después impide que vuelva.
* **Qué mejorar:** las pruebas de escena dependen de rutas de nodos; conviene exponer funciones en vez de buscar nodos por ruta.
* **Siguiente paso:** ayudante autónomo, shaders, cámaras y exportación (Guías 11 a 14).

### Estado Final

El juego tiene un objetivo claro, se personaliza con el nombre del niño y cuenta con 49 pruebas automatizadas en verde (versión `v0.9.0-beta`).

## [2026-11-03] - Laboratorio 11: Agente autónomo mediante FSM

### Actividades Realizadas

* Se creó la escena `platito_helper.tscn` (`Node2D`) con `Sprite` (2 cuadros), `RayCast2D`, `EnergyBar` y un haz `Line2D` que muestra hacia dónde mira el sensor.
* Se implementó la FSM `BUSCANDO → MOVIENDOSE → INTERACTUANDO → SIN_ENERGIA` con colores por estado y energía con `energy_drain`, `energy_cost` y `energy_regen`.
* Se agregó al alimento la interacción **pista**: `handle_click()` pinta un tercio del anillo con el color del grupo; al completarse muestra el nombre del grupo.
* El jugador pide la pista con clic derecho (acción `hint` en el Input Map); el agente usa `interact_agent()`, que delega en la misma función.
* Se creó la capa de física **alimentos** para el sensor; los alimentos ubicados salen de la capa.
* Platito se pausa con la ayuda, se detiene al terminar y no aparece si el niño apagó las pistas.
* Se escribieron 13 pruebas GdUnit4 (62/62 en total), incluida una prueba de integración del agente.
* Se midió el reto opcional con 6 configuraciones de parámetros (ver `doc/guias/guia_11_agente_autonomo.md`).

### Desafíos y Soluciones

* **Desafío:** Platito se quedaba en `MOVIENDOSE` frente a la papa de la fila inferior hasta gastar toda su energía.
* **Solución:** la zona de vuelo terminaba en y = 580 y la bandeja estaba en y ≈ 655: nunca llegaba a 60 px. Se amplió la zona para cubrir todas las bandejas y se agregó una regla de percepción: un alimento fuera del alcance de la zona no es un objetivo válido. Hay una prueba para ese caso.
* **Desafío:** el rayo chocaba con los alimentos ya ubicados en el plato y no veía los de la mesa.
* **Solución:** al ubicarse, el alimento pone `collision_layer = 0`; el rayo solo mira la capa "alimentos".
* **Desafío:** con el `modulate` de la guía, el personaje rojo de Nutri se veía casi negro en azul.
* **Solución:** se dibujó a Platito blanco (un plato), así cada color de estado se lee claramente.
* **Desafío:** el haz del sensor atravesaba el panel de información.
* **Solución:** el rayo mide 900 px pero solo se dibujan hasta 240 px.

### Estado Final

Platito explora la mesa, identifica alimentos sin pista y les revela el color de su grupo con energía limitada. El jugador puede hacer lo mismo con clic derecho.

### Reflexión

1. **¿Qué diferencia a un agente autónomo de una secuencia fija de acciones?** Una secuencia fija hace siempre lo mismo en el mismo orden. Platito decide en cada momento según lo que percibe: si el rayo ve un alimento sin pista va hacia él, si el niño se lo lleva mientras vuela cambia de plan y vuelve a buscar, y si no tiene energía descansa. El mismo código produce comportamientos distintos en cada partida.
2. **¿Qué ventajas tiene exponer métodos programáticos para interactuar con los objetos?** El alimento no necesita saber quién lo toca: el clic del jugador, Platito o una prueba usan `interact_agent()` / `handle_click()` y obtienen el mismo resultado. No se duplica lógica, un cambio en la pista se aplica a todos, y se puede comprobar el comportamiento sin simular el mouse.
3. **¿Si hiciera una prueba automatizada de integración para este proyecto, cómo empezaría?** Ya se hizo una: se crean un alimento real y a Platito en la misma escena, se dejan correr los fotogramas de física y se comprueba que el alimento terminó con la pista completa, que el agente pasó por `MOVIENDOSE` e `INTERACTUANDO` y que gastó energía. El siguiente paso sería abrir `plate_game_main.tscn` con `scene_runner`, usar `interact_agent()` y el arrastre programático para ubicar los 12 alimentos y comprobar el panel final y la estrella guardada.

## [2026-11-10] - Laboratorio 12: Shaders 2D

### Actividades Realizadas

* Se creó la carpeta `src/shaders/` con `food_outline.gdshader` (contorno con 8 muestras vecinas y `discard`) y `food_wave.gdshader` (onda que desplaza las coordenadas UV con `sin` y `TIME`).
* Se agregó `OutlineSprite` como hijo del sprite del alimento (misma textura, `z_index = -1`, escala 1.02) con su `ShaderMaterial`.
* Se implementaron `_refresh_effects()` e `is_interactable()` en `food_item.gd`, llamados al entrar y salir el puntero, al cambiar de estado y al completar la pista.
* La onda se activa solo mientras el niño arrastra el alimento (equivalente a `COCINANDO`).
* **Reto 1:** el contorno cambia de color y grosor por código: amarillo al poder tomarse, color del grupo con la pista completa y rojo al rechazarse.
* **Reto 2:** `plate_glow.gdshader`, un resplandor que late alrededor del plato mientras haya un alimento en camino, animado solo con `TIME`.
* Se escribieron 7 pruebas GdUnit4 (69/69 en total).

### Desafíos y Soluciones

* **Desafío:** al rechazar un alimento, el contorno de **todos** los alimentos se ponía rojo.
* **Solución:** el `ShaderMaterial` del contorno era un recurso compartido por todas las instancias. Se marcó `resource_local_to_scene = true` para que cada alimento tenga su copia; hay una prueba para que no vuelva a pasar.
* **Desafío:** con los valores de la guía (grosor 1, escala 1.01) el contorno casi no se veía en las texturas pequeñas.
* **Solución:** se probaron combinaciones con capturas ampliadas; escala 1.06 dejaba un hueco oscuro, así que se usó escala 1.02 con grosor 4 a 5.
* **Desafío:** el resplandor del plato se apagaba si aparecía un alimento nuevo mientras se arrastraba otro.
* **Solución:** la condición pasó de "el alimento que cambió está en ARRASTRANDO" a "algún alimento está en ARRASTRANDO".

### Estado Final

Los alimentos muestran un contorno que comunica su estado, se ondulan mientras se llevan al plato y el plato brilla para indicar dónde soltarlos, sin cambiar la lógica del juego.

### Reflexión

* **¿Qué diferencia existe entre modificar las coordenadas UV de una textura y transformar la posición de un objeto?** Transformar la posición mueve la geometría: el alimento cambia de lugar y su área de colisión con él. Modificar las UV deja el alimento quieto y cambia qué parte de la imagen se lee en cada píxel; por eso la onda deforma el dibujo sin afectar el arrastre ni la colisión.
* **¿Cómo permite el canal alfa detectar los límites de una silueta?** El alfa dice qué píxeles son parte del dibujo (alfa alto) y cuáles son fondo (alfa 0). Un píxel transparente con un vecino opaco está justo en el borde exterior de la silueta; ahí se pinta el contorno.
* **¿Qué función cumplen los parámetros uniform y qué ventaja ofrece configurarlos desde el Inspector?** Son valores que el shader recibe desde afuera y que son iguales para todos los píxeles de un dibujo (color, grosor, velocidad). Desde el Inspector se ajustan viendo el resultado, sin tocar el código, y el mismo shader sirve para varios efectos; desde GDScript se cambian en tiempo real, como en el Reto 1.

## [2026-11-17] - Laboratorio 13: Cámaras 2D

### Actividades Realizadas

* Se crearon tres escenarios panorámicos de 1920 × 960 (cocina, comedor y huerta escolar) en `src/scenes/school_cameras/assets/backgrounds/`.
* Se creó `school_cameras.tscn` con `RoomA`, `RoomB` y `RoomC` lado a lado en el mundo 2D, cada una con su `Camera2D` (`CameraA` habilitada, las demás no).
* Se programaron los recorridos con Tweens en bucle (`set_loops`, `TRANS_SINE`, `EASE_IN_OUT`).
* Se creó la interfaz en un `CanvasLayer` con los botones `CAM 01`, `CAM 02` y `CAM 03` conectados a `_on_camera_*_pressed()`.
* **Reto 1:** cada cámara tiene un patrón distinto: CAM 01 horizontal (4 s), CAM 02 horizontal (5 s) con un vaivén vertical paralelo (3 s) y CAM 03 recorre las cuatro esquinas con pausas.
* **Reto 2:** tercera habitación (huerta) con su cámara y su botón.
* Se convirtió en minijuego: encontrar 9 alimentos saludables escondidos en las cámaras sin tocar los ultraprocesados; se agregó al menú principal.
* Se agregó el shader de monitor (viñeta, líneas y estática al cambiar de cámara).
* Se escribieron 7 pruebas GdUnit4 (76/76 en total).

### Desafíos y Soluciones

* **Desafío:** los valores de la guía (±480) suponen un viewport de 960 × 540; el juego usa 1280 × 720 y la cámara mostraba franjas vacías a los lados.
* **Solución:** el recorrido se calculó como (1920 − 1280) / 2 = 320 y, además, se pusieron límites de cámara iguales al borde de cada imagen para que una ventana más ancha tampoco muestre zonas vacías.
* **Desafío:** con el `ButtonGroup` el botón activo y los demás se veían iguales.
* **Solución:** el monitor activo usa el estilo principal (amarillo) y los otros el secundario (verde).
* **Desafío:** un alimento sobre la nevera quedaba tapado por el mensaje superior, y el botón "Jugar otra vez" no se leía sobre la tarjeta clara del resultado.
* **Solución:** se movió ese lugar al alféizar de la ventana y el botón usa el estilo principal.
* **Desafío:** había que confirmar que la cámara no dejara la vista desplazada al volver al menú.
* **Solución:** se comprobó con una ejecución automática que, al liberar la escena, el `canvas_transform` vuelve a (0, 0) y el menú se ve normal.

### Estado Final

El niño ve tres zonas del colegio por cámaras que patrullan solas, cambia de monitor con CAM 01/02/03 y busca los alimentos saludables; cada cámara continúa su recorrido aunque no se esté viendo.

## [2026-11-24] - Laboratorio 14: Exportación y Publicación

### Actividades Realizadas

* Se instalaron las plantillas de exportación de Godot 4.7.2 (Windows x86_64 y Web).
* Se creó el preset **Windows Desktop** (`build/windows/MiPlatoSaludable.exe`, sin depuración, paquete incrustado) y se revisó el preset **Web** (`build/web/index.html`, sin hilos ni cabeceras de aislamiento).
* Se excluyeron del producto las pruebas, GdUnit4, los reportes y la documentación, y se agregó `tests/test_export_presets.gd` para vigilar esa configuración (80/80 pruebas).
* Se marcó la versión `1.0.0` en el proyecto y en Créditos.
* Se probaron las versiones exportadas fuera del editor y la versión Web en Google Chrome, incluida la recarga de la página para comprobar el guardado.
* Se prepararon `MiPlatoSaludable_Windows_v1.0.0.zip` y `MiPlatoSaludable_Web_itchio.zip` (con `index.html` en la raíz) y el texto de la página de itch.io.

### Desafíos y Soluciones

* **Desafío:** el `.exe` no se pudo abrir con Wine en el entorno de compilación.
* **Solución:** se verificó que el archivo es un ejecutable PE de 64 bits, se ejecutó el mismo paquete exportado con el motor en modo producto y se probó la versión Web completa; la prueba con doble clic queda para un PC con Windows.
* **Desafío:** en la versión Web los botones de cámara se probaron con clics por coordenadas y el primer clic cayó en el borde del botón.
* **Solución:** se midieron las posiciones en la captura y se repitió la prueba: CAM 02 y CAM 03 cambian correctamente.
* **Desafío:** la exportación con datos del ejecutable (ícono, empresa) exige `rcedit`.
* **Solución:** se desactivó `application/modify_resources` para que la exportación funcione en cualquier equipo.

### Estado Final

El juego tiene un ejecutable de Windows, una versión Web probada en el navegador y un paquete listo para itch.io (versión `v1.0.0`).

### Retrospectiva del semestre

* **Qué funcionó:** crecer guía por guía sobre la misma arquitectura (EventBus, GlobalManager, FSM, Resources); cada guía nueva se pudo agregar sin reescribir las anteriores, y las pruebas de la Guía 10 avisaron cuando algo se rompía.
* **Qué mejoraría:** escribir las pruebas desde el principio y no al final; probar con niños reales en tabletas.
* **Lo más importante que aprendí:** que un juego educativo no es solo la mecánica: cada efecto (el ayudante, los shaders, las cámaras) se adaptó para enseñar algo y no solo para verse bien.

