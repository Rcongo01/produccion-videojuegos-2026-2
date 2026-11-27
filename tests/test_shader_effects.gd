# res://tests/test_shader_effects.gd
# Lab 12 · Los shaders se activan según el estado del alimento, sin cambiar las reglas del juego.
extends GdUnitTestSuite

const FOOD_SCENE := preload("res://src/scenes/plate_process/plate_game/food_item.tscn")
const S = preload("res://src/scenes/plate_process/plate_game/food_item.gd").FoodState


func _food(id := "leche"):
	var food = auto_free(FOOD_SCENE.instantiate())
	food.food_id = id
	add_child(food)
	food.change_state(S.DISPONIBLE)
	return food


func _outline_color(food) -> Color:
	return (food.outline_sprite.material as ShaderMaterial).get_shader_parameter("outline_color")


func test_shaders_compile_and_expose_uniforms() -> void:
	var names := func(path: String) -> Array:
		return (load(path) as Shader).get_shader_uniform_list().map(func(u: Dictionary) -> String: return u["name"])
	assert_array(names.call("res://src/shaders/food_outline.gdshader")).contains(["outline_color", "outline_size"])
	assert_array(names.call("res://src/shaders/food_wave.gdshader")).contains(["distortion_strength", "wave_frequency", "wave_speed"])
	assert_array(names.call("res://src/shaders/plate_glow.gdshader")).contains(["glow_color", "pulse_speed"])


func test_effects_start_off_and_outline_uses_the_same_texture() -> void:
	var food = _food()
	assert_bool(food.outline_sprite.visible).is_false()
	assert_object(food.sprite.material).is_null()
	assert_object(food.outline_sprite.texture).is_same(food.sprite.texture)


func test_outline_appears_on_hover_only_when_interactable() -> void:
	var food = _food()
	food._on_mouse_entered()
	assert_bool(food.outline_sprite.visible).is_true()
	assert_object(_outline_color(food)).is_equal(Color(1.0, 0.85, 0.2))
	food._on_mouse_exited()
	assert_bool(food.outline_sprite.visible).is_false()
	# Mientras se arrastra no es "interactuable": sin contorno aunque el puntero esté encima
	food._on_mouse_entered()
	food.change_state(S.ARRASTRANDO)
	assert_bool(food.outline_sprite.visible).is_false()


func test_wave_only_while_dragging() -> void:
	var food = _food()
	food.change_state(S.ARRASTRANDO)
	assert_object(food.sprite.material).is_same(food.wave_material)
	food.change_state(S.DISPONIBLE)
	assert_object(food.sprite.material).is_null()


# Reto 1: el contorno cambia de color y grosor según el estado y la pista
func test_outline_style_follows_state_and_hint() -> void:
	var food = _food("leche")
	for i in 3:
		food.interact_agent()
	food._on_mouse_entered()
	assert_object(_outline_color(food)).is_equal(GlobalManager.groups["lacteos"]["color"])
	assert_float((food.outline_sprite.material as ShaderMaterial).get_shader_parameter("outline_size")).is_equal(5.0)
	food._on_mouse_exited()
	food.change_state(S.ARRASTRANDO)
	food.change_state(S.RECHAZADO)
	assert_bool(food.outline_sprite.visible).is_true()
	assert_object(_outline_color(food)).is_equal(Color(1.0, 0.3, 0.3))


# Problema del DEVLOG: el material compartido pintaba todos los contornos igual
func test_each_food_has_its_own_outline_material() -> void:
	var a = _food("leche")
	var b = _food("pan")
	assert_object(a.outline_sprite.material).is_not_same(b.outline_sprite.material)
	a.change_state(S.ARRASTRANDO)
	a.change_state(S.RECHAZADO)
	b._on_mouse_entered()
	assert_object(_outline_color(b)).is_equal(Color(1.0, 0.85, 0.2))


# Reto 2: el plato brilla solo mientras hay un alimento en camino
func test_plate_glows_while_a_food_is_dragged() -> void:
	var runner := scene_runner("res://src/scenes/plate_process/plate_game/plate_game_main.tscn")
	await runner.simulate_frames(40)
	var game = runner.scene()
	var glow: ColorRect = game.get_node("Plate/PlateGlow")
	assert_bool(glow.visible).is_false()
	var food = game._available_foods()[0]
	food.set_physics_process(false)
	food.change_state(S.ARRASTRANDO)
	assert_bool(glow.visible).is_true()
	food.change_state(S.DISPONIBLE)
	await runner.simulate_frames(30)
	assert_bool(glow.visible).is_false()
