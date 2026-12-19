extends Node
## Dialogues : chargés depuis des fichiers JSON et affichés dans la
## page « dialogue ». Usage : await Dialogues.start(&"sage")
##
## Format (games/<jeu>/dialogues/<id>.json) :
## {
##   "entry": [ {"if": "met_sage", "node": "again"}, {"node": "intro"} ],
##   "nodes": {
##     "intro": {
##       "speaker": "Sage", "text": "Bonjour ! {flag} est remplacé par sa valeur.",
##       "set": {"met_sage": true},          (optionnel)
##       "give": {"potion": 1}, "take": {...} (optionnel, objets)
##       "next": "suite",                    (optionnel, sinon fin)
##       "choices": [ {"text": "Qui êtes-vous ?", "next": "qui", "if": "..."} ]
##     }
##   }
## }

signal started(id: StringName)
signal finished(id: StringName)

## Dossier où chercher <id>.json (modifiable par chaque jeu dans setup.gd).
var directory: String = "res://games/demo/dialogues/"
var active: bool = false

var _cache: Dictionary = {}


func load_dialogue(id: StringName) -> Dictionary:
	if _cache.has(id):
		return _cache[id]
	var path := directory.path_join("%s.json" % id)
	var text := FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY or not data.has("nodes"):
		push_error("Dialogue invalide ou introuvable : %s" % path)
		return {}
	_cache[id] = data
	return data


## Nœud de départ selon les conditions de "entry" (ou "start").
func entry_node(data: Dictionary) -> String:
	for e in data.get("entry", []):
		if GameState.check(e.get("if", "")):
			return e.get("node", "")
	return data.get("start", "start")


## Choix visibles d'un nœud (conditions "if" évaluées).
func visible_choices(node: Dictionary) -> Array:
	return node.get("choices", []).filter(func(c): return GameState.check(c.get("if", "")))


## Remplace les {flag} du texte par la valeur du drapeau correspondant.
func format_text(text: String) -> String:
	var re := RegEx.create_from_string("\\{(\\w+)\\}")
	for m in re.search_all(text):
		text = text.replace(m.get_string(0), str(GameState.get_flag(StringName(m.get_string(1)), 0)))
	return text


## Applique les effets d'un nœud ou d'un choix :
## "set" (drapeaux), "give" et "take" (objets : {"id": quantité}).
func apply_effects(item: Dictionary) -> void:
	var effects: Dictionary = item.get("set", {})
	for k in effects:
		GameState.set_flag(StringName(k), effects[k])
	var give: Dictionary = item.get("give", {})
	for k in give:
		GameState.add_item(StringName(k), int(give[k]))
	var take: Dictionary = item.get("take", {})
	for k in take:
		GameState.remove_item(StringName(k), int(take[k]))


## Ouvre le dialogue et attend sa fin.
func start(id: StringName) -> void:
	if active:
		return
	var data := load_dialogue(id)
	if data.is_empty():
		return
	active = true
	started.emit(id)
	var page := SceneManager.push_overlay(Pages.DIALOGUE, {"id": id, "data": data})
	await page.closed
	active = false
	finished.emit(id)
