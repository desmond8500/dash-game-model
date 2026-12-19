class_name Npc
extends Interactable
## Personnage non joueur : se tourne vers le joueur et lance un dialogue.

@export var dialogue_id: StringName
@export var display_name: String = ""
@export var sheet: Texture2D
@export var frame_size := Vector2i(32, 48)
@export var idle_frames: int = 2
## Direction de repos ("s", "se", "e", "ne", "n", "nw", "w", "sw").
@export var facing: String = "s"

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	super()
	prompt = "Parler"
	if sheet:
		_sprite.sprite_frames = CharacterSheet.build(sheet, frame_size, idle_frames, 0)
		_sprite.play(StringName("idle_" + facing))


func _on_interact(by: Node) -> void:
	if dialogue_id == &"" or Dialogues.active:
		return
	hide_hint()
	var initial := facing
	if by is Node2D:
		_look(CharacterSheet.direction_name(by.global_position - global_position))
		if by.has_method("face_towards"):
			by.face_towards(global_position)
	await Dialogues.start(dialogue_id)
	_look(initial)


func _look(dir: String) -> void:
	if _sprite.sprite_frames:
		_sprite.play(StringName("idle_" + dir))
