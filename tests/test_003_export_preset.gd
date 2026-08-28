extends AutoworkTest

func test_export_presets_cover_exe_and_zip() -> void:
	assert_true(FileAccess.file_exists("res://export_presets.cfg"), "Missing export_presets.cfg")
	var text := FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_true(text.contains("name=\"Windows Live Wallpaper\""), "Missing Windows Live Wallpaper preset")
	assert_true(text.contains("name=\"Windows Live Wallpaper Zip\""), "Missing Windows Live Wallpaper Zip preset")
	assert_true(text.contains("name=\"Windows Desktop Pack\""), "Missing Windows Desktop Pack fallback preset")
	assert_true(text.contains("platform=\"Windows Live Wallpaper\""), "Preset platform must be Windows Live Wallpaper")
	assert_true(text.contains("export/livewallpaper_module_tests.exe"), "Missing .exe export path")
	assert_true(text.contains("export/livewallpaper_module_tests.zip"), "Missing .zip export path")
	assert_true(text.contains("livewallpaper/cover_all_screens"))
	assert_true(text.contains("livewallpaper/pause_on_lock"))
	assert_false(text.contains("../" + "blazium"), "Export presets must not hardcode a sibling engine path")
