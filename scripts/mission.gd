extends Panel
class_name MissionUI

## Panneau Mission (maquettes) :
##  - Guide de l'Aventurier (barre latérale) : Voie de l'Aventurier, Tableau de bord de contenu, Mission.
##  - Mission : onglets journalières / hebdomadaires / répétables. Les journalières ont des paliers de points.
##  - Voie de l'Aventurier : niveaux 1 à 10, chacun avec 3 objectifs récompensés en or.
## Les quêtes progressent via register_event(), appelé par le jeu (groupe "mission_ui").

const SAVE_PATH := "user://missions.json"
const MAX_LEVEL := 10
const XP_PER_LEVEL := 100
const POINT_MILESTONES: Array = [20, 40, 60, 80, 100]
const MILESTONE_GOLD: Array = [50, 100, 150, 200, 300]
const SECTIONS: Array = ["pass", "dashboard", "mission"]
const SECTION_LABELS: Array = ["Voie de l'Aventurier", "Tableau de bord de contenu", "Mission"]
const MISSION_TABS: Array = ["daily", "weekly", "repeat"]
const MISSION_TAB_LABELS: Array = ["Missions journalières", "Missions hebdomadaires", "Missions répétables"]

const FRAME_COLOR := Color(0.35, 0.72, 1.0, 1.0)
const TITLE_COLOR := Color(1.0, 0.86, 0.35, 1.0)
const GOLD_TEXT := Color(1.0, 0.82, 0.25, 1.0)
const GREEN_TEXT := Color(0.35, 0.90, 0.45, 1.0)
const TEXT_COLOR := Color(0.92, 0.94, 1.0, 1.0)
const MUTED_TEXT := Color(0.62, 0.66, 0.78, 1.0)
const TAB_BORDER := Color(0.25, 0.38, 0.66, 1.0)
const BUY_BORDER := Color(0.95, 0.80, 0.20, 1.0)
const CARD_BORDER := Color(0.45, 0.75, 1.0, 1.0)

## Quêtes journalières : "pts" = points comptés pour les paliers ; reward_xp = XP de pass.
## event = action du jeu qui fait progresser la quête (register_event).
const DAILY_QUESTS: Array = [
	{"id": "d_recolte", "event": "harvest", "title": "Récolte matinale", "desc": "Réussissez 3 récoltes parfaites.", "target": 3, "reward_or": 80, "pts": 20, "reward_xp": 10},
	{"id": "d_chasse", "event": "kill", "title": "Chasse du jour", "desc": "Vainquez 10 monstres.", "target": 10, "reward_or": 100, "pts": 20, "reward_xp": 10},
	{"id": "d_tri", "event": "recycle", "title": "Tri sélectif", "desc": "Effectuez 1 recyclage d'équipement.", "target": 1, "reward_or": 70, "pts": 20, "reward_xp": 10},
	{"id": "d_veine", "event": "mine", "title": "Veine du jour", "desc": "Trouvez 3 pépites lors de la prospection.", "target": 3, "reward_or": 80, "pts": 20, "reward_xp": 10},
	{"id": "d_promenade", "event": "tower", "title": "Promenade dans la Tour", "desc": "Parcourez la Tour de cristal 5 fois.", "target": 5, "reward_or": 90, "pts": 20, "reward_xp": 10},
]

const WEEKLY_QUESTS: Array = [
	{"id": "w_lieux", "event": "location", "title": "Grand tour du village", "desc": "Visitez 15 lieux du village.", "target": 15, "reward_or": 400, "reward_xp": 60},
	{"id": "w_boutique", "event": "shop", "title": "Acheteur avisé", "desc": "Consultez 10 fois la boutique.", "target": 10, "reward_or": 300, "reward_xp": 50},
	{"id": "w_tour", "event": "tower", "title": "Gardien du cristal", "desc": "Visitez la tour de cristal 3 fois.", "target": 3, "reward_or": 500, "reward_xp": 80},
]

