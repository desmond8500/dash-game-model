extends Node2D
## Jeu de démonstration : charge la carte, place le joueur au point
## de départ et gère la pause.

const PLAYER := preload("res://core/actors/player.tscn")

@export var map_scene: PackedScene = preload("res://games/demo/demo_map.tscn")

var player: Player

@onready var _debug: Label = %Debug


func _ready() -> void:
	var map := map_scene.instantiate()
	add_child(map)
	move_child(map, 0)
	player = PLAYER.instantiate()
	var start: Node2D = map.get_node_or_null("PlayerStart")
	player.position = start.position if start else Vector2.ZERO
	map.get_node("World").add_child(player)
	player.stepped.connect(func(): Audio.play_sfx(&"step", 0.1))
	Audio.play_music(&"music_game")
	_debug.visible = OS.is_debug_build()


func _process(_delta: float) -> void:
	if _debug.visible:
		var dev: String = InputManager.Device.keys()[InputManager.current_device]
		_debug.text = "%s  |  %d FPS" % [dev, Engine.get_frames_per_second()]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not SceneManager.has_overlay():
		get_viewport().set_input_as_handled()
		SceneManager.push_overlay(Pages.PAUSE)
