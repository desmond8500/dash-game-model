class_name Warp
extends Area2D
## Passage vers une autre carte : quand le joueur marche dessus,
## le GameWorld charge target_map et place le joueur sur target_spawn.

@export var target_map: StringName
@export var target_spawn: StringName = &"start"


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2  # calque du joueur
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body is Player:
		var world := get_tree().get_first_node_in_group(&"game_world")
		if world:
			world.change_map(target_map, target_spawn)
