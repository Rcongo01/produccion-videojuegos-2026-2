# res://tests/test_export_presets.gd
# Lab 14 · La configuración de exportación es parte del producto: se revisa como cualquier regla.
extends GdUnitTestSuite

var presets := ConfigFile.new()


func before() -> void:
	presets.load("res://export_presets.cfg")


func _section(platform: String) -> String:
	for section in presets.get_sections():
		if not section.ends_with(".options") and presets.get_value(section, "platform", "") == platform:
			return section
	return ""


func test_windows_and_web_presets_exist() -> void:
	var win := _section("Windows Desktop")
	var web := _section("Web")
	assert_str(win).is_not_empty()
	assert_str(web).is_not_empty()
	assert_str(presets.get_value(win, "export_path")).is_equal("build/windows/MiPlatoSaludable.exe")
	assert_str(presets.get_value(web, "export_path")).is_equal("build/web/index.html")
	# Un solo archivo para entregar: el paquete del juego va dentro del .exe
	assert_bool(presets.get_value(win + ".options", "binary_format/embed_pck")).is_true()
	assert_str(presets.get_value(win + ".options", "binary_format/architecture")).is_equal("x86_64")


# Web sin hilos y sin cabeceras de aislamiento: funciona en itch.io sin configurar el servidor
func test_web_runs_without_cross_origin_isolation() -> void:
	var options := _section("Web") + ".options"
	assert_bool(presets.get_value(options, "variant/thread_support")).is_false()
	assert_bool(presets.get_value(options, "progressive_web_app/ensure_cross_origin_isolation_headers")).is_false()


# Las pruebas, GdUnit4, los reportes y la documentación no viajan en el juego exportado
func test_tests_and_docs_are_not_exported() -> void:
	for platform in ["Windows Desktop", "Web"]:
		var filter: String = presets.get_value(_section(platform), "exclude_filter")
		for pattern in ["tests/*", "addons/gdUnit4/*", "reports/*", "doc/*", "*.md"]:
			assert_str(filter).contains(pattern)


func test_project_version_is_1_0_0() -> void:
	assert_str(ProjectSettings.get_setting("application/config/version")).is_equal("1.0.0")
