# res://tests/test_lunchbox_rules.gd
# Lab 10 · Reto autónomo: reglas de Lonchera Express (Guía 9) y de la misión por días (Guía 10).
# Usa los catálogos reales (ingredient_database, order_database, level_database).
extends GdUnitTestSuite

const GlobalManagerScript = preload("res://src/core/global_manager.gd")
const TEST_SAVE := "user://gdunit_test_lunch.json"

var manager


func before_test() -> void:
	manager = GlobalManagerScript.new()
	manager.save_path = TEST_SAVE


func after_test() -> void:
	manager.free()
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(TEST_SAVE)


func _fill(ids: Array) -> void:
	for slot in ids.size():
		manager.lunchbox_selection[manager.LUNCHBOX_SLOTS[slot]] = ids[slot]
	manager._update_lunchbox_total()


func _order(id: String) -> OrderData:
	for order in manager.order_database.orders:
		if order.id == id:
			return order
	return null


# --- Catálogos (Resources) ----------------------------------------------------------------

func test_catalog_returns_ingredient_resources() -> void:
	var water: IngredientData = manager.get_ingredient("agua")
	assert_object(water).is_not_null()
	assert_object(water).is_instanceof(IngredientData)
	assert_object(manager.get_ingredient("no_existe")).is_null()


func test_every_compartment_has_options() -> void:
	for kind in manager.LUNCHBOX_SLOTS:
		assert_int(manager.ingredients_of_kind(kind).size()).is_greater_equal(5)


# --- Total (equivalente a pizza_total de la guía) ------------------------------------------

func test_total_adds_prices_of_the_four_compartments() -> void:
	_fill(["agua", "manzana", "arepa", "mani"])
	assert_int(manager.lunchbox_total).is_equal(35 + 40 + 30 + 30)


func test_total_ignores_empty_compartments() -> void:
	_fill(["agua", "", "", ""])
	assert_int(manager.lunchbox_total).is_equal(35)
	assert_bool(manager.is_lunchbox_complete()).is_false()


# --- Reglas de los pedidos ------------------------------------------------------------------

func test_rule_contains_water() -> void:
	_fill(["agua", "fresa", "pan", "queso"])
	assert_bool(manager.order_fulfilled(_order("valentina"))).is_true()
	_fill(["leche", "fresa", "pan", "queso"])
	assert_bool(manager.order_fulfilled(_order("valentina"))).is_false()


func test_rule_no_seals() -> void:
	_fill(["agua", "fresa", "pan", "queso"])
	assert_bool(manager.order_fulfilled(_order("sofia"))).is_true()
	_fill(["agua", "fresa", "pan", "chocolatina"])
	assert_bool(manager.order_fulfilled(_order("sofia"))).is_false()


func test_rule_no_sugar_rejects_juice_box() -> void:
	_fill(["jugo_caja", "fresa", "pan", "queso"])
	assert_bool(manager.order_fulfilled(_order("lucia"))).is_false()


func test_rule_only_healthy_needs_complete_lunchbox() -> void:
	_fill(["agua", "fresa", "pan", ""])
	assert_bool(manager.order_fulfilled(_order("juan"))).is_false()


# --- Calificación con estrellas -----------------------------------------------------------

func test_perfect_lunchbox_gets_three_stars() -> void:
	manager.lunch_round = {"orders": [_order("valentina")], "index": 0, "time_left": 20.0, "results": [], "total": 0, "level": null}
	_fill(["agua", "fresa", "pan", "queso"])
	var result: Dictionary = manager.evaluate_lunchbox(20.0)
	assert_int(result["stars"]).is_equal(3)
	assert_bool(result["met"]).is_true()
	assert_int(result["time_bonus"]).is_equal(20)


