extends Node
## Navigation entre les pages avec fondu, plus une pile d'overlays
## (pause, options par-dessus le jeu...).

signal page_changed(id: StringName)

const FADE_TIME := 0.25

var current_id: StringName
var current_page: Node
var _overlays: Array[Node] = []
var _history: Array[StringName] = []
var _fade_layer: CanvasLayer
var _fade: ColorRect
var _busy := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade)


## Remplace la page courante (et ferme les overlays).
func goto(id: StringName, params: Dictionary = {}, remember := true) -> void:
	if _busy:
		return
	_busy = true
	await fade(1.0)
	clear_overlays()
	if current_page:
		if remember and current_id != &"":
			_history.append(current_id)
		current_page.queue_free()
	current_page = _instantiate(id, params)
	current_id = id
	get_tree().root.add_child(current_page)
	get_tree().paused = false
	page_changed.emit(id)
	await fade(0.0)
	_busy = false


## Revient à la page précédente de l'historique.
func back() -> void:
	if not _overlays.is_empty():
		pop_overlay()
	elif not _history.is_empty():
		goto(_history.pop_back(), {}, false)


## Affiche une page par-dessus la page courante.
func push_overlay(id: StringName, params: Dictionary = {}, pause_game := true) -> Node:
	var page := _instantiate(id, params)
	page.process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 10 + _overlays.size()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	layer.add_child(page)
	get_tree().root.add_child(layer)
	_overlays.append(layer)
	if pause_game:
		get_tree().paused = true
	return page


func pop_overlay() -> void:
	if _overlays.is_empty():
		return
	_overlays.pop_back().queue_free()
	if _overlays.is_empty():
		get_tree().paused = false


func clear_overlays() -> void:
	while not _overlays.is_empty():
		_overlays.pop_back().queue_free()


func has_overlay() -> bool:
	return not _overlays.is_empty()


func _instantiate(id: StringName, params: Dictionary) -> Node:
	var scene: PackedScene = load(Pages.get_path_for(id))
	var node := scene.instantiate()
	if node.has_method("setup"):
		node.setup(params)
	return node


## Fondu au noir (1.0) ou retour à l'image (0.0).
func fade(target: float) -> void:
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP if target > 0.0 else Control.MOUSE_FILTER_IGNORE
	var t := create_tween()
	t.tween_property(_fade, "modulate:a", target, FADE_TIME)
	await t.finished
