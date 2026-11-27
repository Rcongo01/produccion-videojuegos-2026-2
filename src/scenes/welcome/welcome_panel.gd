# res://src/scenes/welcome/welcome_panel.gd
# Lab 10: bienvenida personalizada. Se muestra la primera vez (o al cambiar de jugador) y pide el
# nombre y un compañero (avatar). Los botones de avatar se generan desde GlobalManager.AVATARS,
# igual que la lista de alimentos de la Guía 9. La validación del nombre es una función pura del
# GlobalManager (sanitize_player_name / is_valid_player_name), probada con GdUnit4.
extends Control

const MENU_SCENE := "res://src/scenes/main/menu_panel.tscn"
# Las funciones de validación son estáticas: se llaman desde el script, no desde el Autoload
const GM := preload("res://src/core/global_manager.gd")
const AVATAR_SIZE := 72

@export var avatar_style: StyleBox
@export var avatar_selected_style: StyleBox

@onready var name_edit: LineEdit = $Card/VBox/NameEdit
@onready var lbl_hint: Label = $Card/VBox/LblHint
@onready var lbl_bubble: Label = $MascotColumn/Bubble/LblBubble
@onready var mascot: TextureRect = $MascotColumn/Mascot
@onready var avatar_grid: GridContainer = $Card/VBox/AvatarGrid
@onready var btn_start: Button = $Card/VBox/HBoxButtons/BtnStart
@onready var btn_back: Button = $Card/VBox/HBoxButtons/BtnBack

var selected_avatar: String = ""
var avatar_buttons: Dictionary = {}


func _ready() -> void:
	selected_avatar = GlobalManager.player_avatar
	for avatar in GlobalManager.AVATARS:
		avatar_grid.add_child(_create_avatar_button(avatar))
	if GlobalManager.has_player():
		# Cambio de jugador: se puede volver sin cambiar nada
		name_edit.text = GlobalManager.player_name
		btn_back.show()
		btn_back.pressed.connect(_go_to_menu)
	name_edit.text_changed.connect(_on_name_changed)
	name_edit.text_submitted.connect(func(_text: String) -> void: _on_start())
	btn_start.pressed.connect(_on_start)
	_select_avatar(selected_avatar, false)
	_on_name_changed(name_edit.text)
	name_edit.grab_focus.call_deferred()
	_animate_mascot()


func _create_avatar_button(avatar: String) -> Button:
	var button := Button.new()
	button.name = "Avatar_" + avatar
	button.icon = GlobalManager.avatar_texture(avatar)
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", AVATAR_SIZE - 12)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.custom_minimum_size = Vector2(AVATAR_SIZE, AVATAR_SIZE)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = avatar.capitalize()
	for state in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color", "icon_focus_color"]:
		button.add_theme_color_override(state, Color.WHITE)
	button.pressed.connect(_select_avatar.bind(avatar, true))
	avatar_buttons[avatar] = button
	return button


func _select_avatar(avatar: String, with_feedback: bool) -> void:
	selected_avatar = avatar
	for id in avatar_buttons:
		var style: StyleBox = avatar_selected_style if id == avatar else avatar_style
		for state in ["normal", "hover", "pressed", "hover_pressed"]:
			avatar_buttons[id].add_theme_stylebox_override(state, style)
	if with_feedback:
		EventBus.sound_requested.emit("pick")
		var button: Button = avatar_buttons[avatar]
		button.pivot_offset = button.size / 2.0
		button.scale = Vector2(1.25, 1.25)
		create_tween().tween_property(button, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Retroalimentación mientras escribe (Lab 8): Nutri saluda y el botón se habilita solo con un nombre válido
func _on_name_changed(text: String) -> void:
	var clean := GM.sanitize_player_name(text)
	var valid := GM.is_valid_player_name(text)
	btn_start.disabled = not valid
	if text.strip_edges().is_empty():
		lbl_hint.text = "Solo letras, de 2 a 14."
		lbl_bubble.text = "¡Hola! Soy Nutri. Antes de empezar, ¿cómo te llamas?"
	elif not valid:
		lbl_hint.text = "Escribe al menos 2 letras."
	else:
		lbl_hint.text = "Así te voy a llamar: %s" % clean
		lbl_bubble.text = "¡Mucho gusto, %s! Elige tu compañero y vamos a comer saludable." % clean


func _on_start() -> void:
	if not GlobalManager.set_player(name_edit.text, selected_avatar):
		lbl_hint.text = "Escribe tu nombre para continuar."
		EventBus.sound_requested.emit("wrong")
		return
	EventBus.sound_requested.emit("win")
	_go_to_menu()


func _go_to_menu() -> void:
	EventBus.navigation_requested.emit(MENU_SCENE, true)


func _animate_mascot() -> void:
	await get_tree().process_frame
	mascot.pivot_offset = Vector2(mascot.size.x / 2.0, mascot.size.y)
	var tween := create_tween().set_loops()
	tween.tween_property(mascot, "scale", Vector2(1.03, 0.97), 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_property(mascot, "scale", Vector2(0.98, 1.02), 0.9).set_trans(Tween.TRANS_SINE)
