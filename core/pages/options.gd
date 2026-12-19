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
	%AutoUpdate.button_pressed = Settings.auto_update
	%Prereleases.button_pressed = Settings.update_prereleases
	%AutoUpdate.toggled.connect(func(on): Settings.auto_update = on)
	%Prereleases.toggled.connect(func(on): Settings.update_prereleases = on)
	%CheckUpdate.pressed.connect(_check_update)
	%UpdateStatus.text = "Version installée : %s" % Updater.current_version
	%Back.pressed.connect(on_cancel)


func _check_update() -> void:
	if not Updater.is_supported():
		%UpdateStatus.text = "Indisponible dans l'éditeur."
		return
	%CheckUpdate.disabled = true
	%UpdateStatus.text = "Recherche…"
	Updater.check()
	var update: Dictionary = await Updater.check_finished
	%CheckUpdate.disabled = false
	if update.is_empty():
		%UpdateStatus.text = "Le jeu est à jour (%s)." % Updater.current_version
	else:
		%UpdateStatus.text = "Version %s disponible." % update.version
		SceneManager.push_overlay(Pages.UPDATE, {}, not SceneManager.current_id == Pages.MAIN_MENU)


func on_cancel() -> void:
	Settings.save_settings()
	SceneManager.pop_overlay()