## Quêtes répétables : récompense à chaque fois que la cible est atteinte (pas de blocage).
const REPEAT_QUESTS: Array = [
	{"id": "r_visite", "event": "location", "title": "Visiteur assidu", "desc": "Visitez 5 lieux du village.", "target": 5, "reward_or": 40, "reward_xp": 5},
	{"id": "r_boutique", "event": "shop", "title": "Chineur", "desc": "Consultez 2 fois la boutique.", "target": 2, "reward_or": 60, "reward_xp": 5},
	{"id": "r_tour", "event": "tower", "title": "Pèlerin de cristal", "desc": "Visitez la tour de cristal.", "target": 1, "reward_or": 50, "reward_xp": 10},
]

## Entrées du tableau de bord de contenu (modes pas encore disponibles, sauf Campagne).
const DASHBOARD: Array = [
	{"title": "Arène", "desc": "Affrontez d'autres aventuriers."},
	{"title": "Étage Oublié", "desc": "Défis de l'étage oublié."},
	{"title": "Tour Infinie", "desc": "Affrontez la Tour Infinie."},
	{"title": "Donjon de progression", "desc": "Affrontez les donjons élémentaires."},
	{"title": "Bureau", "desc": "Accès au Bureau des Aventures"},
	{"title": "Tour des Défis", "desc": "Relevez les défis de la tour."},
	{"title": "Campagne", "desc": "Explorez la carte du monde."},
]

## Carte du monde affichée par la carte « Campagne » du tableau de bord.
const CARTE_CAMPAGNE_PATH := "res://assets/resources/Paysage/map campagne.png"

var _section: String = "mission"
var _mission_tab: String = "daily"
var _pass_view: int = 1
var _section_buttons: Array = []
var _tab_buttons: Array = []
var _tab_bar: HBoxContainer
var _header: HBoxContainer
var _list: VBoxContainer
var _feedback: Label
var _reset_label: Label
var _timer: Timer
var _carte_panel: Panel
var _carte_tex: TextureRect
var _built: bool = false

var _progress: Dictionary = {}
var _claimed: Dictionary = {}
var _milestones_claimed: Array = []
var _pass_claimed: Array = []
var _xp_total: int = 0
var _day: int = -1
var _week: int = -1


func _ready() -> void:
	_ensure_built()
	_render()


## Construit la UI une seule fois (add_child n'appelle pas _ready() de façon synchrone en headless).
func _ensure_built() -> void:
	if _built:
		return
	_built = true
	add_to_group("mission_ui")
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -540.0
	offset_top = -320.0
	offset_right = 540.0
	offset_bottom = 320.0
	_build_style()
	_build_layout()
	_load_save()
	_check_resets()
	_pass_view = clampi(_pass_level(), 1, MAX_LEVEL)
	_timer = Timer.new()
	_timer.wait_time = 1.0
	_timer.timeout.connect(_update_countdown)
	add_child(_timer)
	_timer.start()
	visible = false


func open() -> void:
	_ensure_built()
	_check_resets()
	visible = true
	_render()


func close() -> void:
	visible = false


## Appelé par le jeu : fait progresser les quêtes correspondant à l'événement.
func register_event(event_name: String, amount: int = 1) -> void:
	_check_resets()
	var stat_key: String = "stat_" + event_name
	_progress[stat_key] = int(_progress.get(stat_key, 0)) + amount
	for q: Dictionary in DAILY_QUESTS + WEEKLY_QUESTS + REPEAT_QUESTS:
		if str(q["event"]) != event_name:
			continue
		var id: String = str(q["id"])
		var target: int = int(q["target"])
		var current: int = int(_progress.get(id, 0))
		if current >= target:
			continue
		var new_value: int = mini(current + amount, target)
		_progress[id] = new_value
		if new_value >= target:
			_feedback.text = "Quête accomplie : " + str(q["title"]) + ". Réclamez la récompense !"
	_save()
	if visible:
		_render()


# ---------------------------------------------------------------- construction

func _build_style() -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.10, 0.17, 0.98)
	bg.border_color = FRAME_COLOR
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(4)
	add_theme_stylebox_override("panel", bg)


