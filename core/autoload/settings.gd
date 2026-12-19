extends Node
## Options du joueur, sauvegardées dans user://settings.cfg.

const PATH := "user://settings.cfg"

var music_volume: float = 0.8
var sfx_volume: float = 0.8
var fullscreen: bool = false
var auto_update: bool = true
## Inclure les builds de test (vX.Y.Z-build.N) dans les mises à jour.
var update_prereleases: bool = true


func _ready() -> void:
	load_settings()
	apply()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	music_volume = cfg.get_value("audio", "music", music_volume)
	sfx_volume = cfg.get_value("audio", "sfx", sfx_volume)
	fullscreen = cfg.get_value("video", "fullscreen", fullscreen)
	auto_update = cfg.get_value("update", "auto", auto_update)
	update_prereleases = cfg.get_value("update", "prereleases", update_prereleases)


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("update", "auto", auto_update)
	cfg.set_value("update", "prereleases", update_prereleases)
	cfg.save(PATH)


func apply() -> void:
	_set_bus("Music", music_volume)
	_set_bus("SFX", sfx_volume)
	if not OS.has_feature("mobile"):
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		DisplayServer.window_set_mode(mode)


func _set_bus(bus_name: String, volume: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(volume, 0.0001)))
		AudioServer.set_bus_mute(idx, volume <= 0.001)
