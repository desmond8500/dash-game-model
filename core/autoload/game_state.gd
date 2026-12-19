extends Node
## État de la partie : drapeaux (flags) utilisés par les dialogues,
## les quêtes et plus tard la sauvegarde.

signal flag_changed(name: StringName, value: Variant)

var flags: Dictionary = {}


func get_flag(flag: StringName, default: Variant = false) -> Variant:
	return flags.get(flag, default)


func set_flag(flag: StringName, value: Variant = true) -> void:
	flags[flag] = value
	flag_changed.emit(flag, value)


## Évalue une condition texte : "flag", "!flag", "flag == valeur",
## "flag >= 3"... Plusieurs conditions séparées par " and ".
func check(condition: String) -> bool:
	condition = condition.strip_edges()
	if condition.is_empty():
		return true
	for part in condition.split(" and "):
		if not _check_one(part.strip_edges()):
			return false
	return true


func _check_one(c: String) -> bool:
	if c.begins_with("!"):
		return not bool(get_flag(StringName(c.substr(1).strip_edges())))
	for op in [">=", "<=", "==", "!=", ">", "<"]:
		var i := c.find(op)
		if i > 0:
			var value: Variant = get_flag(StringName(c.substr(0, i).strip_edges()), 0)
			var raw := c.substr(i + op.length()).strip_edges()
			var other: Variant = str_to_var(raw) if raw.is_valid_float() or raw in ["true", "false"] else raw
			match op:
				">=": return value >= other
				"<=": return value <= other
				"==": return value == other
				"!=": return value != other
				">": return value > other
				"<": return value < other
	return bool(get_flag(StringName(c)))


func reset() -> void:
	flags.clear()
