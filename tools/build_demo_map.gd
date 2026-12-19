extends SceneTree
## Génère le TileSet et la carte de démonstration à partir d'un plan texte.
## Lancer : godot --headless -s res://tools/build_demo_map.gd
## Ensuite, la carte reste éditable normalement dans l'éditeur Godot.

const TILE_SIZE := Vector2i(64, 32)
const ATLAS := "res://games/demo/art/tiles.png"
const TILESET_OUT := "res://games/demo/demo_tileset.tres"
const MAP_OUT := "res://games/demo/demo_map.tscn"
const CHEST := "res://games/demo/chest.tscn"
const SAGE := "res://games/demo/sage.tscn"

const GRASS := Vector2i(0, 0)
const PATH := Vector2i(1, 0)
const WATER := Vector2i(2, 0)
const WALL := Vector2i(3, 0)

## Légende : . herbe, = chemin, ~ eau, # mur, C coffre (sur herbe), N PNJ sage, P départ joueur.
const LAYOUT := [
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
	"#..........#...C.#",
	"##################",
]


func _init() -> void:
	var tileset := _build_tileset()
	ResourceSaver.save(tileset, TILESET_OUT)
	tileset = load(TILESET_OUT)
	var map := _build_map(tileset)
	var packed := PackedScene.new()
	packed.pack(map)
	var err := ResourceSaver.save(packed, MAP_OUT)
	print("Carte générée : ", MAP_OUT, " (", error_string(err), ")")
	quit()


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
	for c in [GRASS, PATH, WATER]:
		src.create_tile(c)
	src.create_tile(WALL, Vector2i(1, 2))
	# Eau : bloquante.
	var water := src.get_tile_data(WATER, 0)
	water.add_collision_polygon(0)
	water.set_collision_polygon_points(0, 0, _diamond(64, 32))
	# Mur : bloc haut de 64 px, base alignée sur la case.
	var wall := src.get_tile_data(WALL, 0)
	wall.texture_origin = Vector2i(0, 16)
	wall.add_collision_polygon(0)
	wall.set_collision_polygon_points(0, 0, _diamond(64, 32))
	return ts


func _own(node: Node, owner_node: Node) -> void:
	node.owner = owner_node


func _build_map(ts: TileSet) -> Node2D:
	var root := Node2D.new()
	root.name = "DemoMap"
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = ts
	root.add_child(ground)
	_own(ground, root)
	var world := Node2D.new()
	world.name = "World"
	world.y_sort_enabled = true
	root.add_child(world)
	_own(world, root)
	var walls := TileMapLayer.new()
	walls.name = "Walls"
	walls.tile_set = ts
	walls.y_sort_enabled = true
	world.add_child(walls)
	_own(walls, root)
	var chest_scene: PackedScene = load(CHEST)
	var n := 0
	for y in LAYOUT.size():
		var row: String = LAYOUT[y]
		for x in row.length():
			var cell := Vector2i(x, y)
			var ch := row[x]
			match ch:
				"=":
					ground.set_cell(cell, 0, PATH)
				"~":
					ground.set_cell(cell, 0, WATER)
				_:
					ground.set_cell(cell, 0, GRASS)
			if ch == "#":
				walls.set_cell(cell, 0, WALL)
			elif ch == "C":
				n += 1
				var chest := chest_scene.instantiate()
				chest.name = "Chest%d" % n
				chest.position = ground.map_to_local(cell)
				world.add_child(chest)
				_own(chest, root)
			elif ch == "N":
				var npc: Node2D = load(SAGE).instantiate()
				npc.position = ground.map_to_local(cell)
				world.add_child(npc)
				_own(npc, root)
			elif ch == "P":
				var start := Marker2D.new()
				start.name = "PlayerStart"
				start.position = ground.map_to_local(cell)
				root.add_child(start)
				_own(start, root)
	return root
