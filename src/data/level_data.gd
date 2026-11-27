# res://src/data/level_data.gd
# Lab 10: un "día" de la misión Lonchera Express. Igual que los alimentos y los pedidos (Lab 9),
# cada nivel es un Resource editable: cambiar la dificultad no requiere tocar código.
class_name LevelData
extends Resource

## Número del día (1, 2, 3…): define el orden y el desbloqueo
@export var number: int = 1
@export var title: String
## Texto corto que explica qué cambia en este día
@export_multiline var description: String
## Cuántos niños llegan con pedido
@export var orders_count: int = 3
## Segundos para armar cada lonchera
@export var time_limit: int = 45
## Estrellas que hay que conseguir para superar el día (máximo posible: orders_count * 3)
@export var stars_goal: int = 6
@export var icon: Texture2D


func max_stars() -> int:
	return orders_count * 3
