extends RefCounted
class_name Buildings

## Dispatcher des bâtiments des maps 2 à 4.
## Ouvre paresseusement le panneau du bâtiment demandé dans une CanvasLayer
## flottante au-dessus du jeu, et ferme tout au besoin.

const SCRIPTS := {
	"Bibliotheque": "res://scripts/buildings/bibliotheque.gd",
	"Banque Royale": "res://scripts/buildings/banque.gd",
	"Statue de Divinite": "res://scripts/buildings/statue.gd",
	"Marche Noir": "res://scripts/buildings/marche_noir.gd",
	"Autel d'Invocation": "res://scripts/buildings/invocation.gd",
	"Etage Oublie": "res://scripts/buildings/etage_oublie.gd",
	"Classement": "res://scripts/buildings/classement.gd",
	"Academie des Tacticiens": "res://scripts/buildings/academie.gd",
	"Tour des Defis": "res://scripts/buildings/tour_defis.gd",
	"Comptoir des Recyclages": "res://scripts/buildings/comptoir.gd",
	"Bourse des Echanges": "res://scripts/buildings/bourse.gd",
	"Donjon de Progression": "res://scripts/buildings/donjon_progression.gd",
	"Donjon Astral": "res://scripts/buildings/donjon_astral.gd",
	"Tour Infinie": "res://scripts/buildings/tour_infinie.gd",
	"Forge Amélioration": "res://scripts/buildings/forge_amelioration.gd",
	"Tour Centrale": "res://scripts/buildings/tour_centrale.gd",
}

static var _tree: SceneTree = null
static var _layer: CanvasLayer = null
static var _panels: Dictionary = {}


## Appelle une fois depuis game.gd _ready() : garde une référence à l'arbre
## même si Engine.get_main_loop() n'est pas encore disponible.
static func init(tree: SceneTree) -> void:
	_tree = tree


static func open(key: String) -> void:
	if not SCRIPTS.has(key):
		push_warning("Buildings.open : bâtiment inconnu '" + key + "'")
		return
	close_all()
	_ensure_layer()
	if _layer == null:
		return
	var script: Script = load(SCRIPTS[key])
	if script == null:
		push_warning("Buildings.open : script introuvable pour '" + key + "'")
		return
	var panel: Panel = script.new()
	_layer.add_child(panel)
	_panels[key] = panel
	panel.open()


static func close_all() -> void:
	for key: String in _panels.keys():
		var panel: Panel = _panels[key]
		if is_instance_valid(panel):
			panel.queue_free()
	_panels.clear()


## Ouvre un panneau par-dessus les autres (sans fermer les précédents) :
## utilisé par le Codex ouvert depuis la Bibliothèque.
static func open_overlay(panel: Panel) -> void:
	if panel == null:
		return
	_ensure_layer()
	if _layer == null:
		return
	_layer.add_child(panel)
	_panels["overlay_" + str(_panels.size())] = panel
	if panel.has_method("open"):
		panel.open()


## ESC : renvoie true si un panneau a géré le retour d'un niveau.
## Ferme tout lorsqu'aucun panneau n'a géré.
static func handle_escape() -> bool:
	var keys: Array = _panels.keys()
	for i: int in range(keys.size() - 1, -1, -1):
		var panel: Panel = _panels[keys[i]]
		if is_instance_valid(panel) and panel.visible and panel.has_method("esc"):
			if panel.esc():
				return true
	close_all()
	return true


static func any_visible() -> bool:
	for key: String in _panels.keys():
		var panel: Panel = _panels[key]
		if is_instance_valid(panel) and panel.visible:
			return true
	return false


static func _ensure_layer() -> void:
	var tree: SceneTree = _tree
	if tree == null:
		tree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	if _layer != null and is_instance_valid(_layer):
		if _layer.get_parent() == null:
			tree.root.add_child(_layer)
		return
	_layer = CanvasLayer.new()
	_layer.name = "BuildingsLayer"
	tree.root.add_child(_layer)
