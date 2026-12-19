extends Node
## Registre des pages du jeu : chaque écran a un identifiant unique.
## C'est la source de vérité pour le suivi des pages (voir design/PAGES.md).
## Un jeu dérivé ajoute ou remplace des pages avec Pages.register().

const SPLASH := &"splash"
const MAIN_MENU := &"main_menu"
const OPTIONS := &"options"
const GAME := &"game"
const PAUSE := &"pause"
const DIALOGUE := &"dialogue"
const INVENTORY := &"inventory"
const SAVE_LOAD := &"save_load"
const UPDATE := &"update"

var _registry: Dictionary = {
	SPLASH: "res://core/pages/splash.tscn",
	MAIN_MENU: "res://core/pages/main_menu.tscn",
	OPTIONS: "res://core/pages/options.tscn",
	GAME: "res://games/demo/demo_game.tscn",
	PAUSE: "res://core/pages/pause.tscn",
	DIALOGUE: "res://core/pages/dialogue.tscn",
	INVENTORY: "res://core/pages/inventory.tscn",
	SAVE_LOAD: "res://core/pages/save_load.tscn",
	UPDATE: "res://core/pages/update.tscn",
}


func register(id: StringName, scene_path: String) -> void:
	_registry[id] = scene_path


func has(id: StringName) -> bool:
	return _registry.has(id)


func get_path_for(id: StringName) -> String:
	assert(_registry.has(id), "Page inconnue : %s" % id)
	return _registry[id]


func all() -> Dictionary:
	return _registry.duplicate()
