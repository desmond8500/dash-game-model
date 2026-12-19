extends Page


func _ready() -> void:
	super()
	%Music.value = Settings.music_volume
	%Sfx.value = Settings.sfx_volume
	%Fullscreen.button_pressed = Settings.fullscreen
	%FullscreenRow.visible = not OS.has_feature("mobile")
	%Music.value_changed.connect(func(v): Settings.music_volume = v; Settings.apply())
	%Sfx.value_changed.connect(func(v): Settings.sfx_volume = v; Settings.apply(); Audio.play_sfx(&"ui_move"))
	%Fullscreen.toggled.connect(func(on): Settings.fullscreen = on; Settings.apply())
	%Back.pressed.connect(on_cancel)


func on_cancel() -> void:
	Settings.save_settings()
	SceneManager.pop_overlay()
