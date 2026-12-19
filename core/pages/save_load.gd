extends Page
## Sauvegarder / charger : 3 emplacements.
## Paramètre "mode" : "save" (depuis la pause) ou "load" (depuis le menu).

var mode := "load"


func setup(params: Dictionary) -> void:
	mode = params.get("mode", "load")


func _ready() -> void:
	%Title.text = "Sauvegarder" if mode == "save" else "Charger"
	%Back.pressed.connect(on_cancel)
	_refresh()
	super()


func _refresh() -> void:
	var box: VBoxContainer = %Slots
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	for s in range(1, Saves.SLOTS + 1):
		var b := Button.new()
		b.custom_minimum_size.y = 72
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "%d.  %s" % [s, Saves.describe(s)]
		b.disabled = mode == "load" and not Saves.exists(s)
		b.pressed.connect(_on_slot.bind(s))
		box.add_child(b)
	first_focus = null
	for b in box.get_children():
		if not b.disabled:
			first_focus = b
			break
	if first_focus == null:
		first_focus = %Back


func _on_slot(slot: int) -> void:
	if mode == "save":
		var ok := Saves.save(slot)
		%Status.text = "Partie sauvegardée dans l'emplacement %d." % slot if ok else "Échec de la sauvegarde."
		_refresh()
		(%Slots.get_child(slot - 1) as Button).grab_focus.call_deferred()
	else:
		Saves.load_slot(slot)


func on_cancel() -> void:
	SceneManager.pop_overlay()
