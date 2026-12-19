extends Page

@onready var _version: Label = %Version
@onready var _quit: Button = %Quit


func _ready() -> void:
	super()
	Audio.play_music(&"music_menu")
	_version.text = "v%s" % ProjectSettings.get_setting("application/config/version")
	_quit.visible = not OS.has_feature("mobile") and not OS.has_feature("web")
	var has_save := Saves.has_any()
	%Continue.visible = has_save
	%Load.visible = has_save
	if has_save:
		first_focus = %Continue
	%Continue.pressed.connect(func(): Saves.load_slot(Saves.latest_slot()))
	%Play.pressed.connect(func():
		GameState.reset()
		SceneManager.goto(Pages.GAME))
	%Load.pressed.connect(func(): SceneManager.push_overlay(Pages.SAVE_LOAD, {"mode": "load"}, false))
	%Options.pressed.connect(func(): SceneManager.push_overlay(Pages.OPTIONS, {}, false))
	_quit.pressed.connect(func(): get_tree().quit())
	%UpdateBtn.pressed.connect(func(): SceneManager.push_overlay(Pages.UPDATE, {}, false))
	Updater.check_finished.connect(_on_update_checked)
	_on_update_checked(Updater.available)
	Updater.auto_check()


func _on_update_checked(update: Dictionary) -> void:
	%UpdateBtn.visible = not update.is_empty()
	if not update.is_empty():
		%UpdateBtn.text = "Mise à jour %s disponible" % update.version


func on_cancel() -> void:
	pass
