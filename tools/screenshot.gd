extends Node
## Capture d'écran automatisée (vérif. visuelle / CI).
## Lancer : godot res://tools/screenshot.tscn -- <dossier_sortie>

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://"
	preload("res://games/demo/setup.gd").apply()
	SceneManager.goto(Pages.SPLASH, {}, false)
	await get_tree().create_timer(1.2).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("00_splash.png"))
	await get_tree().create_timer(3.0).timeout
	await get_tree().create_timer(0.5).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("01_menu.png"))
	await SceneManager.goto(Pages.GAME)
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("02_game.png"))
	Input.action_press(&"move_right")
	Input.action_press(&"move_down")
	await get_tree().create_timer(1.5).timeout
	Input.action_release(&"move_right")
	Input.action_release(&"move_down")
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("03_moved.png"))
	Dialogues.start(&"sage")
	await get_tree().create_timer(0.5).timeout
	var dlg = SceneManager._overlays.back().get_child(0)
	dlg.advance()
	await get_tree().create_timer(0.3).timeout
	dlg.advance()
	await get_tree().create_timer(1.5).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("05_dialogue.png"))
	SceneManager.pop_overlay()
	GameState.add_item(&"potion", 2)
	GameState.add_item(&"coin", 15)
	GameState.add_item(&"key")
	SceneManager.push_overlay(Pages.INVENTORY)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("06_inventory.png"))
	SceneManager.pop_overlay()
	var game: GameWorld = SceneManager.current_page
	game.change_map(&"cave", &"from_island")
	await get_tree().create_timer(1.5).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("07_cave.png"))
	SceneManager.push_overlay(Pages.SAVE_LOAD, {"mode": "save"})
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("08_save.png"))
	SceneManager.pop_overlay()
	SceneManager.push_overlay(Pages.PAUSE)
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png(out.path_join("04_pause.png"))
	get_tree().quit()
