extends Node2D
class_name MapManager

## Gestion des 4 etages (maps) du hub :
## - visibilite de la map courante, desactivation des collisions des autres
## - teleports libres entre etages via les obelisques
## - (les Tours de Cristal ont ete retires : navigation obelisques uniquement)

const MAP_COUNT := 4
const MAP_SIZE := Vector2(1376.0, 768.0)
const MAP1_SIZE := Vector2(1280.0, 720.0)

const MAP_TITLES := [
	"Village d'Aurore",
	"Quartier Royal",
	"Marché du Crépuscule",
	"Cité des Échanges",
]

## Batiments des maps 2 a 4 gérés par le dispatcher Buildings.
const BATIMENTS := [
	"Bibliotheque", "Banque Royale", "Statue de Divinite",
	"Marche Noir", "Autel d'Invocation", "Etage Oublie", "Classement",
	"Academie des Tacticiens", "Tour des Defis", "Comptoir des Recyclages", "Bourse des Echanges",
	"Donjon de Progression", "Donjon Astral", "Tour Infinie", "Forge Amélioration", "Tour Centrale", "Bureau des Aventures",
]

const MAP_SUBTITLES := [
	"Le village de départ, protégé par l'Obélisque.",
	"La Grande Bibliothèque, la Banque Royale et la Statue de Divinité.",
	"Le Marché Noir, l'Autel d'Invocation et l'Étage Oublié.",
	"L'Académie des Tacticiens, la Tour des Défis, le Comptoir et la Bourse.",
]

var current_map: int = 1
var highest_map: int = 1

var _map_nodes: Array[Node] = []
var _player: CharacterBody2D = null
var _camera: Camera2D = null
var _layer: CanvasLayer = null
var _tp_panel: Panel = null
var _cr_panel: Panel = null
var _cr_text: Label = null
var _cr_voyage: Button = null
var _tp_map_buttons: Array[Button] = []


func _ready() -> void:
	for child in get_children():
		if child is Node2D and child.name.begins_with("Map"):
			_map_nodes.append(child)
	_player = get_node_or_null("../Player") as CharacterBody2D
	if _player != null:
		_camera = _player.get_node_or_null("Camera2D") as Camera2D
	_build_panels()
	_apply_visibility()
	_update_camera()


## Appelle par Game quand un lieu est selectionne.
## Retourne true si le lieu est un teleport (obelisque ou cristal).
func handle_location(location_name: String) -> bool:
	if location_name == "Obelisk":
		open_teleport()
		return true
	if location_name == "Tour de cristal" or location_name == "CrystalTower":
		open_crystal()
		return true
	if BATIMENTS.has(location_name):
		Buildings.open(location_name)
		return true
	return false


func teleport(map_id: int) -> void:
	if map_id < 1 or map_id > MAP_COUNT:
		return
	current_map = map_id
	highest_map = maxi(highest_map, map_id)
	var ProfileScript := preload("res://scripts/profile.gd")
	ProfileScript.set_etage_atteint(highest_map)
	_apply_visibility()
	if _player != null:
		_player.position = _spawn_for(map_id)
		_player.velocity = Vector2.ZERO
	_update_camera()
	close_panels()


func open_teleport() -> void:
	_refresh_teleport_buttons()
	_tp_panel.visible = true


func open_crystal() -> void:
	if current_map >= MAP_COUNT:
		_cr_text.text = "Le cristal vibre a pleine puissance. Vous avez parcouru tous les etages du hub."
		_cr_voyage.visible = false
	else:
		_cr_text.text = "Le cristal resonne doucement. L'etage %d vous appelle depuis l'autre cote." % (current_map + 1)
		_cr_voyage.visible = true
		_cr_voyage.text = "Voyager vers l'etage %d" % (current_map + 1)
	_cr_panel.visible = true


func close_panels() -> void:
	if _tp_panel != null:
		_tp_panel.visible = false
	if _cr_panel != null:
		_cr_panel.visible = false


func any_panel_visible() -> bool:
	return (_tp_panel != null and _tp_panel.visible) or (_cr_panel != null and _cr_panel.visible)


