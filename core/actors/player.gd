class_name Player
extends CharacterBody2D
## Personnage joueur isométrique : déplacement libre sur la grille,
## animations 8 directions, collisions, interaction avec l'objet le plus proche.

signal stepped

@export var speed: float = 140.0
## Facteur vertical : 0.5 aligne les diagonales sur les bords des tuiles 2:1.
@export_range(0.3, 1.0) var iso_vertical_factor: float = 0.5
@export var acceleration: float = 1400.0

@export_group("Animations")
## Planche : 8 lignes (CharacterSheet.DIRECTIONS), colonnes = repos puis marche.
@export var sheet: Texture2D = preload("res://games/demo/art/hero_sheet.png")
@export var frame_size := Vector2i(32, 48)
@export var idle_frames: int = 2
@export var walk_frames: int = 4
@export var idle_fps: float = 2.0
@export var walk_fps: float = 8.0
## Images de la marche où un pas est joué (son).
@export var step_frames: PackedInt32Array = [0, 2]

var facing: String = "s"

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _zone: Area2D = $InteractZone


func _ready() -> void:
	_sprite.sprite_frames = CharacterSheet.build(sheet, frame_size, idle_frames, walk_frames, idle_fps, walk_fps)
	_sprite.frame_changed.connect(_on_frame_changed)
	_play("idle")


## Oriente le joueur vers un point (ex. le PNJ à qui il parle).
func face_towards(point: Vector2) -> void:
	facing = direction_name(point - global_position)
	_play("idle")


func _physics_process(delta: float) -> void:
	var input := InputManager.get_move_vector()
	var target := Vector2(input.x, input.y * iso_vertical_factor) * speed
	velocity = velocity.move_toward(target, acceleration * delta)
	move_and_slide()
	if input.length() > 0.2:
		facing = direction_name(input)
		_play("walk")
	else:
		_play("idle")


## Convertit une direction d'entrée en l'une des 8 directions.
static func direction_name(v: Vector2) -> String:
	return CharacterSheet.direction_name(v)


func _play(kind: String) -> void:
	var anim := StringName(kind + "_" + facing)
	if _sprite.animation == anim:
		return
	var was_walking := String(_sprite.animation).begins_with("walk")
	var f := _sprite.frame
	_sprite.play(anim)
	if kind == "walk" and was_walking:
		_sprite.frame = f  # changement de direction sans casser le cycle de marche


func _on_frame_changed() -> void:
	if String(_sprite.animation).begins_with("walk") and _sprite.frame in step_frames:
		stepped.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact"):
		var target := nearest_interactable()
		if target:
			get_viewport().set_input_as_handled()
			target.interact(self)


func nearest_interactable() -> Interactable:
	var best: Interactable = null
	var best_d := INF
	for area in _zone.get_overlapping_areas():
		if area is Interactable and area.enabled:
			var d := global_position.distance_squared_to(area.global_position)
			if d < best_d:
				best_d = d
				best = area
	return best
