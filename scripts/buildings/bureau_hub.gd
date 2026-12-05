extends Panel
class_name BureauHub

## Portique du Bureau des Aventures (écran dual village/bureau).
## Affiche la carte campagne avec 6 hotspots cliquables :
## - Bureau des Aventures, Forteresse Céleste, Donjons de Progression,
##   Donjon Astral, Tour Infinie, Arène du Chaos.

const LARGEUR_CAMPAGNE := 940.0
const HAUTEUR_BUREAU := 768.0
const LARGEUR_SOURCE_BUREAU := 1376.0

const BOUTONS := [
	{"sigle": "BUREAU", "label": "Bureau des Aventures"},
	{"sigle": "FORGE", "label": "Forge Céleste"},
	{"sigle": "PROGRESSION", "label": "Donjons de Progression"},
	{"sigle": "ASTRAL", "label": "Donjon Astral"},
	{"sigle": "TOUR", "label": "Tour Infinie"},
	{"sigle": "ARENE", "label": "Arène du Chaos"},
	{"sigle": "CAMPAGNE", "label": "Campagne"},
]

var _built: bool = false
var _carte_tex: TextureRect
var _hotspots := []
var _feedback: Label

# Coordonnées des hotspots en espace source (1376×768, y vers le bas)
const COORDS_HOTSPOTS: Dictionary = {
	"BUREAU": {"x": 520, "y": 920, "w": 400, "h": 245},
	"FORGE": {"x": 130, "y": 520, "w": 200, "h": 100},
	"PROGRESSION": {"x": 610, "y": 850, "w": 200, "h": 150},
	"ASTRAL": {"x": 930, "y": 1320, "w": 200, "h": 150},
	"TOUR": {"x": 100, "y": 330, "w": 200, "h": 150},
	"ARENE": {"x": 384, "y": 518, "w": 150, "h": 120},
	"CAMPAGNE": {"x": 640, "y": 400, "w": 300, "h": 300},
}

func _ready() -> void:
	_feedback = Label.new()
	_feedback.horizontal_alignment = 1  # HORIZONTAL_ALIGNMENT.CENTER = 1
	_feedback.anchor_top = 1.0
	_feedback.offset_top = -20.0
	_feedback.offset_left = 0.0
	_feedback.offset_right = 0.0
	_feedback.size = Vector2(LARGEUR_CAMPAGNE, 40.0)
	add_child(_feedback)

	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -LARGEUR_CAMPAGNE / 2.0
	offset_top = -HAUTEUR_BUREAU / 2.0
	offset_right = LARGEUR_CAMPAGNE / 2.0
	offset_bottom = HAUTEUR_BUREAU / 2.0
	_ensure_built()
	_visible(false)

func _ensure_built() -> void:
	if _built:
		return
	_built = true
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.09, 0.15, 0.98)
	bg.border_color = Color(0.29, 0.29, 0.42, 1.0)
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(4)
	add_theme_stylebox_override("panel", bg)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18.0
	root.offset_top = 14.0
	root.offset_right = -18.0
	root.offset_bottom = -14.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	root.add_child(header)
	header.add_child(_label("Bureau des Aventures", 20, Color(1.0, 0.84, 0.38, 1.0), 1))

	var contenu := HBoxContainer.new()
	contenu.add_theme_constant_override("separation", 12)
	root.add_child(contenu)

	# Zone de hotspots
	var hotspot_area := HBoxContainer.new()
	hotspot_area.add_theme_constant_override("separation", 6)
	contenu.add_child(hotspot_area)

	# Légende des hotspots
	var legende := HBoxContainer.new()
	legende.add_theme_constant_override("separation", 6)
	for info in BOUTONS:
		var lbl := _label(info["label"], 12, Color(0.84, 0.82, 0.89, 1.0), 1)
		legende.add_child(lbl)
	contenu.add_child(legende)

	# Création des hotspots
	for info in BOUTONS:
		var hotspot := Button.new()
		hotspot.focus_mode = Control.FOCUS_NONE
		var coords := COORDS_HOTSPOTS[info["sigle"]]
		# Transformation source -> affichage (y inversé)
		var x_aff: float = coords["x"] * LARGEUR_SOURCE_BUREAU / LARGEUR_CAMPAGNE
		var y_aff: float = (LARGEUR_CAMPAGNE - coords["y"]) * LARGEUR_SOURCE_BUREAU / LARGEUR_CAMPAGNE
		var w_aff: float = coords["w"] * LARGEUR_SOURCE_BUREAU / LARGEUR_CAMPAGNE
		var h_aff: float = coords["h"] * LARGEUR_SOURCE_BUREAU / LARGEUR_CAMPAGNE
		hotspot.custom_minimum_size = Vector2(w_aff, h_aff)
		hotspot.set_position(Vector2(x_aff, y_aff))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1.0, 1.0, 0.0, 0.15)
		sb.border_color = Color(1.0, 0.84, 0.0, 0.5)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(0)
		hotspot.add_theme_stylebox_override("normal", sb)

		var lbl := _label(info["label"], 12, Color(0.84, 0.82, 0.89, 1.0), 1)  # CENTER=1
		lbl.set_position(Vector2(0, h_aff - 20))

		var indice := _hotspots.size()
		hotspot.pressed.connect(_on_hotspot_pressed.bind(info["sigle"], indice))
		_hotspots.append({"button": hotspot, "label": lbl, "sigle": info["sigle"]})

	# Bouton Retour
	var retour := _button("Retour", Vector2(120, 44), true)
	retour.pressed.connect(_on_retour)
	root.add_child(retour)

func _on_hotspot_pressed(sigle: String, indice: int) -> void:
	if sigle == "CAMPAGNE":
		_ouvrir_campagne()
	else:
		_feedback.text = "Zone " + sigle + " sélectionnée (index " + str(indice) + ")"

func _ouvrir_campagne() -> void:
	# Ouvre la carte de campagne en utilisant mission.gd _open_campagne
	# On signale que la campagne est ouverte
	_feedback.text = "Carte Campagne -ouverte bientôt."
	_feedback.color = Color(1.0, 0.84, 0.38, 1.0)
	# Note: la vraie ouverture de map_campagne.png se fait via mission._open_campagne()
	# Mais bureau_hub ne peut pas accéder directement aux nodes de mission
	# Donc on affiche un message feedback

func _on_retour() -> void:
	queue_free()

func _label(texte: String, taille: int, couleur: Color, align: int) -> Label:
	var l := Label.new()
	l.text = texte
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	return l

func _boite(fond: Color, bordure: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fond
	sb.border_color = bordure
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	return sb
