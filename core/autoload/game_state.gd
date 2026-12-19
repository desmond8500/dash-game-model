extends Node
## État de la partie : drapeaux (quêtes, dialogues, coffres ouverts),
## inventaire et temps de jeu. Sérialisable pour la sauvegarde.

signal flag_changed(name: StringName, value: Variant)
signal inventory_changed(item_id: StringName, count: int)

var flags: Dictionary = {}
## Inventaire : id d'objet -> quantité (ordre d'obtention conservé).
var inventory: Dictionary = {}
## Temps de jeu cumulé en secondes.
var play_time: float = 0.0

## Catalogue des objets, chargé depuis un JSON (voir items_file).
var items_file: String = "res://games/demo/items.json":
	set(v):
		items_file = v
		_items.clear()
var _items: Dictionary = {}


func _process(delta: float) -> void:
	if not get_tree().paused and SceneManager.current_id == Pages.GAME:
		play_time += delta


# --- Drapeaux -----------------------------------------------------------

func get_flag(flag: StringName, default: Variant = false) -> Variant:
	return flags.get(flag, default)


func set_flag(flag: StringName, value: Variant = true) -> void:
	flags[flag] = value
	flag_changed.emit(flag, value)


## Évalue une condition texte : "flag", "!flag", "flag >= 3",
## "has:objet", "has:objet >= 2"... combinables avec " and ".
func check(condition: String) -> bool:
	condition = condition.strip_edges()
	if condition.is_empty():
		return true
	for part in condition.split(" and "):
		if not _check_one(part.strip_edges()):
			return false
	return true


func _value_of(key: String, default: Variant) -> Variant:
	if key.begins_with("has:"):
		return item_count(StringName(key.substr(4)))
	return get_flag(StringName(key), default)


func _check_one(c: String) -> bool:
	if c.begins_with("!"):
		return not bool(_value_of(c.substr(1).strip_edges(), false))
	for op in [">=", "<=", "==", "!=", ">", "<"]:
		var i := c.find(op)
		if i > 0:
			var value: Variant = _value_of(c.substr(0, i).strip_edges(), 0)
			var raw := c.substr(i + op.length()).strip_edges()
			var other: Variant = str_to_var(raw) if raw.is_valid_float() or raw in ["true", "false"] else raw
			match op:
				">=": return value >= other
				"<=": return value <= other
				"==": return value == other
				"!=": return value != other
				">": return value > other
				"<": return value < other
	return bool(_value_of(c, false))


# --- Objets et inventaire -------------------------------------------------

func item_data(id: StringName) -> Dictionary:
	if _items.is_empty():
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(items_file))
		_items = data if typeof(data) == TYPE_DICTIONARY else {}
	return _items.get(String(id), {"name": String(id), "description": "", "icon": "", "stack": 99})


func item_name(id: StringName) -> String:
	return item_data(id).get("name", String(id))


func item_icon(id: StringName) -> Texture2D:
	var path: String = item_data(id).get("icon", "")
	return load(path) if not path.is_empty() and ResourceLoader.exists(path) else null


func item_count(id: StringName) -> int:
	return inventory.get(id, 0)


## Ajoute des objets (limités par "stack"). Renvoie la quantité réellement ajoutée.
func add_item(id: StringName, count: int = 1) -> int:
	var max_stack: int = int(item_data(id).get("stack", 99))
	var before := item_count(id)
	var after := mini(before + count, max_stack)
	if after == before:
		return 0
	inventory[id] = after
	inventory_changed.emit(id, after)
	return after - before


func remove_item(id: StringName, count: int = 1) -> bool:
	if item_count(id) < count:
		return false
	inventory[id] = item_count(id) - count
	if inventory[id] <= 0:
		inventory.erase(id)
	inventory_changed.emit(id, item_count(id))
	return true


# --- Sauvegarde ---------------------------------------------------------

func to_dict() -> Dictionary:
	var inv := {}
	for k in inventory:
		inv[String(k)] = inventory[k]
	var fl := {}
	for k in flags:
		fl[String(k)] = flags[k]
	return {"flags": fl, "inventory": inv, "play_time": play_time}


func from_dict(d: Dictionary) -> void:
	reset()
	for k in d.get("flags", {}):
		flags[StringName(k)] = d.flags[k]
	for k in d.get("inventory", {}):
		inventory[StringName(k)] = int(d.inventory[k])
	play_time = float(d.get("play_time", 0.0))


func reset() -> void:
	flags.clear()
	inventory.clear()
	play_time = 0.0
