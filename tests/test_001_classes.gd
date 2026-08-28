extends AutoworkTest

const SETTING_KEYS := [
	"blazium/livewallpaper/enabled",
	"blazium/livewallpaper/cover_all_screens",
	"blazium/livewallpaper/pause_on_lock",
]

func test_runtime_classes_exist() -> void:
	assert_true(ClassDB.class_exists("LiveWallpaper"), "Build Blazium with the livewallpaper module enabled")
	assert_true(ClassDB.class_exists("Autowork"))
	assert_true(ClassDB.class_exists("EditorExportPlatformWindowsLiveWallpaper"))

func test_livewallpaper_singleton() -> void:
	assert_true(Engine.has_singleton("LiveWallpaper"))
	assert_not_null(LiveWallpaper)
	assert_eq(LiveWallpaper.get_mode(), LiveWallpaper.MODE_DISABLED)

func test_livewallpaper_project_settings_exist() -> void:
	for key in SETTING_KEYS:
		assert_true(ProjectSettings.has_setting(key), "Missing %s" % key)

func test_does_not_steal_script_flag() -> void:
	assert_eq(LiveWallpaper.get_mode(), LiveWallpaper.MODE_DISABLED)
	assert_false(LiveWallpaper.is_attached())

func test_example_scene_exists() -> void:
	assert_true(ResourceLoader.exists("res://examples/main.tscn"), "Missing res://examples/main.tscn")
