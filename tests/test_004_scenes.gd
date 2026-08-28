extends AutoworkTest

func test_example_scene_instantiates() -> void:
	var packed: PackedScene = load("res://examples/main.tscn")
	assert_not_null(packed, "Failed to load res://examples/main.tscn")
	var inst := packed.instantiate()
	assert_not_null(inst, "Failed to instantiate res://examples/main.tscn")
	assert_true(inst is Node2D, "Wallpaper scene should draw in viewport space as a Node2D")
	assert_not_null(inst.get_script(), "Wallpaper scene is missing examples/main.gd")
	assert_eq(inst.get("TITLE_PHRASES").size(), 3, "Wallpaper scene should define moving banner phrases")
	inst.free()

func test_livewallpaper_api() -> void:
	assert_true(LiveWallpaper.has_method("get_mode"))
	assert_true(LiveWallpaper.has_method("is_attached"))
	assert_true(LiveWallpaper.has_method("get_workerw"))
	assert_true(LiveWallpaper.has_method("request_exit"))
