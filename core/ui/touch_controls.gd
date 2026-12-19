extends CanvasLayer
## Commandes tactiles superposées au jeu : joystick + boutons d'action.
## Les boutons déclenchent les mêmes actions que clavier/manette.


func _ready() -> void:
	%ActionBtn.pressed.connect(func(): _tap(&"interact"))
	%PauseBtn.pressed.connect(func(): _tap(&"pause"))
	%BagBtn.pressed.connect(func(): _tap(&"inventory"))
	InputManager.device_changed.connect(func(_d): _refresh())
	_refresh()


func _refresh() -> void:
	%Buttons.visible = InputManager.current_device == InputManager.Device.TOUCH


func _tap(action: StringName) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event.call_deferred(up)
