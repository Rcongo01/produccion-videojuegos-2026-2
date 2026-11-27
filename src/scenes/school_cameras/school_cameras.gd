# res://src/scenes/school_cameras/school_cameras.gd
# Lab 13: "Cámaras del colegio". Tres habitaciones panorámicas (1920 x 960) en regiones distintas
# del mundo 2D, una Camera2D por habitación que patrulla sola con un Tween en bucle y monitores
# (CAM 01 / 02 / 03) en un CanvasLayer para elegir cuál se ve. El niño busca los alimentos
# saludables escondidos en las tres cámaras y evita los ultraprocesados.
extends Node2D

const ITEM_SCENE := preload("res://src/scenes/school_cameras/hidden_food.tscn")
const STAR_TEXTURE := preload("res://src/assets/foods/estrella.png")
const HEALTHY := ["manzana", "banano", "zanahoria", "brocoli", "tomate", "naranja", "mango", "fresa", "pera",
	"sandia", "uvas", "aguacate", "huevo", "pescado", "frijoles", "leche", "queso", "arepa", "papa", "agua"]
const JUNK := ["gaseosa", "papas_fritas", "chocolatina", "gomitas", "hamburguesa", "perro_caliente", "dona",
	"galletas", "jugo_caja", "refresco"]
const ROOM_NAMES := ["Cocina del colegio", "Comedor", "Huerta escolar"]
# Lugares donde puede aparecer un alimento, en píxeles de la imagen (esquina superior izquierda = 0, 0)
# Quedan entre la barra superior y los monitores para que la cámara los muestre
const ROOM_SLOTS := [
	[Vector2(1330, 318), Vector2(480, 555), Vector2(760, 555), Vector2(1260, 555), Vector2(1450, 555), Vector2(1830, 555)],
	[Vector2(245, 550), Vector2(425, 550), Vector2(885, 550), Vector2(1065, 550), Vector2(1525, 550), Vector2(1705, 550)],
	[Vector2(190, 300), Vector2(450, 625), Vector2(700, 625), Vector2(960, 625), Vector2(1320, 625), Vector2(1840, 640)],
]
const ROOM_SIZE := Vector2(1920, 960)

@export var healthy_per_room: int = 3
@export var junk_per_room: int = 2
@export var pan_x: float = 320.0  # (1920 - 1280) / 2: la cámara nunca sale de la imagen
@export var pan_y: float = 110.0  # (960 - 720) / 2, con margen

@onready var camera_a: Camera2D = $RoomA/CameraA
@onready var camera_b: Camera2D = $RoomB/CameraB
@onready var camera_c: Camera2D = $RoomC/CameraC
@onready var rooms: Array[Sprite2D] = [$RoomA, $RoomB, $RoomC]
@onready var btn_camera_a: Button = $UI/Cameras/BtnCameraA
@onready var btn_camera_b: Button = $UI/Cameras/BtnCameraB
@onready var btn_camera_c: Button = $UI/Cameras/BtnCameraC
@onready var monitor: ColorRect = $UI/Monitor
@onready var lbl_cam: Label = $UI/CamInfo/LblCam
@onready var lbl_rec: Label = $UI/CamInfo/LblRec
@onready var lbl_found: Label = $UI/Stats/LblFound
@onready var lbl_time: Label = $UI/Stats/LblTime
@onready var lbl_message: Label = $UI/Message/LblMessage
@onready var message_panel: PanelContainer = $UI/Message
@onready var result_popup: Panel = $UI/ResultPopup
@onready var result_title: Label = $UI/ResultPopup/Center/Card/VBox/LblTitle
@onready var result_text: Label = $UI/ResultPopup/Center/Card/VBox/LblText
@onready var result_stars: HBoxContainer = $UI/ResultPopup/Center/Card/VBox/Stars
@onready var btn_again: Button = $UI/ResultPopup/Center/Card/VBox/HBoxButtons/BtnAgain

var cameras: Array[Camera2D] = []
var active_camera: int = 0
var found_by_room: Array[int] = [0, 0, 0]
var wrong_taps: int = 0
var elapsed: float = 0.0
var finished: bool = false
var static_tween: Tween = null


