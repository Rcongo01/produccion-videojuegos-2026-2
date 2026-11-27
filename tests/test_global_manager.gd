# res://tests/test_global_manager.gd
# Lab 10 · Pruebas UNITARIAS (UNI) con GdUnit4 sobre las reglas de negocio del GlobalManager.
# Cada prueba crea su propio GlobalManager con .new(): no se agrega al árbol (no corre _ready),
# así no depende del EventBus ni del progreso guardado del jugador.
# Equivalencias con la guía: cupones -> estrellas de bonificación, get_best_coupon -> get_best_bonus,
# minimum_purchase -> minimum_score.
class_name TestGlobalManager
extends GdUnitTestSuite

const GlobalManagerScript = preload("res://src/core/global_manager.gd")
const TEST_SAVE := "user://gdunit_test_save.json"

var manager


func before_test() -> void:
	manager = GlobalManagerScript.new()
	# Nunca se toca user://save_data.json (el progreso real del niño)
	manager.save_path = TEST_SAVE


func after_test() -> void:
	manager.free()
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(TEST_SAVE)


# --- UNI-01: selección de la mejor estrella (equivalente a get_best_coupon) ---------------

func test_returns_bonus_when_subtotal_is_sufficient() -> void:
	manager.bonuses.assign([{"value": 30, "minimum_score": 60}])
	var result: Dictionary = manager.get_best_bonus(80)
	assert_dict(result).is_equal({"value": 30, "minimum_score": 60})


func test_returns_empty_when_no_bonus_valid() -> void:
	manager.bonuses.assign([{"value": 30, "minimum_score": 60}])
	var result: Dictionary = manager.get_best_bonus(59)
	assert_bool(result.is_empty()).is_true()


func test_selects_highest_value_bonus() -> void:
	manager.bonuses.assign([
		{"value": 30, "minimum_score": 60},
		{"value": 40, "minimum_score": 60},
		{"value": 50, "minimum_score": 200},
	])
	var result: Dictionary = manager.get_best_bonus(120)
	# La de 50 vale más pero exige 200 puntos: la mejor VÁLIDA es la de 40
	assert_int(result["value"]).is_equal(40)


# Caso límite: el subtotal es exactamente el mínimo
func test_bonus_applies_when_subtotal_equals_minimum() -> void:
	manager.bonuses.assign([{"value": 30, "minimum_score": 60}])
	assert_bool(manager.get_best_bonus(60).is_empty()).is_false()


func test_remove_bonus_only_removes_one_copy() -> void:
	manager.bonuses.assign([{"value": 30, "minimum_score": 60}, {"value": 30, "minimum_score": 60}])
	manager.remove_bonus({"value": 30, "minimum_score": 60})
	assert_int(manager.bonuses.size()).is_equal(1)


# --- Reglas del plato (Labs 4 a 6) --------------------------------------------------------

func test_is_correct_accepts_only_the_right_group() -> void:
	assert_bool(manager.is_correct("manzana", "frutas_verduras")).is_true()
	assert_bool(manager.is_correct("manzana", "lacteos")).is_false()
	assert_bool(manager.is_correct("alimento_que_no_existe", "lacteos")).is_false()


func test_round_has_12_foods_in_plate_proportion() -> void:
	assert_int(manager.round_size()).is_equal(12)
	var deck: Array[String] = manager._build_deck()
	assert_int(deck.size()).is_equal(12)


# --- Persistencia (Lab 7) -----------------------------------------------------------------

func test_save_and_load_round_trip() -> void:
	manager.bonuses.assign([{"value": 30, "minimum_score": 60}])
	manager.best_score = 110
	manager.player_name = "Valentina"
	manager.levels_best = {"1": 7}
	manager.save_progress()
	var other = auto_free(GlobalManagerScript.new())
	other.save_path = TEST_SAVE
	other.load_progress()
	assert_int(other.bonuses.size()).is_equal(1)
	# JSON devuelve float: la carga debe normalizar a int
	assert_int(typeof(other.bonuses[0]["value"])).is_equal(TYPE_INT)
	assert_int(other.best_score).is_equal(110)
	assert_str(other.player_name).is_equal("Valentina")
	assert_int(other.level_best_stars(1)).is_equal(7)


# Issue #1: un archivo con "bonuses": null interrumpía la carga y se perdía el récord
func test_load_progress_survives_null_bonuses() -> void:
	_write_save('{"bonuses": null, "best_score": 90}')
	manager.load_progress()
	assert_int(manager.bonuses.size()).is_equal(0)
	assert_int(manager.best_score).is_equal(90)


# Issue #2: "groups_learned" con un texto en vez de una lista interrumpía la carga
func test_load_progress_survives_wrong_types() -> void:
	_write_save('{"groups_learned": "cereales", "settings": {"show_hints": false}}')
	manager.load_progress()
	assert_int(manager.groups_learned.size()).is_equal(0)
	assert_bool(manager.settings["show_hints"]).is_false()


func test_load_progress_ignores_invalid_json() -> void:
	_write_save("esto no es JSON")
	manager.load_progress()
	assert_int(manager.best_score).is_equal(0)


func _write_save(text: String) -> void:
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(text)
	file.close()
