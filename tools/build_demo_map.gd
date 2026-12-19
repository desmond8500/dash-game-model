extends Node
## Génère le TileSet et les cartes de démonstration à partir de plans texte.
## Lancer : godot --headless res://tools/build_demo_map.tscn
## (lancé comme scène pour que les autoloads existent et que les scripts compilent)
## Les cartes générées restent ensuite éditables dans l'éditeur Godot
## (attention : relancer le script écrase les modifications manuelles).

const TILE_SIZE := Vector2i(64, 32)
const ATLAS := "res://games/demo/art/tiles.png"
const TILESET_OUT := "res://games/demo/demo_tileset.tres"
const CHEST := "res://games/demo/chest.tscn"
const SAGE := "res://games/demo/sage.tscn"
const WARP := "res://core/actors/warp.tscn"

const GRASS := Vector2i(0, 0)
const PATH := Vector2i(1, 0)
const WATER := Vector2i(2, 0)
const WALL := Vector2i(3, 0)
const CAVE := Vector2i(4, 0)
const DOOR := Vector2i(5, 0)

## Légende commune : . sol, = chemin, ~ eau, # mur, C coffre, N PNJ sage,
## P départ ("start"), chiffres = passages (warps), lettres minuscules = points d'arrivée.
const MAPS := {
	"island": {
		"out": "res://games/demo/maps/island.tscn",
		"name": "Île",
		"floor": GRASS,
		"music": "music_game",
		"chests": ["potion", "coin:5", "key"],
		"warps": {"1": ["cave", "from_island"]},
		"spawns": {"P": "start", "a": "from_cave"},
		"layout": [
			"##################",
			"#...N~~~.........#",
			"#.P..~~~...#.....#",
			"#.====~=====#..C.#",
			"#...#.~~~..=.....#",
			"#...#......=..#..#",
			"#...####...=.....#",
			"#..........====..#",
			"#.C...~~.......=.#",
			"#.....~~...#...=.#",
			"#..........#..a1C#",
			"##################",
		],
	},
	"cave": {
		"out": "res://games/demo/maps/cave.tscn",
		"name": "Grotte",
		"floor": CAVE,
		"music": "music_menu",
		"darkness": Color(0.55, 0.55, 0.72),
		"chests": ["gem"],
		"warps": {"1": ["island", "from_cave"]},
		"spawns": {"a": "from_island"},
		"layout": [
			"##########",
			"#1a......#",
			"#..##....#",
			"#..#..~..#",
			"#.....~..#",
			"#.##.....#",
			"#......C.#",
			"##########",
		],
	},
}


func _ready() -> void:
	var tileset := _build_tileset()
	ResourceSaver.save(tileset, TILESET_OUT)
	tileset = load(TILESET_OUT)
	DirAccess.make_dir_recursive_absolute("res://games/demo/maps")
	for id in MAPS:
		var def: Dictionary = MAPS[id]
		var packed := PackedScene.new()
		packed.pack(_build_map(id, def, tileset))
		var err := ResourceSaver.save(packed, def.out)
		print("Carte générée : ", def.out, " (", error_string(err), ")")
	get_tree().quit()


func _diamond(w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, -h / 2), Vector2(w / 2, 0), Vector2(0, h / 2), Vector2(-w / 2, 0)])


func _build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	ts.tile_size = TILE_SIZE
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	var src := TileSetAtlasSource.new()
	src.texture = load(ATLAS)
	src.texture_region_size = TILE_SIZE
	ts.add_source(src, 0)
	for c in [GRASS, PATH, WATER, CAVE, DOOR]:
		src.create_tile(c)
	src.create_tile(WALL, Vector2i(1, 2))
	var water := src.get_tile_data(WATER, 0)
	water.add_collision_polygon(0)
	water.set_collision_polygon_points(0, 0, _diamond(64, 32))
	var wall := src.get_tile_data(WALL, 0)
	wall.texture_origin = Vector2i(0, 16)
	wall.add_collision_polygon(0)
	wall.set_collision_polygon_points(0, 0, _diamond(64, 32))
	return ts


func _add(parent: Node, node: Node, root: Node) -> void:
	parent.add_child(node)
	node.owner = root


func _build_map(id: String, def: Dictionary, ts: TileSet) -> Node2D:
	var root := Node2D.new()
	root.name = id.capitalize().replace(" ", "")
	root.set_meta(&"music", StringName(def.get("music", "")))
	root.set_meta(&"display_name", def.get("name", id))
	if def.has("darkness"):
		var cm := CanvasModulate.new()
		cm.name = "Darkness"
		cm.color = def.darkness
		_add(root, cm, root)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = ts
	_add(root, ground, root)
	var world := Node2D.new()
	world.name = "World"
	world.y_sort_enabled = true
	_add(root, world, root)
	var walls := TileMapLayer.new()
	walls.name = "Walls"
	walls.tile_set = ts
	walls.y_sort_enabled = true
	_add(world, walls, root)
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	_add(root, spawns, root)
	var chest_items: Array = def.get("chests", [])
	var n_chest := 0
	var n_warp := 0
	var layout: Array = def.layout
	for y in layout.size():
		var row: String = layout[y]
		for x in row.length():
			var cell := Vector2i(x, y)
			var ch := row[x]
			var pos := ground.map_to_local(cell)
			var floor_tile: Vector2i = def.floor
			if ch == "=":
				floor_tile = PATH
			elif ch == "~":
				floor_tile = WATER
			elif def.warps.has(ch):
				floor_tile = DOOR
			ground.set_cell(cell, 0, floor_tile)
			if ch == "#":
				walls.set_cell(cell, 0, WALL)
			elif ch == "C":
				var chest: Node2D = load(CHEST).instantiate()
				n_chest += 1
				chest.name = "Chest%d" % n_chest
				chest.position = pos
				if n_chest <= chest_items.size():
					var parts: PackedStringArray = String(chest_items[n_chest - 1]).split(":")
					chest.set(&"item_id", StringName(parts[0]))
					chest.set(&"item_count", int(parts[1]) if parts.size() > 1 else 1)
				_add(world, chest, root)
			elif ch == "N":
				var npc: Node2D = load(SAGE).instantiate()
				npc.position = pos
				_add(world, npc, root)
			elif def.warps.has(ch):
				var warp: Node2D = load(WARP).instantiate()
				n_warp += 1
				warp.name = "Warp%d" % n_warp
				warp.position = pos
				warp.set(&"target_map", StringName(def.warps[ch][0]))
				warp.set(&"target_spawn", StringName(def.warps[ch][1]))
				_add(root, warp, root)
			if def.spawns.has(ch):
				var m := Marker2D.new()
				m.name = def.spawns[ch]
				m.position = pos
				_add(spawns, m, root)
	return root
