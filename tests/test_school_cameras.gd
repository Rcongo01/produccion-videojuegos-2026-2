# res://tests/test_school_cameras.gd
# Lab 13 · Cámaras del colegio: una cámara por habitación, Tweens en bucle y cambio con CAM 01/02/03.
extends GdUnitTestSuite

const SCENE := "res://src/scenes/school_cameras/school_cameras.tscn"


func _items(game) -> Array:
	var out: Array = []
	for room in game.rooms:
		for child in room.get_children():
			if child is Area2D:
				out.append(child)
	return out


func test_starts_on_cam_01_with_one_camera_enabled() -> void:
	var runner := scene_runner(SCENE)
	await runner.simulate_frames(3)
	var game = runner.scene()
	assert_bool(game.camera_a.enabled).is_true()
	assert_bool(game.camera_b.enabled).is_false()
	assert_bool(game.camera_c.enabled).is_false()
	assert_str(game.lbl_cam.text).is_equal("CAM 01 · Cocina del colegio")


func test_buttons_switch_the_active_camera() -> void:
	var runner := scene_runner(SCENE)
	await runner.simulate_frames(3)
	var game = runner.scene()
	game.btn_camera_b.pressed.emit()
	assert_array([game.camera_a.enabled, game.camera_b.enabled, game.camera_c.enabled]).is_equal([false, true, false])
	assert_bool(game.btn_camera_b.button_pressed).is_true()
	game.btn_camera_c.pressed.emit()
	assert_array([game.camera_a.enabled, game.camera_b.enabled, game.camera_c.enabled]).is_equal([false, false, true])
	assert_str(game.lbl_cam.text).contains("Huerta")


# Las animaciones no se reinician al cambiar: cada cámara sigue su recorrido aunque no se vea
func test_cameras_keep_moving_while_hidden() -> void:
	var runner := scene_runner(SCENE)
	await runner.simulate_frames(3)
	var game = runner.scene()
	var b_before: Vector2 = game.camera_b.position
	await runner.simulate_frames(30, 33)
	assert_bool(game.camera_b.position.is_equal_approx(b_before)).is_false()
	game.btn_camera_b.pressed.emit()
	var a_when_hidden: Vector2 = game.camera_a.position
	await runner.simulate_frames(15, 33)
	game.btn_camera_a.pressed.emit()
	assert_bool(game.camera_a.position.is_equal_approx(a_when_hidden)).is_false()
	assert_bool(game.camera_a.position.is_equal_approx(Vector2.ZERO)).is_false()


# Reto 1: CAM 02 y CAM 03 también se mueven en vertical
func test_cameras_b_and_c_move_vertically() -> void:
	var runner := scene_runner(SCENE)
	await runner.simulate_frames(40, 33)
	var game = runner.scene()
	assert_float(game.camera_a.position.y).is_equal(0.0)
	assert_float(absf(game.camera_b.position.y)).is_greater(1.0)
	assert_float(absf(game.camera_c.position.y)).is_greater(1.0)


func test_camera_limits_match_each_room_image() -> void:
	var runner := scene_runner(SCENE)
	await runner.simulate_frames(2)
	var game = runner.scene()
	for i in 3:
		var room: Sprite2D = game.rooms[i]
		var cam: Camera2D = game.cameras[i]
		assert_int(cam.limit_left).is_equal(int(room.global_position.x - 960))
		assert_int(cam.limit_right).is_equal(int(room.global_position.x + 960))
		assert_int(cam.limit_bottom - cam.limit_top).is_equal(960)
	# Las habitaciones no se tocan entre sí: ninguna cámara ve otra habitación
	assert_float(game.rooms[1].global_position.x - game.rooms[0].global_position.x).is_greater(1920.0)


func test_each_room_hides_healthy_and_junk_foods_inside_the_image() -> void:
	var runner := scene_runner(SCENE)
	await runner.simulate_frames(2)
	var game = runner.scene()
	var items := _items(game)
	assert_int(items.size()).is_equal(15)
	assert_int(items.filter(func(i) -> bool: return i.healthy).size()).is_equal(game.total_healthy())
	for item in items:
		assert_bool(Rect2(-960, -480, 1920, 960).has_point(item.position)).is_true()


func test_finding_all_healthy_foods_finishes_with_stars() -> void:
	var runner := scene_runner(SCENE)
	await runner.simulate_frames(2)
	var game = runner.scene()
	var items := _items(game)
	game._on_item_picked(items.filter(func(i) -> bool: return not i.healthy)[0])
	assert_int(game.wrong_taps).is_equal(1)
	for item in items.filter(func(i) -> bool: return i.healthy):
		game._on_item_picked(item)
	assert_int(game.total_found()).is_equal(9)
	assert_bool(game.finished).is_true()
	assert_bool(game.result_popup.visible).is_true()
	assert_int(game.stars()).is_equal(2)
	assert_int(game.result_stars.get_child_count()).is_equal(3)
