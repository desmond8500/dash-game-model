extends Interactable
## Coffre de démonstration : s'ouvre une seule fois.

@export var item_name: String = "Potion"
@export var open_sound: StringName = &"chest_open"


func _on_interact(_by: Node) -> void:
	enabled = false
	hide_hint()
	Audio.play_sfx(open_sound)
	GameState.set_flag(&"chests_opened", int(GameState.get_flag(&"chests_opened", 0)) + 1)
	$Sprite.modulate = Color(0.6, 0.6, 0.6)
	var label := Label.new()
	label.text = "+1 %s" % item_name
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	label.position = Vector2(-30, -60)
	add_child(label)
	var t := create_tween()
	t.tween_property(label, "position:y", -90.0, 1.0)
	t.parallel().tween_property(label, "modulate:a", 0.0, 1.0)
	t.tween_callback(label.queue_free)
