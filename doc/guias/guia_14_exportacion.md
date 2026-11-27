# Guía 14 · Exportación y publicación del proyecto

**Etapa del proyecto:** `lab-14` · tags `lab-14-final` y `v1.0.0`

## Presets de exportación

| Preset | Ruta | Opciones importantes |
|---|---|---|
| **Windows Desktop** | `build/windows/MiPlatoSaludable.exe` | x86_64, **sin depuración**, `embed_pck = true` (un solo archivo: el paquete del juego va dentro del `.exe`) |
| **Web** | `build/web/index.html` | Sin hilos (`thread_support = false`) y **sin** cabeceras de aislamiento de origen: funciona en itch.io y en cualquier servidor sin configuración |

Ambos excluyen `tests/*`, `addons/gdUnit4/*`, `reports/*`, `doc/*` y `*.md`: las pruebas y la documentación no viajan con el juego. La prueba `tests/test_export_presets.gd` revisa estas reglas.

## Cómo exportar

1. **Editor → Administrar plantillas de exportación**: instalar las plantillas de **Godot 4.7.2** (Windows x86_64 y Web).
2. **Proyecto → Exportar… → Windows Desktop → Exportar proyecto**, desactivar *Exportar con depuración*.
3. **Proyecto → Exportar… → Web → Exportar proyecto**, desactivar *Exportar con depuración*.

Por consola (lo mismo, sin abrir el editor):

```bash
godot --headless --path . --export-release "Windows Desktop" build/windows/MiPlatoSaludable.exe
godot --headless --path . --export-release "Web" build/web/index.html
```

`build/` está en `.gitignore`: los ejecutables no se suben al repositorio.

## Verificación de las versiones exportadas

| Verificación | Cómo | Resultado |
|---|---|---|
| El `.exe` es un ejecutable de Windows válido | `file MiPlatoSaludable.exe` → `PE32+ executable (GUI) x86-64` | ✅ 112 MB (motor + paquete de 2,9 MB) |
| El paquete exportado funciona fuera del editor | Se exportó el `.pck` del preset de Windows y se ejecutó con el motor en modo producto (`--main-pack`) | ✅ Arranca en la bienvenida, sin errores |
| El paquete no contiene pruebas ni GdUnit4 | Búsqueda de rutas `tests/`, `addons/gdUnit4/`, `doc/` dentro del `.exe` | ✅ Solo aparece la línea del plugin en la configuración |
| Versión Web en un navegador real | Servidor local + Google Chrome (WebGL por software) | ✅ Bienvenida → nombre → menú → Cámaras del colegio → CAM 02 → CAM 03 |
| El progreso se guarda en la Web | Recargar la página | ✅ Entra directo al menú con "¡Hola, Valentina!" (IndexedDB) |
| Pruebas automatizadas | GdUnit4 | ✅ **80/80** (`doc/qa/gdunit_ejecucion_3_version_1_0.txt`) |

**Pendiente en un PC con Windows:** hacer doble clic en el `.exe` y jugar una partida de cada modo. En el entorno de compilación no se pudo abrir con Wine.

## Paquetes de entrega

| Archivo | Contenido | Tamaño |
|---|---|---|
| `MiPlatoSaludable_Windows_v1.0.0.zip` | `MiPlatoSaludable.exe` + `LEEME.txt` | ≈ 41 MB |
| `MiPlatoSaludable_Web_itchio.zip` | Los 9 archivos de `build/web`, **`index.html` en la raíz** | ≈ 13 MB |

## Publicación en itch.io

1. Iniciar sesión en itch.io → **Upload new project**.
2. **Title:** `Producción de Videojuegos, 2026-II, Ronaldo Congo Cancelado, Vertical Slice 1`
3. **Kind of project:** HTML.
4. **Uploads:** subir `MiPlatoSaludable_Web_itchio.zip` y marcar **This file will be played in the browser**.
5. **Embed options:** tamaño **1280 × 720**; activar *Fullscreen button*; *Mobile friendly* opcional (el juego usa mouse).
6. **Description:** pegar el texto de abajo.
7. **Visibility:** **Draft** → Save. Abrir **Secret URL** y probarla en una ventana de incógnito, sin iniciar sesión.

### Descripción para itch.io

```
Mi Plato Saludable es un juego educativo para niños que enseña el Plato saludable de la Familia Colombiana (Guías Alimentarias del ICBF).

Qué puedes hacer:
- Armar mi plato: arrastra cada alimento a su grupo del plato. Platito, un platico volador con inteligencia artificial (máquina de estados, sensor RayCast2D y energía), te da pistas pintando el anillo del alimento con el color de su grupo.
- Lonchera Express: misión de 3 días armando loncheras saludables para los niños del colegio, con meta de estrellas y diploma final.
- Ganar estrellas: atrapa frutas y verduras y esquiva los ultraprocesados.
- Cámaras del colegio: mira la cocina, el comedor y la huerta por 3 cámaras que se mueven solas y encuentra los alimentos saludables escondidos.

Mejoras sobre las guías: el ayudante autónomo da pistas educativas en vez de jugar por el niño; los shaders comunican el estado de cada alimento (contorno amarillo, del color del grupo o rojo, onda al arrastrar y brillo del plato); las cámaras se convirtieron en un juego de búsqueda con límites de cámara y un shader de monitor; bienvenida con nombre y avatar, progreso guardado y 80 pruebas automatizadas con GdUnit4.

Controles: mouse (clic izquierdo para tomar y arrastrar, clic derecho para pedir una pista) y teclado A/D o flechas en el minijuego.
Hecho con Godot 4.7.
```

## Problemas encontrados

* **El `.exe` no se pudo abrir con Wine** en el entorno de compilación (falla al iniciar incluso un comando vacío). Para no entregar algo sin probar, se ejecutó el **mismo paquete** que va dentro del `.exe` con el motor en modo producto, se verificó que el archivo es un ejecutable PE de 64 bits y se probó la versión Web completa en Chrome. Falta la prueba final con doble clic en un PC con Windows.
* **Íconos del `.exe`.** Cambiar el ícono y los datos del ejecutable requiere `rcedit`; se dejó `application/modify_resources = false` para que la exportación no falle en equipos sin esa herramienta.
* **"Funciona en mi máquina".** La versión Web guarda el progreso en el almacenamiento del navegador: cada navegador (y cada modo incógnito) empieza con la bienvenida. Es el comportamiento esperado.
