class_name Interactable
extends Area2D
## Objet avec lequel le joueur peut interagir (coffre, PNJ, panneau...).
## Surcharger _on_interact() dans les objets dérivés.

signal interacted(by: Node)

@export var prompt: String = "Interagir"
@export var enabled: bool = true

var _hint: Label


func _ready() -> void:
	monitoring = false
	collision_layer = 4
	collision_mask = 0
	_hint = Label.new()
	_hint.text = "!"
	_hint.add_theme_font_size_override("font_size", 20)
	_hint.add_theme_color_override("font_outline_color", Color.BLACK)
	_hint.add_theme_constant_override("outline_size", 6)
	_hint.position = Vector2(-5, -56)
	_hint.visible = false
	add_child(_hint)
	area_entered.connect(func(_a): _hint.visible = enabled)
	area_exited.connect(func(_a): _hint.visible = false)
	monitoring = true
	collision_mask = 8


func interact(by: Node) -> void:
	if not enabled:
		return
	_on_interact(by)
	interacted.emit(by)


func _on_interact(_by: Node) -> void:
	pass


func hide_hint() -> void:
	_hint.visible = false
