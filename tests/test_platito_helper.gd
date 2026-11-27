# res://tests/test_platito_helper.gd
# Lab 11 · Pruebas del agente autónomo Platito y de la interacción compartida handle_click().
extends GdUnitTestSuite

const HELPER_SCENE := preload("res://src/scenes/plate_process/plate_game/platito_helper.tscn")
const FOOD_SCENE := preload("res://src/scenes/plate_process/plate_game/food_item.tscn")
const S = preload("res://src/scenes/plate_process/plate_game/food_item.gd").FoodState
const A = preload("res://src/scenes/plate_process/plate_game/platito_helper.gd").AgentState


func _helper(pos := Vector2(150, 200)):
	var helper = auto_free(HELPER_SCENE.instantiate())
	add_child(helper)
	helper.global_position = pos
	return helper


func _food(id := "leche", pos := Vector2(400, 200)):
	var food = auto_free(FOOD_SCENE.instantiate())
	food.food_id = id
	add_child(food)
	food.global_position = pos
	food.change_state(S.DISPONIBLE)
	return food


# --- Interacción compartida (jugador y agente) ---------------------------------------------

func test_handle_click_reveals_hint_in_three_steps() -> void:
	var food = _food("leche")
	for i in 3:
		assert_bool(food.handle_click()).is_true()
	assert_int(food.hint_level).is_equal(3)
	assert_bool(food.needs_hint()).is_false()
	assert_str(food.lbl_group.text).is_equal("Lácteos")
	# Pista completa: no se cobra otra interacción
	assert_bool(food.handle_click()).is_false()


func test_handle_click_only_when_food_is_on_the_table() -> void:
	var food = auto_free(FOOD_SCENE.instantiate())
	food.food_id = "manzana"
	add_child(food)
	assert_bool(food.handle_click()).is_false()  # APARECIENDO
	food.change_state(S.DISPONIBLE)
	food.change_state(S.ARRASTRANDO)
	assert_bool(food.interact_agent()).is_false()  # ARRASTRANDO
	assert_int(food.hint_level).is_equal(0)


func test_interact_agent_uses_the_same_logic_as_the_player() -> void:
	var by_player = _food("pan")
	var by_agent = _food("pan", Vector2(500, 300))
	by_player.handle_click()
	by_agent.interact_agent()
	assert_int(by_agent.hint_level).is_equal(by_player.hint_level)
	assert_float(by_agent.hint_ring.color.r).is_equal(by_player.hint_ring.color.r)


# --- Percepción: is_valid_target ------------------------------------------------------------

func test_valid_target_rules() -> void:
	var helper = _helper()
	var food = _food()
	assert_bool(helper.is_valid_target(food)).is_true()
	assert_bool(helper.is_valid_target(null)).is_false()
	# Un nodo sin interact_agent() no es interactuable
	assert_bool(helper.is_valid_target(auto_free(Node2D.new()))).is_false()


func test_food_with_full_hint_is_not_a_target() -> void:
	var helper = _helper()
	var food = _food()
	for i in 3:
		food.interact_agent()
	assert_bool(helper.is_valid_target(food)).is_false()


func test_dragged_food_is_not_a_target() -> void:
	var helper = _helper()
	var food = _food()
	food.change_state(S.ARRASTRANDO)
	assert_bool(helper.is_valid_target(food)).is_false()


# Caso del DEVLOG: un alimento fuera de la zona de vuelo no se puede alcanzar
func test_food_out_of_reach_is_not_a_target() -> void:
	var helper = _helper()
	var food = _food("leche", Vector2(1150, 400))  # bajo el panel de información
	assert_bool(helper.is_valid_target(food)).is_false()


# --- Energía y transiciones -----------------------------------------------------------------

func test_starts_searching_with_full_energy() -> void:
	var helper = _helper()
	assert_int(helper.current_state).is_equal(A.BUSCANDO)
	assert_float(helper.energy).is_equal(helper.energy_max)
	assert_float(helper.energy_bar.value).is_equal(helper.energy_max)


func test_searching_drains_energy_until_it_rests() -> void:
	var helper = _helper()
	helper.set_physics_process(false)
	helper.process_buscando(1.0)
	assert_float(helper.energy).is_equal_approx(helper.energy_max - helper.energy_drain * 0.5, 0.01)
	helper.energy = 0.0
	helper.process_buscando(0.1)
	assert_int(helper.current_state).is_equal(A.SIN_ENERGIA)


func test_rest_recovers_energy_and_searches_again() -> void:
	var helper = _helper()
	helper.set_physics_process(false)
	helper.energy = 0.0
	helper.transition_state(A.SIN_ENERGIA)
	helper.process_sin_energia(1.0)
	assert_int(helper.current_state).is_equal(A.SIN_ENERGIA)
	helper.process_sin_energia(100.0)
	assert_float(helper.energy).is_equal(helper.energy_max)
	assert_int(helper.current_state).is_equal(A.BUSCANDO)


func test_each_interaction_costs_energy_and_respects_cooldown() -> void:
	var helper = _helper()
	helper.set_physics_process(false)
	var food = _food()
	helper.target = food
	helper.transition_state(A.INTERACTUANDO)
	helper.process_interactuando()
	assert_int(food.hint_level).is_equal(1)
	assert_float(helper.energy).is_equal(helper.energy_max - helper.energy_cost)
	# Durante el cooldown no vuelve a interactuar
	helper.process_interactuando()
	assert_int(food.hint_level).is_equal(1)


func test_state_colors_follow_the_guide() -> void:
	var helper = _helper()
	helper.transition_state(A.MOVIENDOSE)
	assert_object(helper.sprite.modulate).is_equal(Color(0.2, 0.8, 1.0, 1.0))
	helper.transition_state(A.SIN_ENERGIA)
	assert_object(helper.sprite.modulate).is_equal(Color(0.25, 0.25, 0.25, 1.0))


# --- Integración: el agente, solo, completa la pista de un alimento real ---------------------

func test_agent_finds_approaches_and_completes_a_hint() -> void:
	var helper = _helper(Vector2(200, 300))
	var food = _food("huevo", Vector2(420, 300))
	var states: Array = []
	helper.agent_state_changed.connect(func(s: int) -> void: states.append(s))
	for i in 360:  # hasta 6 s de física
		await get_tree().physics_frame
		if not food.needs_hint():
			break
	assert_bool(food.needs_hint()).is_false()
	assert_array(states).contains([A.MOVIENDOSE, A.INTERACTUANDO])
	assert_int(helper.hints_given).is_equal(1)
	assert_float(helper.energy).is_less(helper.energy_max - 2 * helper.energy_cost)
