class_name Page
extends Control
## Base de toutes les pages : focus automatique pour clavier/manette
## et action "cancel" pour revenir en arrière.

## Contrôle qui reçoit le focus à l'ouverture (navigation clavier/manette).
@export var first_focus: Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	InputManager.device_changed.connect(_on_device_changed)
	_grab_initial_focus.call_deferred()


## Reçoit les paramètres passés à SceneManager.goto / push_overlay.
func setup(_params: Dictionary) -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"cancel"):
		get_viewport().set_input_as_handled()
		Audio.play_sfx(&"ui_back")
		on_cancel()


## À surcharger : comportement du bouton retour.
func on_cancel() -> void:
	SceneManager.back()


func _grab_initial_focus() -> void:
	if first_focus and InputManager.current_device != InputManager.Device.TOUCH:
		Audio.quiet_ui()
		first_focus.grab_focus()


func _on_device_changed(device: InputManager.Device) -> void:
	if device != InputManager.Device.TOUCH and get_viewport().gui_get_focus_owner() == null:
		_grab_initial_focus()
