extends RefCounted
## Configuration propre au jeu : pages et sons enregistrés au démarrage.
## Chaque jeu dans games/<nom>/ fournit son setup.gd ; core/main.gd pointe dessus.


static func apply() -> void:
	Pages.register(Pages.GAME, "res://games/demo/demo_game.tscn")
	GameWorld.register_map(&"island", "res://games/demo/maps/island.tscn", true)
	GameWorld.register_map(&"cave", "res://games/demo/maps/cave.tscn")
	GameState.items_file = "res://games/demo/items.json"
	Audio.register(&"music_menu", "res://games/demo/audio/music_menu.ogg")
	Audio.register(&"music_game", "res://games/demo/audio/music_game.ogg")
	Audio.register(&"step", "res://games/demo/audio/step.wav")
	Audio.register(&"chest_open", "res://games/demo/audio/chest_open.wav")
	Dialogues.directory = "res://games/demo/dialogues/"
