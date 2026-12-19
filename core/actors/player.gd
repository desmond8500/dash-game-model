class_name Player
extends CharacterBody2D
## Personnage joueur isométrique : déplacement libre sur la grille,
## animations 8 directions, collisions, interaction avec l'objet le plus proche.

signal stepped

## Ordre des lignes de la planche de sprites (sens horaire depuis le sud).
const DIRECTIONS := ["s", "se", "e", "ne", "n", "nw", "w", "sw"]

@export var speed: float = 140.0
## Facteur vertical : 0.5 aligne les diagonales sur les bords des tuiles 2:1.
@export_range(0.3, 1.0) var iso_vertical_factor: float = 0.5
@export var acceleration: float = 1400.0

@export_group("Animations")
## Planche : 8 lignes (DIRECTIONS), colonnes = repos puis marche.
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
	_sprite.sprite_frames = build_sprite_frames()
	_sprite.frame_changed.connect(_on_frame_changed)
	_play("idle")


func build_sprite_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for row in DIRECTIONS.size():
		var dir: String = DIRECTIONS[row]
		_add_anim(frames, "idle_" + dir, row, 0, idle_frames, idle_fps)
		_add_anim(frames, "walk_" + dir, row, idle_frames, walk_frames, walk_fps)
	return frames


func _add_anim(frames: SpriteFrames, anim: String, row: int, first_col: int, count: int, fps: float) -> void:
	frames.add_animation(anim)
	frames.set_animation_speed(anim, fps)
	frames.set_animation_loop(anim, true)
	for i in count:
		var tex := AtlasTexture.new()
		tex.atlas = sheet
		tex.region = Rect2(Vector2((first_col + i) * frame_size.x, row * frame_size.y), frame_size)
		frames.add_frame(anim, tex)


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
	# Angle mesuré depuis le sud (0) en tournant vers l'est (sens de DIRECTIONS).
	var a := fposmod(PI / 2.0 - v.angle(), TAU)
	return DIRECTIONS[int(round(a / (TAU / 8.0))) % 8]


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
