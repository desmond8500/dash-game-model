extends Node
## Gestion du son : musique avec fondu enchaîné, effets sonores
## (pool de lecteurs) et sons d'interface automatiques sur les boutons.
## Les sons sont désignés par une clé : Audio.register(&"cle", "res://...").

const SFX_VOICES := 8
const MUSIC_FADE := 0.8

var _sounds: Dictionary = {
	&"ui_move": "res://core/audio/ui_move.wav",
	&"ui_confirm": "res://core/audio/ui_confirm.wav",
	&"ui_back": "res://core/audio/ui_back.wav",
	&"dialogue_blip": "res://core/audio/dialogue_blip.wav",
}
var _cache: Dictionary = {}
var _sfx: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _music_key: StringName
## Les sons de focus sont coupés jusqu'à cet instant (focus automatique d'une page).
var _ui_quiet_until := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in SFX_VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_sfx.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = &"Music"
	add_child(_music)
	get_tree().node_added.connect(_on_node_added)


func register(key: StringName, path: String) -> void:
	_sounds[key] = path
	_cache.erase(key)


func play_sfx(key: StringName, pitch_variation: float = 0.0) -> void:
	var stream := _get(key)
	if stream == null:
		return
	var player: AudioStreamPlayer = _sfx[0]
	for p in _sfx:
		if not p.playing:
			player = p
			break
	player.stream = stream
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	player.play()


func play_music(key: StringName) -> void:
	if key == _music_key and _music.playing:
		return
	_music_key = key
	var stream := _get(key)
	if stream == null:
		return
	if "loop" in stream:
		stream.loop = true
	var t := create_tween()
	if _music.playing:
		t.tween_property(_music, "volume_db", -40.0, MUSIC_FADE * 0.5)
	t.tween_callback(func():
		_music.stream = stream
		_music.volume_db = -40.0
		_music.play())
	t.tween_property(_music, "volume_db", 0.0, MUSIC_FADE * 0.5)


func stop_music() -> void:
	_music_key = &""
	var t := create_tween()
	t.tween_property(_music, "volume_db", -40.0, MUSIC_FADE * 0.5)
	t.tween_callback(_music.stop)


## Appelé par Page lors du focus automatique pour éviter un bip parasite.
func quiet_ui(ms: int = 200) -> void:
	_ui_quiet_until = Time.get_ticks_msec() + ms


func _get(key: StringName) -> AudioStream:
	if not _cache.has(key):
		if not _sounds.has(key):
			push_warning("Son inconnu : %s" % key)
			return null
		_cache[key] = load(_sounds[key])
	return _cache[key]


func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.has_meta(&"no_ui_sound"):
		node.pressed.connect(func(): play_sfx(&"ui_confirm"))
		node.focus_entered.connect(func():
			if Time.get_ticks_msec() >= _ui_quiet_until and InputManager.current_device != InputManager.Device.TOUCH:
				play_sfx(&"ui_move"))
	elif node is Range and node is not ScrollBar:
		node.focus_entered.connect(func():
			if Time.get_ticks_msec() >= _ui_quiet_until:
				play_sfx(&"ui_move"))
