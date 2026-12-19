extends Node
## Point d'entrée : applique la configuration du jeu puis ouvre l'écran de démarrage.

## Script de configuration du jeu actif (games/<nom>/setup.gd).
const GAME_SETUP := preload("res://games/demo/setup.gd")


func _ready() -> void:
	GAME_SETUP.apply()
	SceneManager.goto.call_deferred(Pages.SPLASH, {}, false)
