class_name CharacterSheet
extends RefCounted
## Construit les animations 8 directions à partir d'une planche de sprites :
## 8 lignes (DIRECTIONS), colonnes = images de repos puis de marche.

const DIRECTIONS := ["s", "se", "e", "ne", "n", "nw", "w", "sw"]


static func build(sheet: Texture2D, frame_size: Vector2i, idle_frames: int, walk_frames: int,
		idle_fps: float = 2.0, walk_fps: float = 8.0) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for row in DIRECTIONS.size():
		var dir: String = DIRECTIONS[row]
		_add(frames, "idle_" + dir, sheet, frame_size, row, 0, idle_frames, idle_fps)
		if walk_frames > 0:
			_add(frames, "walk_" + dir, sheet, frame_size, row, idle_frames, walk_frames, walk_fps)
	return frames


## Convertit un vecteur en l'une des 8 directions ("s", "se"...).
static func direction_name(v: Vector2) -> String:
	# Angle mesuré depuis le sud (0) en tournant vers l'est (sens de DIRECTIONS).
	var a := fposmod(PI / 2.0 - v.angle(), TAU)
	return DIRECTIONS[int(round(a / (TAU / 8.0))) % 8]


static func _add(frames: SpriteFrames, anim: String, sheet: Texture2D, frame_size: Vector2i,
		row: int, first_col: int, count: int, fps: float) -> void:
	frames.add_animation(anim)
	frames.set_animation_speed(anim, fps)
	frames.set_animation_loop(anim, true)
	for i in count:
		var tex := AtlasTexture.new()
		tex.atlas = sheet
		tex.region = Rect2(Vector2((first_col + i) * frame_size.x, row * frame_size.y), frame_size)
		frames.add_frame(anim, tex)
