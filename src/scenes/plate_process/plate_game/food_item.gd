# res://src/scenes/plate_process/plate_game/food_item.gd
# Lab 6: Máquina de Estado Finito (FSM) de un alimento arrastrable.
#
#   APARECIENDO → DISPONIBLE → ARRASTRANDO ─┬→ UBICADO      (grupo correcto, estado final)
#                     ↑                      ├→ RECHAZADO → DISPONIBLE   (grupo incorrecto)
#                     └──────────────────────┘  (se soltó fuera del plato)
#
# Cada instancia tiene su propio estado. Las animaciones (Tween) se eligen según la
# combinación previous_state → current_state, es decir, responden a la TRANSICIÓN.
extends CharacterBody2D

# Lab 8: avisa cada transición para que el controlador muestre instrucciones progresivas
signal state_changed(food: Node, from_state: int, to_state: int)

enum FoodState {
	APARECIENDO,
	DISPONIBLE,
	ARRASTRANDO,
	UBICADO,
	RECHAZADO,
}

@export var appear_duration: float = 0.35
@export var reject_duration: float = 0.7
@export var tray_scale: float = 0.62
@export var placed_scale: float = 0.42
# Lab 11: cuántos toques necesita la pista completa (anillo en 3 partes)
@export var hint_steps: int = 3

@onready var timer: Timer = $Timer
@onready var sprite: Sprite2D = $Sprite2D
@onready var lbl_name: Label = $LblName
@onready var hint_ring: Node2D = $HintRing
@onready var lbl_group: Label = $LblGroup
# Lab 12: sprite auxiliar del contorno y material de la onda (se quita cuando no se usa)
@onready var outline_sprite: Sprite2D = $Sprite2D/OutlineSprite
var wave_material: ShaderMaterial

var food_id: String = ""
var home_tray: Node2D = null
var current_state: FoodState = FoodState.APARECIENDO
var previous_state: FoodState = FoodState.APARECIENDO
var mouse_over: bool = false
var hovered_sector: Area2D = null
var hint_level: int = 0


func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	timer.timeout.connect(_on_timer_timeout)
	sprite.texture = load(GlobalManager.food_texture_path(food_id))
	# Lab 12: el contorno usa la misma textura; los efectos empiezan apagados
	outline_sprite.texture = sprite.texture
	wave_material = sprite.material
	sprite.material = null
	outline_sprite.visible = false
	lbl_name.text = GlobalManager.foods[food_id]["name"]
	timer.start(appear_duration)
	animate_appear()


# --- Transiciones ---------------------------------------------------------------------

func change_state(next_state: FoodState) -> bool:
	var valid_transition := false
	match current_state:
		FoodState.APARECIENDO:
			valid_transition = next_state == FoodState.DISPONIBLE
		FoodState.DISPONIBLE:
			valid_transition = next_state == FoodState.ARRASTRANDO
		FoodState.ARRASTRANDO:
			valid_transition = (
				next_state == FoodState.UBICADO
				or next_state == FoodState.RECHAZADO
				or next_state == FoodState.DISPONIBLE
			)
		FoodState.RECHAZADO:
			valid_transition = next_state == FoodState.DISPONIBLE
		FoodState.UBICADO:
			valid_transition = false  # fin del ciclo de vida
	if not valid_transition:
		return false

	previous_state = current_state
	current_state = next_state
	play_transition_animation(previous_state, current_state)
	_refresh_effects()
	_play_transition_sound(previous_state, current_state)
	_update_hint_visibility()
	state_changed.emit(self, previous_state, current_state)
	if current_state == FoodState.RECHAZADO:
		timer.start(reject_duration)
	return true


func _on_timer_timeout() -> void:
	match current_state:
		FoodState.APARECIENDO:
			change_state(FoodState.DISPONIBLE)
		FoodState.RECHAZADO:
			change_state(FoodState.DISPONIBLE)


# --- Comportamiento por estado --------------------------------------------------------

func _physics_process(delta: float) -> void:
	match current_state:
		FoodState.APARECIENDO:
			pass
		FoodState.DISPONIBLE:
			process_disponible(delta)
		FoodState.ARRASTRANDO:
			process_arrastrando(delta)
		FoodState.UBICADO:
			pass
		FoodState.RECHAZADO:
			pass


func process_disponible(_delta: float) -> void:
	# Pequeño aumento al pasar el puntero: indica que se puede tomar
	var target: float = tray_scale * (1.1 if mouse_over else 1.0)
	sprite.scale = sprite.scale.lerp(Vector2.ONE * target, 0.2)
	if mouse_over and Input.is_action_just_pressed("interact"):
		change_state(FoodState.ARRASTRANDO)
	# Lab 11: el jugador pide una pista con clic derecho; la acción vive en handle_click()
	elif mouse_over and Input.is_action_just_pressed("hint"):
		handle_click()


