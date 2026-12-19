extends Node
## Test de fumée : parcourt toutes les pages enregistrées.
## Lancer : godot --headless res://tests/smoke_test.tscn

var _errors := 0


func _ready() -> void:
	await _run()
	print("SMOKE TEST %s (%d erreur(s))" % ["OK" if _errors == 0 else "ÉCHEC", _errors])
	get_tree().quit(1 if _errors else 0)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_errors += 1
		push_error("Échec : " + msg)


func _run() -> void:
	for id in Pages.all():
		_check(ResourceLoader.exists(Pages.get_path_for(id)), "scène manquante pour %s" % id)
	await SceneManager.goto(Pages.MAIN_MENU, {}, false)
	_check(SceneManager.current_id == Pages.MAIN_MENU, "menu principal")
	await SceneManager.goto(Pages.GAME)
	_check(SceneManager.current_id == Pages.GAME, "page de jeu")
	SceneManager.push_overlay(Pages.PAUSE)
	_check(get_tree().paused, "pause active")
	SceneManager.push_overlay(Pages.OPTIONS)
	SceneManager.pop_overlay()
	SceneManager.pop_overlay()
	_check(not get_tree().paused, "pause levée")
	SceneManager.back()
	await get_tree().create_timer(1.0).timeout
	_check(SceneManager.current_id == Pages.MAIN_MENU, "retour au menu")
	Input.action_press(&"move_right")
	_check(InputManager.get_move_vector().x > 0.9, "action move_right")
	Input.action_release(&"move_right")
