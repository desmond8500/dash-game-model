extends Page
## Écran de démarrage : logo en fondu, puis menu principal.
## N'importe quelle touche, bouton ou toucher passe l'écran.

@export var hold_time: float = 1.6

var _done := false


func _ready() -> void:
	super()
	%Content.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(%Content, "modulate:a", 1.0, 0.6)
	t.tween_interval(hold_time)
	t.tween_callback(_finish)


func _input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventJoypadButton or event is InputEventScreenTouch or event is InputEventMouseButton):
		get_viewport().set_input_as_handled()
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	SceneManager.goto(Pages.MAIN_MENU, {}, false)


func on_cancel() -> void:
	_finish()