func _spawn_for(map_id: int) -> Vector2:
	match map_id:
		2: return Vector2(227.0, 620.0)
		3: return Vector2(729.0, 300.0)
		4: return Vector2(709.0, 340.0)
		_: return Vector2(640.0, 560.0)


func _apply_visibility() -> void:
	for i in range(_map_nodes.size()):
		var is_current: bool = (i + 1 == current_map)
		_map_nodes[i].visible = is_current
		_set_walls_disabled(i + 1, not is_current)


func _set_walls_disabled(map_id: int, disabled: bool) -> void:
	if map_id < 1 or map_id > _map_nodes.size():
		return
	var walls: Node = _map_nodes[map_id - 1].get_node_or_null("Walls")
	if walls == null:
		return
	for shape_node in walls.get_children():
		var shape := shape_node as CollisionShape2D
		if shape != null:
			shape.disabled = disabled


func _update_camera() -> void:
	if _camera == null:
		return
	var size: Vector2 = MAP1_SIZE if current_map == 1 else MAP_SIZE
	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = int(size.x)
	_camera.limit_bottom = int(size.y)


func _build_panels() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "MapUIRoot"
	add_child(_layer)

	# --- Panel Obelisque : teleportation libre entre les etages ---
	_tp_panel = _build_panel("Obélisque de Téléportation", 400.0, 430.0)
	var tp_box := _tp_panel.get_node("VBox") as VBoxContainer
	tp_box.add_child(_build_label("Choisissez l'étage à rejoindre :", 16))
	for map_id in range(1, MAP_COUNT + 1):
		var btn := _make_map_button(map_id)
		tp_box.add_child(btn)
		_tp_map_buttons.append(btn)
	tp_box.add_child(_make_close_button())
	_layer.add_child(_tp_panel)

	# --- Panel Tour de Cristal : progression 1 -> 2 -> 3 -> 4 ---
	_cr_panel = _build_panel("Tour de Cristal", 420.0, 300.0)
	var cr_box := _cr_panel.get_node("VBox") as VBoxContainer
	_cr_text = _build_label("", 16)
	cr_box.add_child(_cr_text)
	_cr_voyage = Button.new()
	_cr_voyage.custom_minimum_size = Vector2(340.0, 44.0)
	_cr_voyage.pressed.connect(_on_crystal_voyage)
	cr_box.add_child(_cr_voyage)
	cr_box.add_child(_make_close_button())
	_layer.add_child(_cr_panel)

	_tp_panel.visible = false
	_cr_panel.visible = false


func _make_map_button(map_id: int) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(340.0, 42.0)
	btn.pressed.connect(_on_teleport_map.bind(map_id))
	return btn


func _make_close_button() -> Button:
	var btn := Button.new()
	btn.text = "Fermer"
	btn.custom_minimum_size = Vector2(180.0, 38.0)
	btn.pressed.connect(close_panels)
	return btn


func _on_teleport_map(map_id: int) -> void:
	teleport(map_id)


func _on_crystal_voyage() -> void:
	if current_map < MAP_COUNT:
		teleport(current_map + 1)


func _refresh_teleport_buttons() -> void:
	for map_id in range(1, MAP_COUNT + 1):
		var idx := map_id - 1
		if idx >= _tp_map_buttons.size():
			continue
		var btn: Button = _tp_map_buttons[idx]
		var suffix := ""
		if map_id == current_map:
			suffix = "  (actuel)"
		btn.text = "Étage %d - %s%s" % [map_id, MAP_TITLES[idx], suffix]
		btn.disabled = (map_id == current_map)


func _build_panel(title_text: String, width: float, height: float) -> Panel:
	var panel := Panel.new()
	panel.name = "Panel"
	panel.custom_minimum_size = Vector2(width, height)
	panel.size = Vector2(width, height)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-width / 2.0, -height / 2.0)
	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("margin_left", 24)
	vbox.add_theme_constant_override("margin_right", 24)
	vbox.add_theme_constant_override("margin_top", 18)
	vbox.add_theme_constant_override("margin_bottom", 18)
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	var title := _build_label(title_text, 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	return panel


func _build_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.add_theme_font_size_override("font_size", font_size)
	return label
