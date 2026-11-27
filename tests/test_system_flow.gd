# res://tests/test_system_flow.gd
# Lab 10 · Prueba de SISTEMA (SIS-01): el recorrido completo con escenas reales.
# minijuego (gana) -> EventBus -> estrella guardada en disco -> se "cierra y reabre" el juego
# (otro GlobalManager carga el archivo) -> Lonchera Express -> resumen aplica la estrella ->
# confirmar la consume y el archivo queda actualizado.
extends GdUnitTestSuite

const GlobalManagerScript = preload("res://src/core/global_manager.gd")
const TEST_SAVE := "user://gdunit_test_system.json"

var saved_path: String


func before_test() -> void:
	saved_path = GlobalManager.save_path
	GlobalManager.save_path = TEST_SAVE
	GlobalManager.bonuses.clear()


func after_test() -> void:
	GlobalManager.bonuses.clear()
	GlobalManager.save_path = saved_path
	GlobalManager.load_progress()
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(TEST_SAVE)


func test_minigame_star_is_saved_reloaded_and_consumed() -> void:
	# 1. Minijuego real: se gana la partida
	var runner := scene_runner("res://src/scenes/gamification/catch_food/bonus_game.tscn")
	await runner.simulate_frames(5)
	var game = runner.scene()
	game.win_game()
	assert_bool(game.game_finished).is_true()
	assert_int(GlobalManager.bonuses.size()).is_equal(1)
	var won: int = GlobalManager.bonuses[0]["value"]

	# 2. "Cerrar y reabrir": un GlobalManager nuevo lee el mismo archivo
	var reopened = auto_free(GlobalManagerScript.new())
	reopened.save_path = TEST_SAVE
	reopened.load_progress()
	assert_int(reopened.bonuses.size()).is_equal(1)
	assert_int(reopened.bonuses[0]["value"]).is_equal(won)

	# 3. Lonchera Express: 3 loncheras entregadas y el resumen aplica la estrella
	GlobalManager.start_lunch_round(GlobalManager.get_level(1))
	for k in 3:
		for slot in 4:
			EventBus.ingredient_selected.emit(["agua", "manzana", "arepa", "mani"][slot], slot)
		GlobalManager.deliver_lunchbox(10.0)
	var summary_runner := scene_runner("res://src/scenes/plate_process/lunchbox_summary.tscn")
	await summary_runner.simulate_frames(5)
	var summary = summary_runner.scene()
	assert_int(summary.applied_bonus.get("value", 0)).is_equal(won)
	assert_int(summary.final_total).is_equal(GlobalManager.lunch_round["total"] + won)

	# 4. Confirmar consume la estrella y el archivo lo refleja
	summary.get_node("Card/VBoxContainer/HBoxButtons/BtnConfirm").pressed.emit()
	await summary_runner.simulate_frames(3)
	assert_int(GlobalManager.bonuses.size()).is_equal(0)
	var data = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	assert_int(data["bonuses"].size()).is_equal(0)
