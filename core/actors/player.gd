class_name Player
extends CharacterBody2D
## Personnage joueur isométrique : déplacement libre sur la grille,
## collisions avec les tuiles, interaction avec l'objet le plus proche.

@export var speed: float = 140.0
## Facteur vertical : 0.5 aligne les diagonales sur les bords des tuiles 2:1.
@export_range(0.3, 1.0) var iso_vertical_factor: float = 0.5
@export var acceleration: float = 1400.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _zone: Area2D = $InteractZone

var _bob_time := 0.0


func _physics_process(delta: float) -> void:
	var input := InputManager.get_move_vector()
	var target := Vector2(input.x, input.y * iso_vertical_factor) * speed
	velocity = velocity.move_toward(target, acceleration * delta)
	move_and_slide()
	if absf(input.x) > 0.1:
		_sprite.flip_h = input.x < 0.0
	# Petit rebond de marche en attendant de vraies animations.
	if input.length() > 0.1:
		_bob_time += delta * 12.0
		_sprite.position.y = -absf(sin(_bob_time)) * 2.0
	else:
		_bob_time = 0.0
		_sprite.position.y = 0.0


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
