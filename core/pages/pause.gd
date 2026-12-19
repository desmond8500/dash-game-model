extends Page


func _ready() -> void:
	super()
	%Resume.pressed.connect(on_cancel)
	%Save.pressed.connect(func(): SceneManager.push_overlay(Pages.SAVE_LOAD, {"mode": "save"}))
	%Options.pressed.connect(func(): SceneManager.push_overlay(Pages.OPTIONS))
	%Menu.pressed.connect(func(): SceneManager.goto(Pages.MAIN_MENU, {}, false))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		on_cancel()
	else:
		super(event)


func on_cancel() -> void:
	SceneManager.pop_overlay()
