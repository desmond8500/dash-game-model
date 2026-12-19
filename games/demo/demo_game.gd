extends Node2D
## Jeu de démonstration (placeholder de l'étape 1).
## L'étape 2 y ajoutera la carte isométrique et le personnage.

@onready var _debug: Label = %Debug


func _process(_delta: float) -> void:
	var dev: String = InputManager.Device.keys()[InputManager.current_device]
	_debug.text = "Périphérique : %s\nDéplacement : %s" % [dev, InputManager.get_move_vector().snapped(Vector2(0.01, 0.01))]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not SceneManager.has_overlay():
		get_viewport().set_input_as_handled()
		SceneManager.push_overlay(Pages.PAUSE)
