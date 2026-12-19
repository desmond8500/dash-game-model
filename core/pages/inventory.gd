extends Page
## Sac : grille des objets possédés + détail de l'objet sélectionné.

const COLUMNS := 6
const SLOT_SIZE := Vector2(96, 96)


func _ready() -> void:
	_build()
	super()
	%Close.pressed.connect(on_cancel)


func _build() -> void:
	var grid: GridContainer = %Grid
	grid.columns = COLUMNS
	for c in grid.get_children():
		c.queue_free()
	var ids := GameState.inventory.keys()
	%Empty.visible = ids.is_empty()
	for id in ids:
		var b := Button.new()
		b.custom_minimum_size = SLOT_SIZE
		b.icon = GameState.item_icon(id)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		b.tooltip_text = GameState.item_name(id)
		var count := Label.new()
		count.text = "x%d" % GameState.item_count(id)
		count.add_theme_font_size_override("font_size", 20)
		count.add_theme_color_override("font_outline_color", Color.BLACK)
		count.add_theme_constant_override("outline_size", 5)
		count.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		count.position -= Vector2(8, 4)
		count.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		count.grow_vertical = Control.GROW_DIRECTION_BEGIN
		b.add_child(count)
		b.focus_entered.connect(_select.bind(id))
		b.mouse_entered.connect(_select.bind(id))
		b.pressed.connect(_select.bind(id))
		grid.add_child(b)
	first_focus = grid.get_child(0) if grid.get_child_count() > 0 else %Close
	if not ids.is_empty():
		_select(ids[0])
	else:
		%ItemName.text = ""
		%ItemDesc.text = ""


func _select(id: StringName) -> void:
	%ItemName.text = GameState.item_name(id)
	%ItemDesc.text = GameState.item_data(id).get("description", "")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inventory") or event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		on_cancel()
	else:
		super(event)


func on_cancel() -> void:
	SceneManager.pop_overlay()