func test_junk_lunchbox_gets_one_star_and_no_time_bonus() -> void:
	manager.lunch_round = {"orders": [_order("valentina")], "index": 0, "time_left": 20.0, "results": [], "total": 0, "level": null}
	_fill(["gaseosa", "gomitas", "pizza", "papas_fritas"])
	var result: Dictionary = manager.evaluate_lunchbox(20.0)
	assert_int(result["stars"]).is_equal(1)
	assert_int(result["time_bonus"]).is_equal(0)


# Issue #3: una lonchera VACÍA entregada por tiempo recibía 1 estrella
func test_empty_lunchbox_gets_no_stars() -> void:
	manager.lunch_round = {"orders": [_order("valentina")], "index": 0, "time_left": 0.0, "results": [], "total": 0, "level": null}
	_fill(["", "", "", ""])
	assert_int(manager.evaluate_lunchbox(0.0)["stars"]).is_equal(0)


# --- Misión por días (Guía 10) -------------------------------------------------------------

func test_level_catalog_has_three_days() -> void:
	assert_int(manager.level_database.levels.size()).is_equal(3)
	var day1: LevelData = manager.get_level(1)
	assert_object(day1).is_not_null()
	assert_int(day1.max_stars()).is_equal(day1.orders_count * 3)
	assert_bool(day1.stars_goal <= day1.max_stars()).is_true()


func test_only_first_day_is_unlocked_at_start() -> void:
	assert_bool(manager.is_level_unlocked(1)).is_true()
	assert_bool(manager.is_level_unlocked(2)).is_false()
	assert_bool(manager.has_diploma()).is_false()


func test_reaching_the_goal_unlocks_next_day() -> void:
	var day1: LevelData = manager.get_level(1)
	manager.lunch_round = {"orders": [], "index": 0, "time_left": 0.0, "level": day1, "total": 0,
		"results": [{"stars": 3}, {"stars": 2}, {"stars": 1}]}
	var outcome: Dictionary = manager.complete_lunch_level()
	assert_bool(outcome["passed"]).is_true()
	assert_int(outcome["unlocked"]).is_equal(2)
	assert_bool(manager.is_level_unlocked(2)).is_true()


# Caso límite: una estrella menos que la meta no supera el día
func test_one_star_short_does_not_pass() -> void:
	var day1: LevelData = manager.get_level(1)
	manager.lunch_round = {"orders": [], "index": 0, "time_left": 0.0, "level": day1, "total": 0,
		"results": [{"stars": 2}, {"stars": 2}, {"stars": day1.stars_goal - 4 - 1}]}
	assert_bool(manager.complete_lunch_level()["passed"]).is_false()
	assert_bool(manager.is_level_unlocked(2)).is_false()


func test_best_result_is_kept_when_playing_worse() -> void:
	manager.levels_best = {"1": 8}
	manager.lunch_round = {"orders": [], "index": 0, "time_left": 0.0, "level": manager.get_level(1), "total": 0,
		"results": [{"stars": 1}, {"stars": 1}, {"stars": 1}]}
	manager.complete_lunch_level()
	assert_int(manager.level_best_stars(1)).is_equal(8)


func test_passing_last_day_gives_diploma() -> void:
	manager.levels_best = {"1": 6, "2": 9}
	var day3: LevelData = manager.get_level(3)
	var results := []
	for i in day3.orders_count:
		results.append({"stars": 3})
	manager.lunch_round = {"orders": [], "index": 0, "time_left": 0.0, "level": day3, "total": 0, "results": results}
	var outcome: Dictionary = manager.complete_lunch_level()
	assert_bool(outcome["diploma"]).is_true()
	assert_bool(manager.has_diploma()).is_true()


func test_diploma_date_text() -> void:
	var diploma_script = load("res://src/scenes/plate_process/lunchbox_diploma.gd")
	assert_str(diploma_script.date_text({"year": 2026, "month": 10, "day": 30})).is_equal("30 de octubre de 2026")
	# Caso límite: mes fuera de rango no rompe el diploma
	assert_str(diploma_script.date_text({"year": 2026, "month": 13, "day": 1})).is_equal("1 de diciembre de 2026")