func process_arrastrando(_delta: float) -> void:
	global_position = get_global_mouse_position()
	_update_hovered_sector()
	if Input.is_action_just_released("interact"):
		release_food()


func release_food() -> void:
	var sector: Area2D = get_sector()
	_clear_hover()
	if sector == null:
		change_state(FoodState.DISPONIBLE)
		return
	# La regla vive en GlobalManager; el sector solo reacciona al resultado
	var correct: bool = GlobalManager.is_correct(food_id, sector.group_id)
	if correct and change_state(FoodState.UBICADO):
		sector.activate()
		animate_to_plate(sector.random_point_inside())
		if home_tray:
			home_tray.release()
	elif not correct:
		change_state(FoodState.RECHAZADO)
		sector.reject()
	# La interfaz comunica la jugada; GlobalManager actualiza puntaje y emite el resultado
	EventBus.food_placed.emit(food_id, sector.group_id)


func get_sector() -> Area2D:
	for area in $InteractionArea.get_overlapping_areas():
		if area.is_in_group("plate_sector"):
			return area
	return null


func _update_hovered_sector() -> void:
	var sector: Area2D = get_sector()
	if sector != hovered_sector:
		_clear_hover()
		hovered_sector = sector
		if sector:
			sector.set_highlight(true)


func _clear_hover() -> void:
	if hovered_sector and is_instance_valid(hovered_sector):
		hovered_sector.set_highlight(false)
	hovered_sector = null


func lock() -> void:
	# Usado por el controlador al terminar la partida: bloquea interacciones
	if mouse_over:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	input_pickable = false
	set_physics_process(false)
	_clear_hover()


# --- Animaciones programáticas (Tween) ------------------------------------------------

func play_transition_animation(from_state: FoodState, to_state: FoodState) -> void:
	match [from_state, to_state]:
		[FoodState.APARECIENDO, FoodState.DISPONIBLE]:
			animate_appear_to_available()
		[FoodState.DISPONIBLE, FoodState.ARRASTRANDO]:
			animate_available_to_dragging()
		[FoodState.ARRASTRANDO, FoodState.DISPONIBLE]:
			animate_back_to_tray()
		[FoodState.ARRASTRANDO, FoodState.UBICADO]:
			animate_dragging_to_placed()
		[FoodState.ARRASTRANDO, FoodState.RECHAZADO]:
			animate_rejected()
		[FoodState.RECHAZADO, FoodState.DISPONIBLE]:
			animate_back_to_tray()


func animate_appear() -> void:
	sprite.scale = Vector2.ZERO
	lbl_name.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE * tray_scale, appear_duration) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func animate_appear_to_available() -> void:
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "rotation", TAU, 0.35)
	tween.tween_property(lbl_name, "modulate:a", 1.0, 0.3)
	tween.chain().tween_property(sprite, "rotation", 0.0, 0.0)


func animate_available_to_dragging() -> void:
	z_index = 10
	lbl_name.hide()
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.25, 0.95) * tray_scale, 0.07)
	tween.tween_property(sprite, "scale", Vector2(1.0, 1.1) * tray_scale * 1.15, 0.07)
	tween.tween_property(sprite, "scale", Vector2.ONE * tray_scale * 1.15, 0.08)


func animate_back_to_tray() -> void:
	# Lab 10 (Issue #4): sin bandeja asignada el alimento se queda donde está en vez de fallar
	var target: Vector2 = home_tray.global_position if is_instance_valid(home_tray) else global_position
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "global_position", target, 0.25) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "scale", Vector2.ONE * tray_scale, 0.2)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.25)
	tween.chain().tween_callback(func() -> void:
		z_index = 0
		lbl_name.show()
	)


func animate_dragging_to_placed() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.2, 0.8) * tray_scale, 0.08)
	tween.tween_property(sprite, "scale", Vector2(0.9, 1.1) * placed_scale, 0.08)
	tween.tween_property(sprite, "scale", Vector2.ONE * placed_scale, 0.1)


func animate_to_plate(target: Vector2) -> void:
	z_index = 5
	input_pickable = false
	# Lab 11: un alimento ubicado ya no es visible para el sensor del ayudante
	collision_layer = 0
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "global_position", target, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "rotation", randf_range(-0.4, 0.4), 0.3)


func animate_rejected() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color(1.0, 0.45, 0.45), 0.08)
	for i in 3:
		tween.tween_property(sprite, "rotation", 0.3, 0.06)
		tween.tween_property(sprite, "rotation", -0.3, 0.06)
	tween.tween_property(sprite, "rotation", 0.0, 0.05)


# --- Lab 8: convenciones de interfaz y retroalimentación -------------------------------

# El cursor cambia a "mano" sobre un alimento que se puede tomar (convención de arrastre)
func _on_mouse_entered() -> void:
	mouse_over = true
	_refresh_effects()
	if current_state == FoodState.DISPONIBLE:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)


func _on_mouse_exited() -> void:
	mouse_over = false
	_refresh_effects()
	if current_state != FoodState.ARRASTRANDO:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _play_transition_sound(from_state: FoodState, to_state: FoodState) -> void:
	match [from_state, to_state]:
		[FoodState.DISPONIBLE, FoodState.ARRASTRANDO]:
			Input.set_default_cursor_shape(Input.CURSOR_DRAG)
			EventBus.sound_requested.emit("pick")
		[FoodState.ARRASTRANDO, FoodState.DISPONIBLE]:
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
			EventBus.sound_requested.emit("drop")
		[FoodState.ARRASTRANDO, FoodState.UBICADO], [FoodState.ARRASTRANDO, FoodState.RECHAZADO]:
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)


# Pulso suave para llamar la atención cuando el niño lleva un rato sin jugar
func nudge() -> void:
	if current_state != FoodState.DISPONIBLE:
		return
	var tween := create_tween()
	for i in 2:
		tween.tween_property(sprite, "scale", Vector2.ONE * tray_scale * 1.25, 0.15)
		tween.tween_property(sprite, "scale", Vector2.ONE * tray_scale, 0.15)


# --- Lab 11: interacción compartida por el jugador y el ayudante autónomo ----------------

# Revela una parte de la pista: el anillo se llena con el color del grupo y, al completarse,
# aparece el nombre del grupo. No revisa el mouse ni el clic: eso es de quien la invoca.
# Devuelve true si la interacción se pudo hacer.
func handle_click() -> bool:
	match current_state:
		FoodState.DISPONIBLE:
			if needs_hint() == false:
				return false
			hint_level += 1
			var group: Dictionary = GlobalManager.groups[GlobalManager.foods[food_id]["group"]]
			hint_ring.show_hint(float(hint_level) / hint_steps, group["color"])
			animate_interaction()
			if hint_level >= hint_steps:
				lbl_group.text = group["short"]
				_update_hint_visibility()
				_refresh_effects()
				EventBus.sound_requested.emit("hint")
			return true
		_:
			return false


# Interfaz para sistemas externos (el ayudante, una prueba automatizada): misma lógica que el jugador
func interact_agent() -> bool:
	return handle_click()


func needs_hint() -> bool:
	return hint_level < hint_steps


func animate_interaction() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.18, 0.88) * tray_scale, 0.06)
	tween.tween_property(sprite, "scale", Vector2.ONE * tray_scale, 0.12) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# El anillo acompaña al alimento mientras está en la mesa; el nombre del grupo solo en reposo
func _update_hint_visibility() -> void:
	hint_ring.visible = current_state != FoodState.UBICADO
	lbl_group.visible = not needs_hint() and current_state == FoodState.DISPONIBLE


# --- Lab 12: efectos con shaders según el estado ------------------------------------------

func _refresh_effects() -> void:
	# Contorno: alimento que se puede tomar y está bajo el puntero (Reto 1: también al rechazarse)
	outline_sprite.visible = (is_interactable() and mouse_over) or current_state == FoodState.RECHAZADO
	if outline_sprite.visible:
		_update_outline_style()
	# Onda: solo mientras el niño lleva el alimento hacia el plato
	if wave_material:
		sprite.material = wave_material if current_state == FoodState.ARRASTRANDO else null


func is_interactable() -> bool:
	match current_state:
		FoodState.DISPONIBLE:
			return true
		_:
			return false


# Reto 1: color y grosor del contorno según el estado y la pista
func _update_outline_style() -> void:
	var color := Color(1.0, 0.85, 0.2)  # se puede tomar
	var size := 4.0
	if current_state == FoodState.RECHAZADO:
		color = Color(1.0, 0.3, 0.3)  # no va en ese grupo
		size = 5.0
	elif not needs_hint():
		color = GlobalManager.groups[GlobalManager.foods[food_id]["group"]]["color"]  # pista completa
		size = 5.0
	var mat := outline_sprite.material as ShaderMaterial
	mat.set_shader_parameter("outline_color", color)
	mat.set_shader_parameter("outline_size", size)