func _ready() -> void:
	cameras = [camera_a, camera_b, camera_c]
	for i in cameras.size():
		_set_camera_limits(cameras[i], rooms[i])
	# Los Tweens se crean UNA vez: al cambiar de cámara cada una sigue donde iba
	animate_camera_a()
	animate_camera_b()
	animate_camera_c()
	btn_camera_a.pressed.connect(_on_camera_a_pressed)
	btn_camera_b.pressed.connect(_on_camera_b_pressed)
	btn_camera_c.pressed.connect(_on_camera_c_pressed)
	btn_again.pressed.connect(func() -> void: EventBus.navigation_requested.emit(scene_file_path, true))
	result_popup.hide()
	_spawn_items()
	_select_camera(0)
	_show_message("Busca %d alimentos saludables en las 3 cámaras. ¡No toques los ultraprocesados!" % total_healthy())
	var blink := create_tween().set_loops()
	blink.tween_property(lbl_rec, "modulate:a", 0.25, 0.6)
	blink.tween_property(lbl_rec, "modulate:a", 1.0, 0.6)


func _process(delta: float) -> void:
	if finished:
		return
	elapsed += delta
	lbl_time.text = "Tiempo: %s" % _clock(elapsed)


# --- Cámaras: movimiento panorámico automático (Reto 1: un patrón distinto por cámara) ----

# CAM 01: recorrido horizontal, como en la guía
func animate_camera_a() -> void:
	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera_a, "position:x", -pan_x, 4.0)
	tween.tween_property(camera_a, "position:x", pan_x, 4.0)


# CAM 02: horizontal lento y, en paralelo, sube y baja con otro ritmo
func animate_camera_b() -> void:
	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera_b, "position:x", -pan_x, 5.0)
	tween.tween_property(camera_b, "position:x", pan_x, 5.0)
	var vertical := create_tween().set_loops()
	vertical.set_trans(Tween.TRANS_SINE)
	vertical.set_ease(Tween.EASE_IN_OUT)
	vertical.tween_property(camera_b, "position:y", pan_y, 3.0)
	vertical.tween_property(camera_b, "position:y", -pan_y * 0.6, 3.0)


# CAM 03: recorre las 4 esquinas de la huerta y se detiene un momento en cada una
func animate_camera_c() -> void:
	var corners := [Vector2(-pan_x, -pan_y), Vector2(pan_x, -pan_y), Vector2(pan_x, pan_y), Vector2(-pan_x, pan_y)]
	camera_c.position = corners[3]
	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	for corner in corners:
		tween.tween_property(camera_c, "position", corner, 2.5)
		tween.tween_interval(0.6)


# Límites = borde de la imagen: aunque la ventana sea más ancha, nunca se ve una zona vacía
func _set_camera_limits(camera: Camera2D, room: Sprite2D) -> void:
	var top_left: Vector2 = room.global_position - ROOM_SIZE / 2.0
	camera.limit_left = int(top_left.x)
	camera.limit_top = int(top_left.y)
	camera.limit_right = int(top_left.x + ROOM_SIZE.x)
	camera.limit_bottom = int(top_left.y + ROOM_SIZE.y)


# --- Alternar cámaras ---------------------------------------------------------------------

func _on_camera_a_pressed() -> void:
	_select_camera(0)


func _on_camera_b_pressed() -> void:
	_select_camera(1)


func _on_camera_c_pressed() -> void:
	_select_camera(2)


func _select_camera(index: int) -> void:
	if index != active_camera:
		EventBus.sound_requested.emit("click")
	active_camera = index
	# Solo una cámara habilitada controla la vista; las otras siguen moviéndose sin verse
	for i in cameras.size():
		cameras[i].enabled = i == index
	var buttons: Array[Button] = [btn_camera_a, btn_camera_b, btn_camera_c]
	for i in buttons.size():
		buttons[i].set_pressed_no_signal(i == index)
		# El monitor activo es amarillo (acción principal); los otros, verdes
		buttons[i].theme_type_variation = &"" if i == index else &"SecondaryButton"
	lbl_cam.text = "CAM %02d · %s" % [index + 1, ROOM_NAMES[index]]
	_play_static()


