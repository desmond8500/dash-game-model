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
	preload("res://games/demo/setup.gd").apply()
	var tracking := FileAccess.get_file_as_string("res://design/PAGES.md")
	for id in Pages.all():
		_check(ResourceLoader.exists(Pages.get_path_for(id)), "scène manquante pour %s" % id)
		_check(tracking.contains("`%s`" % id), "page %s absente de design/PAGES.md" % id)
	await SceneManager.goto(Pages.SPLASH, {}, false)
	_check(SceneManager.current_id == Pages.SPLASH, "écran de démarrage")
	await get_tree().create_timer(4.0).timeout
	_check(SceneManager.current_id == Pages.MAIN_MENU, "démarrage -> menu automatique")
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
	# Jeu : joueur présent, interaction avec un coffre.
	await SceneManager.goto(Pages.GAME)
	var game := SceneManager.current_page
	_check(game.player != null, "joueur instancié")
	_check(game.map_id == &"island", "carte de départ = île")
	var chest: Interactable = game.map.get_node("World/Chest1")
	game.player.global_position = chest.global_position + Vector2(0, 16)
	for i in 5:
		await get_tree().physics_frame
	_check(game.player.nearest_interactable() == chest, "coffre détecté à proximité")
	_check(Player.direction_name(Vector2(0, 1)) == "s", "direction sud")
	_check(Player.direction_name(Vector2(1, 0)) == "e", "direction est")
	_check(Player.direction_name(Vector2(-1, -1)) == "nw", "direction nord-ouest")
	_check(Player.direction_name(Vector2(1, 1)) == "se", "direction sud-est")
	chest.interact(game.player)
	_check(not chest.enabled, "coffre ouvert")
	_check(GameState.get_flag(&"chests_opened") == 1, "compteur de coffres")
	_check(GameState.item_count(&"potion") == 1, "potion dans le sac")
	SceneManager.push_overlay(Pages.INVENTORY)
	await get_tree().process_frame
	_check(SceneManager._overlays.back().get_child(0).get_node("%Grid").get_child_count() == 1, "sac affiche 1 objet")
	SceneManager.pop_overlay()
	await _test_dialogues()
	await _test_maps_and_saves()


func _test_maps_and_saves() -> void:
	await SceneManager.goto(Pages.GAME)
	var game: GameWorld = SceneManager.current_page
	# Passage vers la grotte en marchant sur le warp
	var warp: Node2D = game.map.get_node("Warp1")
	game.player.global_position = warp.global_position
	await get_tree().create_timer(1.2).timeout
	_check(game.map_id == &"cave", "warp île -> grotte")
	var spawn: Node2D = game.map.get_node("Spawns/from_island")
	_check(game.player.position.distance_to(spawn.position) < 4.0, "joueur au point d'arrivée")
	var chest: Interactable = game.map.get_node("World/Chest1")
	chest.interact(game.player)
	_check(GameState.item_count(&"gem") == 1, "gemme obtenue")
	# Sauvegarde puis rechargement
	game.player.position += Vector2(10, 5)
	var saved_pos := game.player.position
	_check(Saves.save(3), "sauvegarde emplacement 3")
	_check(Saves.describe(3).begins_with("Grotte"), "résumé de sauvegarde")
	GameState.reset()
	_check(Saves.load_slot(3), "chargement emplacement 3")
	await get_tree().create_timer(0.8).timeout
	game = SceneManager.current_page
	_check(game.map_id == &"cave", "carte restaurée")
	_check(game.player.position.distance_to(saved_pos) < 1.0, "position restaurée")
	_check(GameState.item_count(&"gem") == 1, "inventaire restauré")
	_check(not game.map.get_node("World/Chest1").enabled, "coffre resté ouvert")
	Saves.delete(3)
	_check(not Saves.exists(3), "sauvegarde supprimée")


func _test_dialogues() -> void:
	# Conditions
	GameState.set_flag(&"a", true)
	GameState.set_flag(&"n", 3)
	_check(GameState.check("a and n >= 3"), "condition and/>=")
	_check(not GameState.check("!a"), "condition négation")
	_check(GameState.check("n == 3 and !absent"), "condition == / absent")
	# Dialogue du sage : première rencontre
	var data := Dialogues.load_dialogue(&"sage")
	_check(not data.is_empty(), "dialogue sage chargé")
	_check(Dialogues.entry_node(data) == "intro", "entrée intro")
	Dialogues.start(&"sage")
	await get_tree().process_frame
	_check(Dialogues.active and get_tree().paused, "dialogue ouvert, jeu en pause")
	var page = SceneManager._overlays.back().get_child(0)
	page._ready_at = 0
	page.advance()  # termine le texte
	page.advance()  # -> menu
	page._ready_at = 0
	page.advance()  # termine le texte du menu, affiche les choix
	await get_tree().process_frame
	_check(page._choices.get_child_count() == 4, "4 choix affichés")
	page._choices.get_child(3).pressed.emit()  # Au revoir
	page._ready_at = 0
	page.advance()
	page.advance()
	await get_tree().process_frame
	_check(not Dialogues.active and not get_tree().paused, "dialogue fermé")
	_check(GameState.get_flag(&"met_sage"), "drapeau met_sage posé")
	_check(Dialogues.entry_node(data) == "again", "entrée again après rencontre")
	_check(Dialogues.format_text("x{chests_opened}y") == "x1y", "substitution {flag}")
	GameState.set_flag(&"chests_opened", 3)
	_check(Dialogues.entry_node(data) == "reward", "récompense après 3 coffres")
