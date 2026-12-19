extends Page

@onready var _version: Label = %Version
@onready var _quit: Button = %Quit


func _ready() -> void:
	super()
	Audio.play_music(&"music_menu")
	_version.text = "v%s" % ProjectSettings.get_setting("application/config/version")
	_quit.visible = not OS.has_feature("mobile") and not OS.has_feature("web")
	%Play.pressed.connect(func(): SceneManager.goto(Pages.GAME))
	%Options.pressed.connect(func(): SceneManager.push_overlay(Pages.OPTIONS, {}, false))
	_quit.pressed.connect(func(): get_tree().quit())


func on_cancel() -> void:
	pass