# "Estática" del monitor al cambiar: el shader la dibuja, aquí solo se anima su uniform
func _play_static() -> void:
	if static_tween and static_tween.is_valid():
		static_tween.kill()
	var mat := monitor.material as ShaderMaterial
	mat.set_shader_parameter("static_amount", 1.0)
	static_tween = create_tween()
	static_tween.tween_method(func(v: float) -> void: mat.set_shader_parameter("static_amount", v), 1.0, 0.0, 0.35)


# --- La búsqueda --------------------------------------------------------------------------

func total_healthy() -> int:
	return healthy_per_room * rooms.size()


func total_found() -> int:
	return found_by_room.reduce(func(a: int, b: int) -> int: return a + b, 0)


func _spawn_items() -> void:
	var healthy_pool: Array = HEALTHY.duplicate()
	var junk_pool: Array = JUNK.duplicate()
	healthy_pool.shuffle()
	junk_pool.shuffle()
	for room_index in rooms.size():
		var slots: Array = ROOM_SLOTS[room_index].duplicate()
		slots.shuffle()
		for k in healthy_per_room + junk_per_room:
			var healthy := k < healthy_per_room
			var item = ITEM_SCENE.instantiate()
			item.setup(healthy_pool.pop_back() if healthy else junk_pool.pop_back(), healthy, room_index)
			# Coordenadas de la imagen -> coordenadas locales de la habitación (el sprite está centrado)
			item.position = slots[k] - ROOM_SIZE / 2.0
			item.picked.connect(_on_item_picked)
			rooms[room_index].add_child(item)
	_update_counters()


func _on_item_picked(item: Area2D) -> void:
	if finished:
		return
	var food_name: String = _food_name(item.food_id)
	if item.healthy:
		found_by_room[item.room_index] += 1
		item.collect()
		EventBus.sound_requested.emit("correct")
		_update_counters()
		if total_found() >= total_healthy():
			_show_message("¡Bien! %s es saludable. ¡Los encontraste todos!" % food_name)
			_finish()
		else:
			_show_message("¡Bien! %s es saludable. Te faltan %d." % [food_name, total_healthy() - total_found()])
	else:
		wrong_taps += 1
		item.reject()
		EventBus.sound_requested.emit("wrong")
		_show_message("¡Ojo! %s es un ultraprocesado. Busca frutas, verduras y alimentos naturales." % food_name)


func _update_counters() -> void:
	lbl_found.text = "Encontrados: %d / %d" % [total_found(), total_healthy()]
	var buttons: Array[Button] = [btn_camera_a, btn_camera_b, btn_camera_c]
	for i in buttons.size():
		var check := " ✓" if found_by_room[i] >= healthy_per_room else ""
		buttons[i].text = "CAM %02d  %d/%d%s" % [i + 1, found_by_room[i], healthy_per_room, check]


func stars() -> int:
	if wrong_taps == 0:
		return 3
	return 2 if wrong_taps <= 2 else 1


func _finish() -> void:
	finished = true
	EventBus.sound_requested.emit("win")
	result_title.text = "¡Encontraste todo, %s!" % GlobalManager.display_name()
	result_text.text = "Hallaste los %d alimentos saludables en %s.\nToques a ultraprocesados: %d." % [
		total_healthy(), _clock(elapsed), wrong_taps]
	for i in 3:
		var star := TextureRect.new()
		star.texture = STAR_TEXTURE
		star.custom_minimum_size = Vector2(64, 64)
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.modulate = Color.WHITE if i < stars() else Color(0.3, 0.3, 0.3, 0.6)
		result_stars.add_child(star)
	result_popup.show()


func _show_message(text: String) -> void:
	lbl_message.text = text
	message_panel.modulate.a = 0.0
	create_tween().tween_property(message_panel, "modulate:a", 1.0, 0.2)


func _food_name(id: String) -> String:
	var ingredient = GlobalManager.get_ingredient(id)
	if ingredient:
		return ingredient.display_name
	if GlobalManager.foods.has(id):
		return GlobalManager.foods[id]["name"]
	return id.capitalize()


func _clock(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]


func _exit_tree() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
