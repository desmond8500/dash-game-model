extends Node
## Entrées unifiées : clavier, manette et tactile.
## Le jeu lit uniquement des actions (move_*, interact, cancel, pause)
## et get_move_vector(), sans se soucier du périphérique.

signal device_changed(device: Device)

enum Device { KEYBOARD, GAMEPAD, TOUCH }

const DEADZONE := 0.2

var current_device: Device = Device.KEYBOARD
## Vecteur alimenté par le joystick virtuel tactile.
var touch_vector: Vector2 = Vector2.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_register_default_actions()
	if is_touch_platform():
		current_device = Device.TOUCH


func is_touch_platform() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


## Direction de déplacement normalisée (longueur max 1).
func get_move_vector() -> Vector2:
	var v := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down", DEADZONE)
	if touch_vector.length() > v.length():
		v = touch_vector
	return v.limit_length(1.0)


func _input(event: InputEvent) -> void:
	var device := current_device
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		device = Device.TOUCH
	elif event is InputEventJoypadButton:
		device = Device.GAMEPAD
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		device = Device.GAMEPAD
	elif event is InputEventKey:
		device = Device.KEYBOARD
	elif event is InputEventMouseButton and not event.device == InputEvent.DEVICE_ID_EMULATION:
		device = Device.KEYBOARD
	if device != current_device:
		current_device = device
		device_changed.emit(device)


func _register_default_actions() -> void:
	_add(&"move_up", [_key(KEY_W), _key(KEY_Z), _key(KEY_UP), _joy_btn(JOY_BUTTON_DPAD_UP), _joy_axis(JOY_AXIS_LEFT_Y, -1.0)])
	_add(&"move_down", [_key(KEY_S), _key(KEY_DOWN), _joy_btn(JOY_BUTTON_DPAD_DOWN), _joy_axis(JOY_AXIS_LEFT_Y, 1.0)])
	_add(&"move_left", [_key(KEY_A), _key(KEY_Q), _key(KEY_LEFT), _joy_btn(JOY_BUTTON_DPAD_LEFT), _joy_axis(JOY_AXIS_LEFT_X, -1.0)])
	_add(&"move_right", [_key(KEY_D), _key(KEY_RIGHT), _joy_btn(JOY_BUTTON_DPAD_RIGHT), _joy_axis(JOY_AXIS_LEFT_X, 1.0)])
	_add(&"interact", [_key(KEY_E), _key(KEY_SPACE), _key(KEY_ENTER), _joy_btn(JOY_BUTTON_A)])
	_add(&"cancel", [_key(KEY_BACKSPACE), _joy_btn(JOY_BUTTON_B)])
	_add(&"inventory", [_key(KEY_I), _key(KEY_TAB), _joy_btn(JOY_BUTTON_Y)])
	_add(&"pause", [_key(KEY_ESCAPE), _key(KEY_P), _joy_btn(JOY_BUTTON_START)])


func _add(action: StringName, events: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.5)
	for e in events:
		InputMap.action_add_event(action, e)


func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e


func _joy_btn(button: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	return e


func _joy_axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	return e
