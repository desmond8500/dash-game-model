extends Interactable
## Coffre : donne un objet une seule fois. L'ouverture est mémorisée
## dans GameState (donc sauvegardée) sous la clé "chest:<carte>/<nom>".

@export var item_id: StringName = &"potion"
@export var item_count: int = 1
@export var open_sound: StringName = &"chest_open"


func _ready() -> void:
	super()
	prompt = "Ouvrir"
	if GameState.get_flag(persist_key()):
		_set_opened()


func persist_key() -> StringName:
	var map_name := "?"
	if owner and not owner.scene_file_path.is_empty():
		map_name = owner.scene_file_path.get_file().get_basename()
	return StringName("chest:%s/%s" % [map_name, name])


func _on_interact(_by: Node) -> void:
	_set_opened()
	Audio.play_sfx(open_sound)
	GameState.set_flag(persist_key(), true)
	GameState.set_flag(&"chests_opened", int(GameState.get_flag(&"chests_opened", 0)) + 1)
	GameState.add_item(item_id, item_count)
	_float_text("+%d %s" % [item_count, GameState.item_name(item_id)])


func _set_opened() -> void:
	enabled = false
	hide_hint()
	$Sprite.modulate = Color(0.6, 0.6, 0.6)


func _float_text(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	label.position = Vector2(-40, -60)
	add_child(label)
	var t := create_tween()
	t.tween_property(label, "position:y", -90.0, 1.0)
	t.parallel().tween_property(label, "modulate:a", 0.0, 1.0)
	t.tween_callback(label.queue_free)
