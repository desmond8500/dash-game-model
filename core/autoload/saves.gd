extends Node
## Sauvegardes : emplacements JSON dans user://saves/slot_<n>.json.
## Contenu : état de la partie (GameState) + position dans le monde (GameWorld).

const DIR := "user://saves"
const SLOTS := 3
const FORMAT := 1

signal saved(slot: int)


func path(slot: int) -> String:
	return DIR.path_join("slot_%d.json" % slot)


func exists(slot: int) -> bool:
	return FileAccess.file_exists(path(slot))


func has_any() -> bool:
	return latest_slot() > 0


## Emplacement le plus récent (0 si aucun).
func latest_slot() -> int:
	var best := 0
	var best_time := -1
	for s in range(1, SLOTS + 1):
		var info := read(s)
		if not info.is_empty() and int(info.get("saved_at", 0)) > best_time:
			best_time = int(info.saved_at)
			best = s
	return best


func read(slot: int) -> Dictionary:
	if not exists(slot):
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path(slot)))
	return data if typeof(data) == TYPE_DICTIONARY else {}


## Sauvegarde la partie en cours (la page de jeu doit être ouverte).
func save(slot: int) -> bool:
	var world := get_tree().get_first_node_in_group(&"game_world")
	if world == null:
		push_warning("Aucune partie en cours à sauvegarder")
		return false
	DirAccess.make_dir_recursive_absolute(DIR)
	var data := {
		"format": FORMAT,
		"game_version": ProjectSettings.get_setting("application/config/version"),
		"saved_at": int(Time.get_unix_time_from_system()),
		"world": world.save_data(),
		"state": GameState.to_dict(),
	}
	var f := FileAccess.open(path(slot), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	saved.emit(slot)
	return true


## Charge un emplacement et ouvre le jeu à l'endroit sauvegardé.
func load_slot(slot: int) -> bool:
	var data := read(slot)
	if data.is_empty():
		return false
	GameState.from_dict(data.get("state", {}))
	var world: Dictionary = data.get("world", {})
	SceneManager.goto(Pages.GAME, {
		"map": StringName(world.get("map", "")),
		"position": world.get("position"),
		"facing": world.get("facing", "s"),
	}, false)
	return true


func delete(slot: int) -> void:
	if exists(slot):
		DirAccess.remove_absolute(path(slot))


## Résumé lisible : "Île · 12 min · 19/12/2026 23:10".
func describe(slot: int) -> String:
	var d := read(slot)
	if d.is_empty():
		return "Vide"
	var t := Time.get_datetime_dict_from_unix_time(int(d.get("saved_at", 0)) + _tz_offset())
	var minutes := int(float(d.get("state", {}).get("play_time", 0)) / 60.0)
	return "%s · %d min · %02d/%02d/%d %02d:%02d" % [
		d.get("world", {}).get("map_name", "?"), minutes, t.day, t.month, t.year, t.hour, t.minute]


func _tz_offset() -> int:
	return int(Time.get_time_zone_from_system().get("bias", 0)) * 60
