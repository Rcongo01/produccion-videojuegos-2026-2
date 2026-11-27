# res://tests/test_eventbus_integration.gd
# Lab 10 · Pruebas de INTEGRACIÓN (INT): varias piezas reales trabajando juntas a través del
# EventBus. Aquí sí se usan los Autoloads (EventBus y GlobalManager) del proyecto.
extends GdUnitTestSuite

const TEST_SAVE := "user://gdunit_test_integration.json"

var saved_state: Dictionary = {}


func before_test() -> void:
	# Se aísla el progreso real: otra ruta de guardado y copia del estado para restaurarlo
	saved_state = {"path": GlobalManager.save_path, "bonuses": GlobalManager.bonuses.duplicate(true)}
	GlobalManager.save_path = TEST_SAVE
	GlobalManager.bonuses.clear()
	GlobalManager.reset_lunchbox()


func after_test() -> void:
	GlobalManager.bonuses.assign(saved_state["bonuses"])
	GlobalManager.save_path = saved_state["path"]
	GlobalManager.reset_lunchbox()
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(TEST_SAVE)


# INT-01: el minijuego publica la estrella en el EventBus y el GlobalManager la registra y la guarda
func test_bonus_obtained_is_registered_and_saved() -> void:
	var bonus := {"value": 30, "minimum_score": 60}
	EventBus.bonus_obtained.emit(bonus)
	assert_int(GlobalManager.bonuses.size()).is_equal(1)
	assert_dict(GlobalManager.bonuses[0]).is_equal(bonus)
	assert_bool(FileAccess.file_exists(TEST_SAVE)).is_true()
	var data = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	assert_int(int(data["bonuses"][0]["value"])).is_equal(30)


# La lonchera comunica la elección por el EventBus y el total vuelve por otra señal
func test_ingredient_selected_updates_state_and_emits_total() -> void:
	var totals: Array = []
	var listener := func(total: int) -> void: totals.append(total)
	EventBus.lunchbox_total_changed.connect(listener)
	EventBus.ingredient_selected.emit("agua", 0)
	EventBus.ingredient_selected.emit("manzana", 1)
	EventBus.lunchbox_total_changed.disconnect(listener)
	assert_str(GlobalManager.lunchbox_selection["bebida"]).is_equal("agua")
	assert_str(GlobalManager.lunchbox_selection["fruta"]).is_equal("manzana")
	assert_array(totals).is_equal([35, 75])


# Un compartimento que no existe no cambia nada (entrada inválida)
func test_invalid_slot_is_ignored() -> void:
	EventBus.ingredient_selected.emit("agua", 9)
	assert_int(GlobalManager.lunchbox_total).is_equal(0)


# El plato: food_placed -> GlobalManager evalúa -> placement_evaluated
func test_food_placed_is_evaluated() -> void:
	var results: Array = []
	var listener := func(food_id: String, _group: String, correct: bool) -> void: results.append([food_id, correct])
	EventBus.placement_evaluated.connect(listener)
	GlobalManager.reset_round()
	EventBus.food_placed.emit("leche", "lacteos")
	EventBus.food_placed.emit("leche", "grasas")
	EventBus.placement_evaluated.disconnect(listener)
	assert_array(results).is_equal([["leche", true], ["leche", false]])
	assert_int(GlobalManager.selection["correct"]).is_equal(1)
	assert_int(GlobalManager.selection["wrong"]).is_equal(1)
	GlobalManager.reset_round()
