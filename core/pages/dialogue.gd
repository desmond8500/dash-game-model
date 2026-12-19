extends Page
## Boîte de dialogue : texte progressif, choix, avance au clavier,
## à la manette (interact) ou au toucher / clic n'importe où.

signal closed

@export var chars_per_second: float = 45.0
## Délai anti double-appui à l'ouverture et entre deux répliques.
@export var input_guard: float = 0.15

var _id: StringName
var _data: Dictionary
var _node: Dictionary
var _typing := false
var _tween: Tween
var _ready_at := 0
var _last_blip := 0

@onready var _speaker: Label = %Speaker
@onready var _text: RichTextLabel = %Text
@onready var _choices: VBoxContainer = %Choices
@onready var _more: Label = %More


func setup(params: Dictionary) -> void:
	_id = params.get("id", &"")
	_data = params.get("data", {})


func _ready() -> void:
	super()
	gui_input.connect(_on_gui_input)
	_show(Dialogues.entry_node(_data))


func _show(key: String) -> void:
	var nodes: Dictionary = _data.get("nodes", {})
	if key.is_empty() or not nodes.has(key):
		_close()
		return
	_node = nodes[key]
	Dialogues.apply_effects(_node)
	var speaker: String = _node.get("speaker", "")
	_speaker.text = speaker
	_speaker.visible = not speaker.is_empty()
	_text.text = Dialogues.format_text(_node.get("text", ""))
	_text.visible_characters = 0
	_clear_choices()
	_more.visible = false
	_typing = true
	_ready_at = Time.get_ticks_msec() + int(input_guard * 1000)
	var total := _text.get_total_character_count()
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_visible_chars, 0, total, total / chars_per_second)
	_tween.tween_callback(_finish_typing)


func _set_visible_chars(n: int) -> void:
	_text.visible_characters = n
	if n - _last_blip >= 3:
		_last_blip = n
		Audio.play_sfx(&"dialogue_blip", 0.08)
	elif n < _last_blip:
		_last_blip = n


func _finish_typing() -> void:
	if _tween:
		_tween.kill()
	_text.visible_characters = -1
	_typing = false
	var choices := Dialogues.visible_choices(_node)
	if choices.is_empty():
		_more.visible = true
		return
	for c in choices:
		var b := Button.new()
		b.text = c.get("text", "...")
		b.custom_minimum_size.y = 64
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(_on_choice.bind(c))
		_choices.add_child(b)
	if InputManager.current_device != InputManager.Device.TOUCH:
		Audio.quiet_ui()
		_choices.get_child(0).grab_focus()


func _on_choice(choice: Dictionary) -> void:
	Dialogues.apply_effects(choice)
	_show(choice.get("next", ""))


func _clear_choices() -> void:
	for c in _choices.get_children():
		_choices.remove_child(c)
		c.queue_free()


## Avance : termine le texte en cours, sinon passe à la suite.
func advance() -> void:
	if Time.get_ticks_msec() < _ready_at:
		return
	if _typing:
		_finish_typing()
	elif _choices.get_child_count() == 0:
		_show(_node.get("next", ""))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"cancel"):
		get_viewport().set_input_as_handled()
		advance()


func _on_gui_input(event: InputEvent) -> void:
	var tap: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventScreenTouch and event.pressed)
	if tap:
		accept_event()
		advance()


func on_cancel() -> void:
	advance()


func _close() -> void:
	closed.emit()
	SceneManager.pop_overlay()
