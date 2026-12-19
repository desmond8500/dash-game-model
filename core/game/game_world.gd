class_name GameWorld
extends Node2D
## Page de jeu générique : charge une carte, place le joueur, gère les
## changements de carte (Warp), la pause, le sac et les données de sauvegarde.
##
## Paramètres (SceneManager.goto(Pages.GAME, {...})) :
##   map: id de carte, spawn: nom du point d'arrivée,
##   position: [x, y] et facing: "s"... (chargement d'une sauvegarde).

const PLAYER := preload("res://core/actors/player.tscn")

## Cartes du jeu : id -> chemin de scène (rempli par games/<jeu>/setup.gd).
static var maps: Dictionary = {}
static var start_map: StringName


static func register_map(id: StringName, path: String, is_start := false) -> void:
	maps[id] = path
	if is_start or start_map == &"":
		start_map = id


var map_id: StringName
var map: Node2D
var player: Player
var _params: Dictionary = {}
var _changing := false

@onready var _debug: Label = %Debug


func setup(params: Dictionary) -> void:
	_params = params


func _ready() -> void:
	add_to_group(&"game_world")
	player = PLAYER.instantiate()
	player.stepped.connect(func(): Audio.play_sfx(&"step", 0.1))
	var pos: Variant = _params.get("position")
	_load_map(_params.get("map", start_map), _params.get("spawn", &"start"),
		Vector2(pos[0], pos[1]) if pos is Array else null)
	if _params.has("facing"):
		player.facing = _params.facing
	_debug.visible = OS.is_debug_build()


func _load_map(id: StringName, spawn: StringName, position: Variant = null) -> void:
	assert(maps.has(id), "Carte inconnue : %s" % id)
	if player.get_parent():
		player.get_parent().remove_child(player)
	if map:
		map.queue_free()
	map = load(maps[id]).instantiate()
	map_id = id
	add_child(map)
	move_child(map, 0)
	if position is Vector2:
		player.position = position
	else:
		var marker: Node2D = map.get_node_or_null(NodePath("Spawns/" + String(spawn)))
		if marker == null:
			marker = map.get_node_or_null(^"Spawns/start")
		player.position = marker.position if marker else Vector2.ZERO
	player.velocity = Vector2.ZERO
	map.get_node(^"World").add_child(player)
	player.get_node(^"Camera").reset_smoothing()
	var music: StringName = map.get_meta(&"music", &"")
	if music != &"":
		Audio.play_music(music)


## Change de carte avec un fondu (appelé par les Warp).
func change_map(id: StringName, spawn: StringName) -> void:
	if _changing:
		return
	_changing = true
	player.set_physics_process(false)
	await SceneManager.fade(1.0)
	_load_map.call_deferred(id, spawn)
	await get_tree().process_frame
	await get_tree().physics_frame
	player.set_physics_process(true)
	await SceneManager.fade(0.0)
	_changing = false


## Données à sauvegarder pour reprendre exactement ici.
func save_data() -> Dictionary:
	return {
		"map": String(map_id),
		"map_name": map.get_meta(&"display_name", String(map_id)),
		"position": [player.position.x, player.position.y],
		"facing": player.facing,
	}


func _process(_delta: float) -> void:
	if _debug.visible:
		var dev: String = InputManager.Device.keys()[InputManager.current_device]
		_debug.text = "%s  |  %s  |  %d FPS" % [dev, map_id, Engine.get_frames_per_second()]


func _unhandled_input(event: InputEvent) -> void:
	if SceneManager.has_overlay() or _changing:
		return
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		SceneManager.push_overlay(Pages.PAUSE)
	elif event.is_action_pressed(&"inventory"):
		get_viewport().set_input_as_handled()
		SceneManager.push_overlay(Pages.INVENTORY)
