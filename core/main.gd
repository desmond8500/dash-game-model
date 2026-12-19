extends Node
## Point d'entrée : ouvre le menu principal.


func _ready() -> void:
	SceneManager.goto.call_deferred(Pages.MAIN_MENU, {}, false)
