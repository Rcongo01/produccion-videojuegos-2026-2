# res://src/scenes/main/menu_panel.gd
# Lab 4: la navegación la hacen las instancias de ButtonNav (configuradas en el Inspector).
# Lab 7: muestra el progreso persistente y oculta "Salir" en la versión Web.
# Lab 8: menú decorado (fondo ilustrado + mascota Nutri). La mascota "respira" con un Tween
#        y su globo rota consejos de las Guías Alimentarias para dar vida a la pantalla.
# Lab 9: botón "Lonchera Express" (ButtonNav configurado en el Inspector, sin código nuevo).
# Lab 10: saludo con el nombre y el avatar del jugador; tocarlo permite cambiar de jugador.
extends Control

const TIP_INTERVAL := 7.0

@onready var btn_exit: Button = $HBox/VBoxMenu/HBoxSmall/BtnExit
@onready var lbl_stats: Label = $HBox/VBoxMenu/LblStats
@onready var mascot: TextureRect = $HBox/MascotColumn/Mascot
@onready var bubble: PanelContainer = $HBox/MascotColumn/Bubble
@onready var lbl_tip: Label = $HBox/MascotColumn/Bubble/LblTip
@onready var player_chip: Button = $PlayerChip

var tips: Array[String] = []
var tip_index: int = 0


func _ready() -> void:
	btn_exit.pressed.connect(func() -> void:
		get_tree().quit()
	)
	if OS.has_feature("web"):
		btn_exit.hide()
	var passed := 0
	for level in GlobalManager.level_database.levels:
		if GlobalManager.is_level_passed(level.number):
			passed += 1
	lbl_stats.text = "Récord: %d · Misión: %d / %d días · Estrellas: %d · Grupos: %d / %d" % [
		GlobalManager.best_score, passed, GlobalManager.level_database.levels.size(),
		GlobalManager.bonuses.size(), GlobalManager.groups_learned.size(), GlobalManager.groups.size()]

	var player := GlobalManager.display_name()
	player_chip.text = "¡Hola, %s!" % player
	player_chip.icon = GlobalManager.avatar_texture()
	player_chip.add_theme_color_override("icon_normal_color", Color.WHITE)
	player_chip.add_theme_color_override("icon_hover_color", Color.WHITE)
	player_chip.add_theme_color_override("icon_pressed_color", Color.WHITE)

	tips.append("¡Hola, %s! Soy Nutri. Te ayudo a comer saludable." % player)
	if GlobalManager.has_diploma():
		tips.append("¡%s, ya eres Chef de Loncheras Saludables! ¿Puedes mejorar tus estrellas?" % player)
	else:
		tips.append("%s, tu misión: supera los 3 días de Lonchera Express y gana tu diploma." % player)
	if GlobalManager.groups_learned.size() < GlobalManager.groups.size():
		tips.append("Ya descubriste %d de 6 grupos. ¡Arma un plato para encontrar los demás!" % GlobalManager.groups_learned.size())
	for message in GlobalManager.GABA_MESSAGES:
		tips.append(message)

	lbl_tip.text = tips[0]
	_animate_mascot()
	var timer := Timer.new()
	timer.wait_time = TIP_INTERVAL
	timer.autostart = true
	timer.timeout.connect(_next_tip)
	add_child(timer)


func _animate_mascot() -> void:
	await get_tree().process_frame
	mascot.pivot_offset = Vector2(mascot.size.x / 2.0, mascot.size.y)
	var tween := create_tween().set_loops()
	tween.tween_property(mascot, "scale", Vector2(1.03, 0.97), 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_property(mascot, "scale", Vector2(0.98, 1.02), 0.9).set_trans(Tween.TRANS_SINE)


func _next_tip() -> void:
	tip_index = (tip_index + 1) % tips.size()
	var tween := create_tween()
	tween.tween_property(bubble, "modulate:a", 0.0, 0.25)
	tween.tween_callback(func() -> void: lbl_tip.text = tips[tip_index])
	tween.tween_property(bubble, "modulate:a", 1.0, 0.25)
