class_name VirtualJoystick
extends Control
## Joystick virtuel tactile « flottant » : il apparaît là où le pouce
## touche la zone (moitié gauche de l'écran par défaut) et alimente
## InputManager.touch_vector. Visible uniquement en mode tactile.

@export var radius: float = 90.0
@export var knob_radius: float = 40.0
@export_range(0.0, 1.0) var zone_width_ratio: float = 0.5

var _finger := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	InputManager.device_changed.connect(func(_d): _update_visibility())
	_update_visibility()


func _update_visibility() -> void:
	visible = InputManager.current_device == InputManager.Device.TOUCH
	if not visible:
		_release()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1 and event.position.x < size.x * zone_width_ratio:
			_finger = event.index
			_origin = event.position
			_knob = event.position
			visible = true
			queue_redraw()
		elif not event.pressed and event.index == _finger:
			_release()
	elif event is InputEventScreenDrag and event.index == _finger:
		var offset: Vector2 = (event.position - _origin).limit_length(radius)
		_knob = _origin + offset
		InputManager.touch_vector = offset / radius
		queue_redraw()


func _release() -> void:
	_finger = -1
	InputManager.touch_vector = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if _finger == -1:
		return
	draw_circle(_origin, radius, Color(1, 1, 1, 0.15))
	draw_arc(_origin, radius, 0, TAU, 48, Color(1, 1, 1, 0.4), 3.0)
	draw_circle(_knob, knob_radius, Color(1, 1, 1, 0.5))
