extends AutoworkTest

func test_setting_values() -> void:
	assert_true(bool(ProjectSettings.get_setting("blazium/livewallpaper/enabled")))
	assert_true(bool(ProjectSettings.get_setting("blazium/livewallpaper/cover_all_screens")))
	assert_false(bool(ProjectSettings.get_setting("blazium/livewallpaper/pause_on_lock")))

func test_mode_enum() -> void:
	assert_eq(LiveWallpaper.MODE_DISABLED, 0)
	assert_true(LiveWallpaper.MODE_RUN != LiveWallpaper.MODE_DISABLED)
	assert_true(LiveWallpaper.MODE_PREVIEW != LiveWallpaper.MODE_RUN)
	assert_true(LiveWallpaper.MODE_QUIT != LiveWallpaper.MODE_PREVIEW)

func test_disabled_runtime_state() -> void:
	assert_eq(LiveWallpaper.get_mode(), LiveWallpaper.MODE_DISABLED)
	assert_false(LiveWallpaper.is_attached())
	assert_eq(LiveWallpaper.get_workerw(), 0)
	assert_true(LiveWallpaper.has_method("request_exit"))
