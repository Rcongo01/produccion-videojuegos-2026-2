# res://src/scenes/plate_process/plate_game/hint_ring.gd
# Lab 11: anillo de pista alrededor de un alimento. Se llena en 3 partes con el color del grupo
# del plato; lo llenan el jugador (clic derecho) o el ayudante autónomo.
extends Node2D

@export var radius: float = 50.0
@export var width: float = 7.0

var progress: float = 0.0
var color: Color = Color.WHITE


func show_hint(new_progress: float, group_color: Color) -> void:
	color = group_color
	var tween := create_tween()
	tween.tween_method(_set_progress, progress, clampf(new_progress, 0.0, 1.0), 0.25) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _set_progress(value: float) -> void:
	progress = value
	queue_redraw()


func _draw() -> void:
	if progress <= 0.0:
		return
	# Fondo del anillo (las 3 partes) y el tramo descubierto con el color del grupo
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.22), width, true)
	draw_arc(Vector2.ZERO, radius, -PI / 2.0, -PI / 2.0 + TAU * progress, 48, color, width, true)
	for i in 3:
		var angle := -PI / 2.0 + TAU * i / 3.0
		draw_line(Vector2.from_angle(angle) * (radius - width), Vector2.from_angle(angle) * (radius + width),
			Color(0.08, 0.15, 0.12, 0.9), 2.0, true)
