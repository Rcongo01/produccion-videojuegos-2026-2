# res://src/scenes/plate_process/plate_game/platito_helper.gd
# Lab 11: agente autónomo "Platito". Percibe con un RayCast2D, decide con una FSM y actúa
# llamando interact_agent() de los alimentos: revela la pista de su grupo del plato.
#
#   BUSCANDO ──(el rayo ve un alimento que necesita pista y hay energía)──> MOVIENDOSE
#   MOVIENDOSE ──(llegó a interact_distance)──> INTERACTUANDO
#   MOVIENDOSE / INTERACTUANDO ──(el objetivo ya no es válido)──> BUSCANDO
#   cualquier estado ──(energía = 0)──> SIN_ENERGIA ──(energía llena)──> BUSCANDO
extends Node2D

signal agent_state_changed(new_state: int)
signal hint_given(food: Node2D, complete: bool)

const FoodState = preload("res://src/scenes/plate_process/plate_game/food_item.gd").FoodState

enum AgentState {
	BUSCANDO,
	MOVIENDOSE,
	INTERACTUANDO,
	SIN_ENERGIA,
}

@export var speed: float = 120.0
@export var interact_distance: float = 60.0
@export var interact_cooldown: float = 0.6
@export var energy_max: float = 100.0
@export var energy_drain: float = 3.0
@export var energy_cost: float = 10.0
@export var energy_regen: float = 20.0
@export var scan_speed: float = 3.0
@export var ray_length: float = 900.0
# Zona de la mesa donde vuela: cubre todas las bandejas, sin entrar al panel de información
@export var play_area: Rect2 = Rect2(60, 100, 790, 570)
# Largo máximo del haz que se dibuja (el sensor real mide ray_length)
@export var beam_max_length: float = 240.0

@onready var sprite: Sprite2D = $Sprite
@onready var raycast: RayCast2D = $RayCast2D
@onready var beam: Line2D = $Beam
@onready var energy_bar: ProgressBar = $EnergyBar
@onready var energy_fill: StyleBoxFlat = StyleBoxFlat.new()

var current_state: AgentState = AgentState.BUSCANDO
var target: Node2D = null
var cooldown: float = 0.0
var energy: float = 0.0
var wander_timer: float = 0.0
var wander_dir: Vector2 = Vector2.RIGHT
var scan_angle: float = 0.0
var hints_given: int = 0
var life_time: float = 0.0


func _ready() -> void:
	energy = energy_max
	wander_timer = randf_range(1.0, 3.0)
	raycast.target_position = Vector2(ray_length, 0.0)
	energy_bar.min_value = 0.0
	energy_bar.max_value = energy_max
	energy_bar.value = energy
	energy_fill.set_corner_radius_all(3)
	energy_bar.add_theme_stylebox_override("fill", energy_fill)
	var energy_bg := StyleBoxFlat.new()
	energy_bg.bg_color = Color(0.06, 0.12, 0.1, 0.85)
	energy_bg.set_corner_radius_all(3)
	energy_bar.add_theme_stylebox_override("background", energy_bg)
	update_energy_bar()
	transition_state(AgentState.BUSCANDO)


func _physics_process(delta: float) -> void:
	cooldown = max(cooldown - delta, 0.0)
	match current_state:
		AgentState.BUSCANDO:
			process_buscando(delta)
		AgentState.MOVIENDOSE:
			process_moviendo(delta)
		AgentState.INTERACTUANDO:
			process_interactuando()
		AgentState.SIN_ENERGIA:
			process_sin_energia(delta)
	_keep_inside_table()
	_animate_flight(delta)
	update_energy_bar()


func transition_state(new_state: AgentState) -> void:
	current_state = new_state
	match current_state:
		AgentState.BUSCANDO:
			sprite.modulate = Color(1.0, 0.8, 0.2, 1.0)
		AgentState.MOVIENDOSE:
			sprite.modulate = Color(0.2, 0.8, 1.0, 1.0)
		AgentState.INTERACTUANDO:
			sprite.modulate = Color(0.8, 0.8, 0.2, 1.0)
		AgentState.SIN_ENERGIA:
			sprite.modulate = Color(0.25, 0.25, 0.25, 1.0)
	beam.visible = current_state == AgentState.BUSCANDO
	agent_state_changed.emit(current_state)


# --- Percepción: reglas que hacen válido a un objetivo ------------------------------------

func is_valid_target(food: Node2D) -> bool:
	if food == null or not is_instance_valid(food):
		return false
	if not food.has_method("interact_agent"):
		return false
	# Solo alimentos que puede alcanzar volando por la mesa
	if not play_area.grow(interact_distance * 0.9).has_point(food.global_position):
		return false
	# ...que están en la mesa y todavía no tienen la pista completa
	return food.current_state == FoodState.DISPONIBLE and food.needs_hint()


func process_buscando(delta: float) -> void:
	energy = max(energy - energy_drain * 0.5 * delta, 0.0)
	if energy <= 0.0:
		transition_state(AgentState.SIN_ENERGIA)
		return
	wander_timer -= delta
	if wander_timer <= 0.0:
		wander_timer = randf_range(1.0, 3.0)
		wander_dir = Vector2.from_angle(randf() * TAU)
	global_position += wander_dir * speed * 0.4 * delta
	scan_angle = fmod(scan_angle + scan_speed * delta, TAU)
	# El personaje vuela derecho; lo que gira es el sensor (y su haz visible)
	raycast.rotation = scan_angle
	beam.rotation = scan_angle
	var collider = raycast.get_collider()
	var hit_distance: float = global_position.distance_to(raycast.get_collision_point()) if collider else ray_length
	beam.set_point_position(1, Vector2(minf(hit_distance, beam_max_length), 0.0))
	if collider is Node2D and is_valid_target(collider) and energy >= energy_cost:
		target = collider
		transition_state(AgentState.MOVIENDOSE)


func process_moviendo(delta: float) -> void:
	energy = max(energy - energy_drain * delta, 0.0)
	if energy <= 0.0:
		transition_state(AgentState.SIN_ENERGIA)
		return
	if not is_valid_target(target):
		target = null
		transition_state(AgentState.BUSCANDO)
		return
	var dir: Vector2 = target.global_position - global_position
	if absf(dir.x) > 4.0:
		sprite.flip_h = dir.x < 0.0
	if dir.length() <= interact_distance:
		transition_state(AgentState.INTERACTUANDO)
		return
	global_position += dir.normalized() * speed * delta


# --- Acción: la misma interacción que usa el jugador --------------------------------------

func process_interactuando() -> void:
	if not is_valid_target(target):
		target = null
		transition_state(AgentState.BUSCANDO)
		return
	if cooldown <= 0.0:
		var interacted: bool = target.interact_agent()
		if interacted:
			sprite.frame = 1 - sprite.frame
			energy = max(energy - energy_cost, 0.0)
			cooldown = interact_cooldown
			var complete: bool = not target.needs_hint()
			if complete:
				hints_given += 1
				_pop_text("¡Pista!")
			hint_given.emit(target, complete)
		if energy <= 0.0:
			transition_state(AgentState.SIN_ENERGIA)


# --- Energía ------------------------------------------------------------------------------

func process_sin_energia(delta: float) -> void:
	energy = min(energy + energy_regen * 0.5 * delta, energy_max)
	if energy >= energy_max:
		target = null
		transition_state(AgentState.BUSCANDO)


func update_energy_bar() -> void:
	energy_bar.max_value = energy_max
	energy_bar.value = clamp(energy, 0.0, energy_max)
	var ratio: float = energy_bar.value / energy_max
	energy_fill.bg_color = Color(0.2, 0.9, 0.3).lerp(Color(0.9, 0.2, 0.1), 1.0 - ratio)


# El controlador de la partida lo detiene al terminar o si el niño apagó las pistas
func stop() -> void:
	set_physics_process(false)
	target = null
	beam.hide()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(hide)


# --- Presentación (no afecta las decisiones) ----------------------------------------------

func _keep_inside_table() -> void:
	var clamped := global_position.clamp(play_area.position, play_area.end)
	if clamped != global_position:
		global_position = clamped
		wander_dir = (play_area.get_center() - global_position).normalized()


func _animate_flight(delta: float) -> void:
	life_time += delta
	sprite.position.y = sin(life_time * 5.0) * 4.0
	if current_state == AgentState.BUSCANDO and absf(wander_dir.x) > 0.1:
		sprite.flip_h = wander_dir.x < 0.0
	# Aleteo suave al volar; quieto cuando no tiene energía
	if current_state != AgentState.SIN_ENERGIA and current_state != AgentState.INTERACTUANDO:
		sprite.frame = int(life_time * 6.0) % 2


func _pop_text(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.45))
	label.add_theme_color_override("font_outline_color", Color(0.08, 0.15, 0.12))
	label.add_theme_constant_override("outline_size", 6)
	label.position = Vector2(-34, -90)
	add_child(label)
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", -120.0, 0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tween.chain().tween_callback(label.queue_free)