func _build_layout() -> void:
	var root := HBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18.0
	root.offset_top = 16.0
	root.offset_right = -18.0
	root.offset_bottom = -14.0
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(240, 0)
	side.add_theme_constant_override("separation", 12)
	root.add_child(side)
	side.add_child(_label("Guide de l'Aventurier", 19, TEXT_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	for i: int in range(SECTIONS.size()):
		var btn: Button = _button(str(SECTION_LABELS[i]), Vector2(240, 56), TAB_BORDER)
		btn.toggle_mode = true
		btn.pressed.connect(_on_section_pressed.bind(str(SECTIONS[i])))
		side.add_child(btn)
		_section_buttons.append(btn)
	side.add_child(_spacer())
	var close_btn: Button = _button("Fermer", Vector2(240, 44), FRAME_COLOR)
	close_btn.pressed.connect(close)
	side.add_child(close_btn)

	var main := VBoxContainer.new()
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 10)
	root.add_child(main)

	_tab_bar = HBoxContainer.new()
	_tab_bar.add_theme_constant_override("separation", 10)
	main.add_child(_tab_bar)
	for i: int in range(MISSION_TABS.size()):
		var tab: Button = _button(str(MISSION_TAB_LABELS[i]), Vector2(0, 44), TAB_BORDER)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.toggle_mode = true
		tab.pressed.connect(_on_mission_tab_pressed.bind(str(MISSION_TABS[i])))
		_tab_bar.add_child(tab)
		_tab_buttons.append(tab)

	_header = HBoxContainer.new()
	_header.add_theme_constant_override("separation", 8)
	main.add_child(_header)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)

	_feedback = _label("", 15, MUTED_TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	main.add_child(_feedback)

	_carte_panel = _build_carte_viewer()
	add_child(_carte_panel)


func _render() -> void:
	for i: int in range(_section_buttons.size()):
		var sec_btn: Button = _section_buttons[i]
		var sec_selected: bool = str(SECTIONS[i]) == _section
		sec_btn.set_pressed_no_signal(sec_selected)
		_apply_button_style(sec_btn, GOLD_TEXT if sec_selected else TAB_BORDER, sec_selected)
	_tab_bar.visible = _section == "mission"
	for i: int in range(_tab_buttons.size()):
		var tab_btn: Button = _tab_buttons[i]
		var tab_selected: bool = str(MISSION_TABS[i]) == _mission_tab
		tab_btn.set_pressed_no_signal(tab_selected)
		_apply_button_style(tab_btn, GOLD_TEXT if tab_selected else TAB_BORDER, tab_selected)
	_clear(_header)
	_clear(_list)
	_reset_label = null
	if _section == "pass":
		_render_pass()
	elif _section == "dashboard":
		_render_dashboard()
	else:
		_render_missions()
	_update_countdown()


func _render_missions() -> void:
	if _mission_tab == "daily":
		_header.add_child(_label("Points : " + str(_points()) + "/" + str(POINT_MILESTONES[POINT_MILESTONES.size() - 1]), 17, GOLD_TEXT))
		for i: int in range(POINT_MILESTONES.size()):
			_header.add_child(_milestone_button(int(POINT_MILESTONES[i]), int(MILESTONE_GOLD[i])))
		_header.add_child(_spacer())
		_reset_label = _label("", 15, MUTED_TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
		_header.add_child(_reset_label)
		for q: Dictionary in DAILY_QUESTS:
			_list.add_child(_build_quest_row(q, "daily"))
	elif _mission_tab == "weekly":
		_header.add_child(_label("Quêtes de la semaine", 17, GOLD_TEXT))
		_header.add_child(_spacer())
		_reset_label = _label("", 15, MUTED_TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
		_header.add_child(_reset_label)
		for q: Dictionary in WEEKLY_QUESTS:
			_list.add_child(_build_quest_row(q, "weekly"))
	else:
		_header.add_child(_label("Quêtes répétables", 17, GOLD_TEXT))
		_header.add_child(_spacer())
		_reset_label = _label("Toujours disponible", 15, MUTED_TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
		_header.add_child(_reset_label)
		for q: Dictionary in REPEAT_QUESTS:
			_list.add_child(_build_quest_row(q, "repeat"))


func _render_pass() -> void:
	var prev: Button = _button("<", Vector2(48, 40), FRAME_COLOR)
	prev.disabled = _pass_view <= 1
	prev.pressed.connect(_change_pass_view.bind(-1))
	_header.add_child(prev)
	_header.add_child(_label("Niveau " + str(_pass_view), 20, TITLE_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	var next: Button = _button(">", Vector2(48, 40), FRAME_COLOR)
	next.disabled = _pass_view >= MAX_LEVEL
	next.pressed.connect(_change_pass_view.bind(1))
	_header.add_child(next)
	_header.add_child(_spacer())
	_header.add_child(_label("Niveau actuel : " + str(_pass_level()) + " / " + str(MAX_LEVEL), 15, MUTED_TEXT))
	for obj: Dictionary in _pass_objectives(_pass_view):
		_list.add_child(_build_pass_row(obj))


func _render_dashboard() -> void:
	_header.add_child(_label("Tableau de bord de contenu", 20, TITLE_COLOR))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_child(grid)
	for entry: Dictionary in DASHBOARD:
		grid.add_child(_build_content_card(entry))


func _build_quest_row(q: Dictionary, group: String) -> PanelContainer:
	var id: String = str(q["id"])
	var target: int = int(q["target"])
	var cur: int = mini(int(_progress.get(id, 0)), target)
	var done: bool = cur >= target
	var is_claimed: bool = group != "repeat" and _claimed.has(id)

	var row: PanelContainer = _row_panel(done and not is_claimed)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 16)
	row.add_child(hb)

	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(text_box)
	text_box.add_child(_label(str(q["title"]), 18, TEXT_COLOR))
	var desc: Label = _label(str(q["desc"]), 14, MUTED_TEXT)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_box.add_child(desc)

	var counter: Label = _label(str(cur) + "/" + str(target), 16, GREEN_TEXT if done else TEXT_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	counter.custom_minimum_size = Vector2(90, 0)
	hb.add_child(counter)

	var reward_text: String = ""
	if group == "daily":
		reward_text = "+" + str(int(q["pts"])) + " pts, " + str(int(q["reward_or"])) + " Or"
	else:
		reward_text = "+" + str(int(q["reward_or"])) + " Or, +" + str(int(q["reward_xp"])) + " XP"
	var reward: Label = _label(reward_text, 15, GOLD_TEXT)
	reward.custom_minimum_size = Vector2(230, 0)
	hb.add_child(reward)

	var claim: Button = _button("Réclamer", Vector2(150, 40), BUY_BORDER)
	if is_claimed:
		claim.text = "Réclamé"
		claim.disabled = true
	elif done:
		claim.pressed.connect(_on_quest_claim.bind(q, group))
	else:
		claim.disabled = true
	hb.add_child(claim)
	return row


func _build_pass_row(obj: Dictionary) -> PanelContainer:
	var id: String = str(obj["id"])
	var target: int = int(obj["target"])
	var cur: int = _objective_value(obj)
	var done: bool = cur >= target
	var is_claimed: bool = _pass_claimed.has(id)

	var row: PanelContainer = _row_panel(done and not is_claimed)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 16)
	row.add_child(hb)

	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(text_box)
	text_box.add_child(_label(str(obj["title"]), 18, TEXT_COLOR))
	text_box.add_child(_label(str(obj["desc"]), 14, MUTED_TEXT))

	var counter: Label = _label(str(mini(cur, target)) + "/" + str(target), 16, GREEN_TEXT if done else TEXT_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	counter.custom_minimum_size = Vector2(110, 0)
	hb.add_child(counter)

	var reward: Label = _label(str(int(obj["reward"])) + " Or", 16, GOLD_TEXT)
	reward.custom_minimum_size = Vector2(120, 0)
	hb.add_child(reward)

	var claim: Button = _button("Réclamer", Vector2(150, 40), BUY_BORDER)
	if is_claimed:
		claim.text = "Réclamé"
		claim.disabled = true
	elif done:
		claim.pressed.connect(_on_pass_claim.bind(obj))
	else:
		claim.disabled = true
	hb.add_child(claim)
	return row


func _build_content_card(entry: Dictionary) -> PanelContainer:
	var title: String = str(entry["title"])
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(380, 140)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.15, 0.25, 1.0)
	sb.border_color = CARD_BORDER
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	card.add_theme_stylebox_override("panel", sb)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	box.add_child(_label(title, 20, TEXT_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label(str(entry["desc"]), 14, MUTED_TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var open_btn: Button = _button("Ouvrir", Vector2(180, 40), BUY_BORDER)
	open_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	open_btn.pressed.connect(_on_content_open.bind(title))
	box.add_child(open_btn)
	return card


func _milestone_button(threshold: int, gold: int) -> Button:
	var claimed: bool = _milestones_claimed.has(threshold)
	var claimable: bool = not claimed and _points() >= threshold
	var btn: Button = _button(str(threshold), Vector2(64, 40), BUY_BORDER if claimable else TAB_BORDER)
	btn.tooltip_text = "+" + str(gold) + " Or"
	if claimable:
		btn.pressed.connect(_on_milestone_pressed.bind(threshold))
	else:
		btn.disabled = true
		if claimed:
			btn.add_theme_color_override("font_disabled_color", GREEN_TEXT)
	return btn


# ---------------------------------------------------------------- actions

func _on_section_pressed(key: String) -> void:
	_section = key
	_feedback.text = ""
	_render()


func _on_mission_tab_pressed(key: String) -> void:
	_mission_tab = key
	_feedback.text = ""
	_render()


func _change_pass_view(delta: int) -> void:
	_pass_view = clampi(_pass_view + delta, 1, MAX_LEVEL)
	_render()


func _on_content_open(title: String) -> void:
	if title == "Campagne":
		_open_campagne()
		return
	if title == "Bureau":
		_feedback.text = "Bureau des Aventures —ouverture bientôt."
		return
	_feedback.text = "« " + title + " » n'est pas encore disponible."


## Visionneuse plein panneau de la carte de la campagne (map campagne.png).
func _open_campagne() -> void:
	if _carte_panel == null:
		return
	_feedback.text = ""
	_carte_panel.visible = true


func _close_campagne() -> void:
	if _carte_panel != null:
		_carte_panel.visible = false


## ESC : ferme d'abord la carte de campagne ; sinon les autres panneaux gèrent.
func esc() -> bool:
	if _carte_panel != null and _carte_panel.visible:
		_close_campagne()
		return true
	return false


func _build_carte_viewer() -> Panel:
	var viewer := Panel.new()
	viewer.set_anchors_preset(Control.PRESET_FULL_RECT)
	viewer.visible = false
	var vb := StyleBoxFlat.new()
	vb.bg_color = Color(0.03, 0.04, 0.08, 1.0)
	vb.border_color = FRAME_COLOR
	vb.set_border_width_all(2)
	vb.set_corner_radius_all(4)
	viewer.add_theme_stylebox_override("panel", vb)

	# En-tête ancré en haut (titre gauche, Retour droite) : la carte ne peut plus le pousser.
	var header := HBoxContainer.new()
	header.anchor_left = 0.0
	header.anchor_top = 0.0
	header.anchor_right = 1.0
	header.anchor_bottom = 0.0
	header.offset_left = 18.0
	header.offset_top = 12.0
	header.offset_right = -18.0
	header.offset_bottom = 56.0
	viewer.add_child(header)
	header.add_child(_label("Campagne — Carte du monde", 20, TITLE_COLOR))
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(grow)
	var back: Button = _button("Retour", Vector2(160, 44), BUY_BORDER)
	back.pressed.connect(_close_campagne)
	header.add_child(back)

	# Image ancrée plein panneau avec marges fixes : la carte (1360×765) est
	# TOUJOURS affichée en entier et centrée (KEEP_ASPECT_CENTERED), quel que
	# soit le format de la fenêtre — plus de débordement à taille naturelle.
	var tex := TextureRect.new()
	tex.anchor_left = 0.0
	tex.anchor_top = 0.0
	tex.anchor_right = 1.0
	tex.anchor_bottom = 1.0
	tex.offset_left = 18.0
	tex.offset_top = 68.0
	tex.offset_right = -18.0
	tex.offset_bottom = -14.0
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if ResourceLoader.exists(CARTE_CAMPAGNE_PATH):
		tex.texture = load(CARTE_CAMPAGNE_PATH)
	viewer.add_child(tex)
	_carte_tex = tex
	return viewer


func _on_quest_claim(q: Dictionary, group: String) -> void:
	var id: String = str(q["id"])
	var target: int = int(q["target"])
	var reward_or: int = int(q["reward_or"])
	var reward_xp: int = int(q["reward_xp"])
	if int(_progress.get(id, 0)) < target:
		return
	if group == "repeat":
		_progress[id] = int(_progress.get(id, 0)) - target
	else:
		if _claimed.has(id):
			return
		_claimed[id] = true
	Wallet.add_gold(reward_or)
	_add_xp(reward_xp)
	_feedback.text = "Quête réclamée : +" + str(reward_or) + " Or et +" + str(reward_xp) + " XP de pass."
	_save()
	_render()


func _on_milestone_pressed(threshold: int) -> void:
	if _milestones_claimed.has(threshold) or _points() < threshold:
		return
	var idx: int = POINT_MILESTONES.find(threshold)
	var gold: int = int(MILESTONE_GOLD[idx])
	_milestones_claimed.append(threshold)
	Wallet.add_gold(gold)
	_feedback.text = "Palier " + str(threshold) + " points atteint : +" + str(gold) + " Or."
	_save()
	_render()


func _on_pass_claim(obj: Dictionary) -> void:
	var id: String = str(obj["id"])
	if _pass_claimed.has(id):
		return
	if _objective_value(obj) < int(obj["target"]):
		return
	_pass_claimed.append(id)
	var reward: int = int(obj["reward"])
	Wallet.add_gold(reward)
	_feedback.text = "Objectif réclamé : +" + str(reward) + " Or."
	_save()
	_render()


# ---------------------------------------------------------------- données

func _points() -> int:
	var total: int = 0
	for q: Dictionary in DAILY_QUESTS:
		if _claimed.has(str(q["id"])):
			total += int(q["pts"])
	return total


## Objectifs de la Voie de l'Aventurier pour un niveau donné (3 par niveau).
func _pass_objectives(level: int) -> Array:
	var lvl_target: int = mini(MAX_LEVEL, level + 4)
	var tower_target: int = level + 3
	var gold_target: int = 500 * level
	return [
		{"id": "p%d_niveau" % level, "type": "level", "target": lvl_target, "title": "Progression du héros", "desc": "Atteignez le niveau " + str(lvl_target), "reward": 100 * level + 100},
		{"id": "p%d_tour" % level, "type": "stat", "key": "tower", "target": tower_target, "title": "Ascension de la Tour", "desc": "Débloquez l'étage " + str(tower_target), "reward": 250 * level},
		{"id": "p%d_or" % level, "type": "gold", "target": gold_target, "title": "Fortune", "desc": "Possédez " + str(gold_target) + " Or", "reward": 150 * level},
	]


func _objective_value(obj: Dictionary) -> int:
	var kind: String = str(obj["type"])
	if kind == "level":
		return _pass_level()
	if kind == "gold":
		return Wallet.get_gold()
	return int(_progress.get("stat_" + str(obj["key"]), 0))


func _pass_level() -> int:
	return mini(MAX_LEVEL, 1 + int(float(_xp_total) / float(XP_PER_LEVEL)))


func _add_xp(amount: int) -> void:
	_xp_total = mini(_xp_total + amount, MAX_LEVEL * XP_PER_LEVEL)


func _update_countdown() -> void:
	if not is_instance_valid(_reset_label):
		return
	if _mission_tab == "daily":
		_reset_label.text = "Réinitialisation : " + _format_duration(_seconds_until_midnight())
	elif _mission_tab == "weekly":
		_reset_label.text = "Réinitialisation : " + _format_duration(_seconds_until_next_monday())


func _seconds_until_midnight() -> int:
	var t: Dictionary = Time.get_time_dict_from_system()
	var elapsed: int = int(t["hour"]) * 3600 + int(t["minute"]) * 60 + int(t["second"])
	return 86400 - elapsed


func _seconds_until_next_monday() -> int:
	var weekday: int = int(Time.get_date_dict_from_system()["weekday"])
	var days: int = (8 - weekday) % 7
	if days == 0:
		days = 7
	return days * 86400 + _seconds_until_midnight()


func _format_duration(total: int) -> String:
	var days: int = int(float(total) / 86400.0)
	var hours: int = int(float(total % 86400) / 3600.0)
	var minutes: int = int(float(total % 3600) / 60.0)
	var seconds: int = total % 60
	if days > 0:
		return str(days) + "j " + str(hours) + "h " + str(minutes) + "min"
	return str(hours) + "h " + str(minutes) + "min " + str(seconds) + "s"


## Jour local courant, en nombre de jours depuis 1970.
func _current_day() -> int:
	var d: Dictionary = Time.get_date_dict_from_system()
	var midnight: int = Time.get_unix_time_from_datetime_dict({"year": d["year"], "month": d["month"], "day": d["day"], "hour": 0, "minute": 0, "second": 0})
	return int(float(midnight) / 86400.0)


## Semaine courante (commence le lundi ; le 5 janvier 1970 était un lundi = jour 4).
func _current_week() -> int:
	return int(floor(float(_current_day() - 4) / 7.0))


## Remet à zéro les quêtes journalières / hebdomadaires quand la période a changé.
func _check_resets() -> void:
	var changed: bool = false
	var day: int = _current_day()
	if day != _day:
		_day = day
		for q: Dictionary in DAILY_QUESTS:
			_progress.erase(str(q["id"]))
			_claimed.erase(str(q["id"]))
		_milestones_claimed.clear()
		changed = true
	var week: int = _current_week()
	if week != _week:
		_week = week
		for q: Dictionary in WEEKLY_QUESTS:
			_progress.erase(str(q["id"]))
			_claimed.erase(str(q["id"]))
		changed = true
	if changed:
		_save()


func _load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var d: Dictionary = parsed
	_day = int(d.get("day", -1))
	_week = int(d.get("week", -1))
	_progress = d.get("progress", {})
	_claimed = d.get("claimed", {})
	_xp_total = int(d.get("xp", 0))
	_milestones_claimed.clear()
	for v: Variant in d.get("milestones", []):
		_milestones_claimed.append(int(v))
	_pass_claimed.clear()
	for v: Variant in d.get("pass_claimed", []):
		_pass_claimed.append(str(v))


func _save() -> void:
	var d: Dictionary = {
		"day": _day,
		"week": _week,
		"progress": _progress,
		"claimed": _claimed,
		"milestones": _milestones_claimed,
		"pass_claimed": _pass_claimed,
		"xp": _xp_total,
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(d))
		file.close()


# ---------------------------------------------------------------- helpers visuels

func _clear(node: Control) -> void:
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


func _spacer() -> Control:
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return grow


func _row_panel(highlight: bool) -> PanelContainer:
	var row := PanelContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.17, 0.27, 1.0)
	sb.border_color = GREEN_TEXT if highlight else Color(0.35, 0.45, 0.60, 1.0)
	sb.set_border_width_all(1)
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 10.0
	sb.content_margin_bottom = 10.0
	row.add_theme_stylebox_override("panel", sb)
	return row


func _btn_box(border: Color, bg: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	return sb


func _apply_button_style(btn: Button, border: Color, selected: bool) -> void:
	var bg: Color = Color(0.14, 0.20, 0.38, 1.0) if selected else Color(0.09, 0.12, 0.23, 1.0)
	btn.add_theme_stylebox_override("normal", _btn_box(border, bg))
	btn.add_theme_stylebox_override("hover", _btn_box(border, bg.lightened(0.12)))
	btn.add_theme_stylebox_override("pressed", _btn_box(border, bg.darkened(0.10)))
	btn.add_theme_stylebox_override("focus", _btn_box(border, bg))
	btn.add_theme_stylebox_override("disabled", _btn_box(Color(0.25, 0.27, 0.33, 1.0), Color(0.07, 0.08, 0.13, 1.0)))
	var font_color: Color = GOLD_TEXT if selected else TEXT_COLOR
	btn.add_theme_color_override("font_color", font_color)
	btn.add_theme_color_override("font_hover_color", font_color)
	btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.47, 0.55, 1.0))
	btn.add_theme_font_size_override("font_size", 16)


func _button(text: String, min_size: Vector2, border: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	_apply_button_style(btn, border, false)
	return btn


func _label(text: String, font_size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
