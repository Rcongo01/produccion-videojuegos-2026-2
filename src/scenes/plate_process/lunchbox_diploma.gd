# res://src/scenes/plate_process/lunchbox_diploma.gd
# Lab 10: el FINAL de la misión. Diploma personalizado con el nombre y el avatar del jugador.
# Si se abre sin haber ganado la misión, explica qué falta (nunca muestra un diploma falso).
extends Control

const MONTHS := ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto",
	"septiembre", "octubre", "noviembre", "diciembre"]

@onready var paper: PanelContainer = $Paper
@onready var lbl_name: Label = $Paper/VBox/NameRow/LblName
@onready var avatar: TextureRect = $Paper/VBox/NameRow/Avatar
@onready var lbl_reason: Label = $Paper/VBox/LblReason
@onready var lbl_stars: Label = $Paper/VBox/Footer/LblStars
@onready var lbl_date: Label = $Paper/VBox/Footer/LblDate
@onready var confetti: CPUParticles2D = $Confetti


func _ready() -> void:
	lbl_name.text = GlobalManager.display_name()
	avatar.texture = GlobalManager.avatar_texture()
	var max_stars := 0
	for level in GlobalManager.level_database.levels:
		max_stars += level.max_stars()
	lbl_stars.text = "Estrellas de la misión: %d / %d" % [GlobalManager.total_mission_stars(), max_stars]
	lbl_date.text = date_text(Time.get_date_dict_from_system())
	if not GlobalManager.has_diploma():
		lbl_reason.text = "Este diploma se gana al superar los 3 días de Lonchera Express. ¡Tú puedes!"
		paper.modulate = Color(1, 1, 1, 0.55)
		return
	EventBus.sound_requested.emit("win")
	confetti.restart()
	paper.pivot_offset = paper.size / 2.0
	paper.scale = Vector2(0.8, 0.8)
	create_tween().tween_property(paper, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Función pura (probada con GdUnit4): {"year": 2026, "month": 10, "day": 30} -> "30 de octubre de 2026"
static func date_text(date: Dictionary) -> String:
	var month := clampi(int(date.get("month", 1)), 1, 12)
	return "%d de %s de %d" % [int(date.get("day", 1)), MONTHS[month - 1], int(date.get("year", 2026))]
