# res://src/scenes/school_cameras/hidden_food.gd
# Lab 13: alimento escondido en una habitación de "Cámaras del colegio". Vive en el mundo 2D,
# así que se ve (y se puede tocar) solo cuando la cámara activa lo tiene en su encuadre.
# Reutiliza el shader de contorno de la Guía 12 para indicar que se puede tocar.
extends Area2D

signal picked(item: Area2D)

@export var item_scale: float = 0.58

@onready var sprite: Sprite2D = $Sprite2D
@onready var outline_sprite: Sprite2D = $Sprite2D/OutlineSprite

var food_id: String = ""
var healthy: bool = true
var room_index: int = 0
var done: bool = false


func setup(id: String, is_healthy: bool, room: int) -> void:
	food_id = id
	healthy = is_healthy
	room_index = room


func _ready() -> void:
	sprite.texture = load(GlobalManager.food_texture_path(food_id))
	outline_sprite.texture = sprite.texture
	outline_sprite.visible = false
	sprite.scale = Vector2.ONE * item_scale
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))
	input_event.connect(_on_input_event)
	# Balanceo suave y desfasado para que no se muevan todos igual
	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(sprite, "rotation", 0.08, randf_range(0.8, 1.2))
	tween.tween_property(sprite, "rotation", -0.08, randf_range(0.8, 1.2))


func _on_hover(inside: bool) -> void:
	if done:
		return
	outline_sprite.visible = inside
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if inside else Input.CURSOR_ARROW)


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if done:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		picked.emit(self)


# Saludable: salta, se encoge y desaparece
func collect() -> void:
	done = true
	input_pickable = false
	outline_sprite.visible = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE * item_scale * 1.4, 0.12)
	tween.tween_property(sprite, "scale", Vector2.ZERO, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)


# Ultraprocesado: se sacude en rojo y se queda (sigue siendo una trampa)
func reject() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color(1.0, 0.45, 0.45), 0.08)
	for i in 3:
		tween.tween_property(sprite, "position:x", 8.0, 0.05)
		tween.tween_property(sprite, "position:x", -8.0, 0.05)
	tween.tween_property(sprite, "position:x", 0.0, 0.05)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.25)
