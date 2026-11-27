# res://src/scenes/plate_process/lunchbox_levels.gd
# Lab 10: la misión de Lonchera Express. Le da al juego un OBJETIVO claro y un FINAL:
# 3 días (LevelData) con una meta de estrellas cada uno; superar un día abre el siguiente y
# superar el último da el Diploma de Chef de Loncheras Saludables con el nombre del jugador.
# Las tarjetas de los días se generan desde GlobalManager.level_database (como en la Guía 9).
extends Control

const GAME_SCENE := "res://src/scenes/plate_process/lunchbox_interactive.tscn"
const STAR_FULL := preload("res://src/assets/ui/star_full.png")
const STAR_EMPTY := preload("res://src/assets/ui/star_empty.png")
const LOCK := preload("res://src/scenes/plate_process/assets/mission/lock.png")
const MEDAL := preload("res://src/scenes/plate_process/assets/mission/medal.png")
const PLAY_ICON := preload("res://src/assets/ui/icons/play.png")
const RULES := ["Entrégala completa", "Cumple el pedido", "Sin ultraprocesados"]

@onready var lbl_mission: Label = $VBox/Header/HBox/Texts/LblMission
@onready var level_cards: HBoxContainer = $VBox/LevelCards
@onready var rules_row: HBoxContainer = $VBox/Rules/RulesRow
@onready var btn_diploma: Button = $VBox/HBoxButtons/BtnDiploma


func _ready() -> void:
	var player := GlobalManager.display_name()
	if GlobalManager.has_diploma():
		lbl_mission.text = "¡Lo lograste, %s! Ya eres Chef de Loncheras Saludables. Puedes repetir los días para mejorar tus estrellas." % player
	else:
		lbl_mission.text = ("%s, la cafetería del colegio necesita tu ayuda. Cada día llegan niños con su pedido: " +
			"arma loncheras saludables y consigue las estrellas de la meta para superar el día. " +
			"¡Supera los 3 días y gana el Diploma de Chef de Loncheras Saludables!") % player
	btn_diploma.visible = GlobalManager.has_diploma()
	_build_rules()
	# Reto 4 (Lab 9): si el jugador salió en medio de un día, puede continuarlo donde lo dejó
	var active := GlobalManager.current_level()
	if GlobalManager.is_lunch_round_active() and active != null:
		var resume := Button.new()
		resume.name = "BtnResume"
		resume.custom_minimum_size = Vector2(0, 54)
		resume.icon = PLAY_ICON
		resume.add_theme_font_size_override("font_size", 21)
		resume.text = "Continuar el día %d: pedido %d de %d" % [active.number,
			GlobalManager.lunch_round["index"] + 1, GlobalManager.lunch_round["orders"].size()]
		resume.pressed.connect(func() -> void:
			EventBus.sound_requested.emit("click")
			EventBus.navigation_requested.emit(GAME_SCENE, false)
		)
		$VBox.add_child(resume)
		$VBox.move_child(resume, 1)
	for level in GlobalManager.level_database.levels:
		level_cards.add_child(_create_level_card(level))


func _build_rules() -> void:
	var title := Label.new()
	title.text = "Cada lonchera gana hasta 3 estrellas:"
	title.add_theme_font_size_override("font_size", 18)
	rules_row.add_child(title)
	for rule in RULES:
		rules_row.add_child(_icon(STAR_FULL, 26))
		var label := Label.new()
		label.text = rule
		label.add_theme_font_size_override("font_size", 18)
		label.add_theme_color_override("font_color", Color(0.95, 0.76, 0.31))
		rules_row.add_child(label)


func _create_level_card(level: LevelData) -> PanelContainer:
	var unlocked := GlobalManager.is_level_unlocked(level.number)
	var passed := GlobalManager.is_level_passed(level.number)
	var best := GlobalManager.level_best_stars(level.number)
	var card := PanelContainer.new()
	card.name = "Level%d" % level.number
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.modulate = Color.WHITE if unlocked else Color(0.75, 0.75, 0.75)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)

	var top := HBoxContainer.new()
	top.add_child(_icon(level.icon if unlocked else LOCK, 64))
	var name_box := VBoxContainer.new()
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var day := Label.new()
	day.text = "Día %d" % level.number
	day.add_theme_color_override("font_color", Color(0.95, 0.76, 0.31))
	day.add_theme_font_size_override("font_size", 18)
	name_box.add_child(day)
	var title := Label.new()
	title.text = level.title.split("·")[-1].strip_edges() if "·" in level.title else level.title
	title.add_theme_font_size_override("font_size", 26)
	name_box.add_child(title)
	top.add_child(name_box)
	if passed:
		top.add_child(_icon(MEDAL, 56))
	box.add_child(top)

	var desc := Label.new()
	desc.text = level.description if unlocked else "Supera el día %d para abrir este día." % (level.number - 1)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(0, 70)
	desc.add_theme_font_size_override("font_size", 17)
	box.add_child(desc)

	var facts := Label.new()
	facts.name = "LblFacts"
	facts.text = "%d niños  ·  %d s por lonchera\nMeta: %d de %d estrellas" % [level.orders_count, level.time_limit, level.stars_goal, level.max_stars()]
	facts.add_theme_font_size_override("font_size", 17)
	facts.add_theme_color_override("font_color", Color(0.82, 0.92, 0.86))
	box.add_child(facts)

	# Mejor resultado: barra de estrellas respecto a la meta
	var best_row := HBoxContainer.new()
	best_row.add_theme_constant_override("separation", 6)
	best_row.add_child(_icon(STAR_FULL if best > 0 else STAR_EMPTY, 28))
	var best_label := Label.new()
	best_label.name = "LblBest"
	best_label.text = ("Tu mejor: %d / %d" % [best, level.stars_goal]) + ("  ¡Superado!" if passed else "")
	best_label.add_theme_font_size_override("font_size", 18)
	best_row.add_child(best_label)
	box.add_child(best_row)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)

	var play := Button.new()
	play.name = "BtnPlay"
	play.custom_minimum_size = Vector2(0, 56)
	play.icon = PLAY_ICON if unlocked else LOCK
	play.add_theme_constant_override("icon_max_width", 28)
	play.add_theme_font_size_override("font_size", 22)
	play.text = ("Jugar otra vez" if passed else "Jugar") if unlocked else "Bloqueado"
	play.disabled = not unlocked
	play.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	play.pressed.connect(_on_play.bind(level))
	box.add_child(play)
	return card


func _on_play(level: LevelData) -> void:
	EventBus.sound_requested.emit("click")
	GlobalManager.start_lunch_round(level)
	EventBus.navigation_requested.emit(GAME_SCENE, false)


func _icon(texture: Texture2D, size: int) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.custom_minimum_size = Vector2(size, size)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect
