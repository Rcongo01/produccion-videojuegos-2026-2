# res://tests/test_player_name.gd
# Lab 10 · Reto autónomo: validación del nombre que escribe el niño en la bienvenida.
# sanitize_player_name es una función pura (static): se prueba sin instanciar nada.
extends GdUnitTestSuite

const GM = preload("res://src/core/global_manager.gd")


func test_trims_spaces_and_capitalizes() -> void:
	assert_str(GM.sanitize_player_name("   valentina  ")).is_equal("Valentina")


func test_removes_numbers_and_symbols() -> void:
	assert_str(GM.sanitize_player_name("ana123!!")).is_equal("Ana")


func test_keeps_spanish_letters() -> void:
	assert_str(GM.sanitize_player_name("maría josé")).is_equal("María josé")
	assert_str(GM.sanitize_player_name("ñandú")).is_equal("Ñandú")


func test_collapses_double_spaces() -> void:
	assert_str(GM.sanitize_player_name("ana    maria")).is_equal("Ana maria")


# Caso límite: máximo 14 letras
func test_cuts_long_names_to_14() -> void:
	var clean: String = GM.sanitize_player_name("maximilianoalejandro")
	assert_int(clean.length()).is_equal(GM.PLAYER_NAME_MAX)
	assert_str(clean).is_equal("Maximilianoale")


# Casos negativos: vacío, solo espacios, solo números o una sola letra
func test_rejects_invalid_names() -> void:
	assert_bool(GM.is_valid_player_name("")).is_false()
	assert_bool(GM.is_valid_player_name("     ")).is_false()
	assert_bool(GM.is_valid_player_name("12345")).is_false()
	assert_bool(GM.is_valid_player_name("a")).is_false()


func test_accepts_two_letters() -> void:
	assert_bool(GM.is_valid_player_name("Lu")).is_true()


func test_set_player_rejects_invalid_and_keeps_previous() -> void:
	var manager = auto_free(GM.new())
	manager.save_path = "user://gdunit_test_player.json"
	manager.player_name = "Sofía"
	assert_bool(manager.set_player("1", "panda")).is_false()
	assert_str(manager.player_name).is_equal("Sofía")
	DirAccess.remove_absolute("user://gdunit_test_player.json")


func test_unknown_avatar_falls_back_to_default() -> void:
	var manager = auto_free(GM.new())
	manager.save_path = "user://gdunit_test_player.json"
	manager.set_player("Juan", "dinosaurio")
	assert_str(manager.player_avatar).is_equal(GM.AVATARS[0])
	DirAccess.remove_absolute("user://gdunit_test_player.json")
