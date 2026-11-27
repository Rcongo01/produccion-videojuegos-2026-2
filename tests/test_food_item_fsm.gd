# res://tests/test_food_item_fsm.gd
# Lab 10 · Reto autónomo: transiciones de la máquina de estados del alimento (Guía 6).
# Casos positivos (transiciones permitidas) y negativos (transiciones que deben rechazarse).
extends GdUnitTestSuite

const FOOD_SCENE := preload("res://src/scenes/plate_process/plate_game/food_item.tscn")
const S = preload("res://src/scenes/plate_process/plate_game/food_item.gd").FoodState


func _new_food():
	var food = auto_free(FOOD_SCENE.instantiate())
	food.food_id = "manzana"
	add_child(food)
	return food


func test_starts_appearing() -> void:
	var food = _new_food()
	assert_int(food.current_state).is_equal(S.APARECIENDO)


func test_full_happy_path() -> void:
	var food = _new_food()
	assert_bool(food.change_state(S.DISPONIBLE)).is_true()
	assert_bool(food.change_state(S.ARRASTRANDO)).is_true()
	assert_bool(food.change_state(S.UBICADO)).is_true()
	assert_int(food.current_state).is_equal(S.UBICADO)
	assert_int(food.previous_state).is_equal(S.ARRASTRANDO)


# Negativo: no se puede saltar de DISPONIBLE a UBICADO sin arrastrar
func test_cannot_skip_dragging() -> void:
	var food = _new_food()
	food.change_state(S.DISPONIBLE)
	assert_bool(food.change_state(S.UBICADO)).is_false()
	assert_int(food.current_state).is_equal(S.DISPONIBLE)


# Negativo: UBICADO es el final del ciclo de vida
func test_placed_is_final() -> void:
	var food = _new_food()
	food.change_state(S.DISPONIBLE)
	food.change_state(S.ARRASTRANDO)
	food.change_state(S.UBICADO)
	for next in [S.DISPONIBLE, S.ARRASTRANDO, S.RECHAZADO]:
		assert_bool(food.change_state(next)).is_false()


func test_rejected_returns_to_available() -> void:
	var food = _new_food()
	food.change_state(S.DISPONIBLE)
	food.change_state(S.ARRASTRANDO)
	assert_bool(food.change_state(S.RECHAZADO)).is_true()
	assert_bool(food.change_state(S.DISPONIBLE)).is_true()


func test_state_changed_signal_reports_transition() -> void:
	var food = _new_food()
	var seen: Array = []
	food.state_changed.connect(func(_f: Node, from_state: int, to_state: int) -> void: seen.append([from_state, to_state]))
	food.change_state(S.DISPONIBLE)
	food.change_state(S.ARRASTRANDO)
	assert_array(seen).is_equal([[S.APARECIENDO, S.DISPONIBLE], [S.DISPONIBLE, S.ARRASTRANDO]])
