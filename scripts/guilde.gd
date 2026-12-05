extends Panel
class_name GuildUI

## Guilde : créer une guilde (10 000 or, nom, description, bannière personnalisée) ou rejoindre une guilde existante.

const SAVE_PATH := "user://guilde.json"
const CREATE_COST := 10000
const EMBLEMS: Array = [
	["Aucun", ""],
	["Épée & bouclier", "res://assets/generated/emblem_epee.png"],
	["Couronne", "res://assets/generated/emblem_couronne.png"],
	["Étoile cosmique", "res://assets/generated/emblem_etoile.png"],
	["Loup", "res://assets/generated/emblem_tete_loup.png"],
]
const IMPORT_DIR := "user://guild_banners/"

var _guild: Dictionary = {}
var _banner_draft: Dictionary = {"kind": "pattern", "pattern": 0, "palette": 0, "emblem": ""}

var _status_label: Label
var _gold_label: Label
var _feedback_label: Label
var _create_panel: VBoxContainer
var _info_panel: VBoxContainer
var _name_edit: LineEdit
var _desc_edit: TextEdit
var _banner_preview: BannerView
var _import_dialog: FileDialog
var _info_banner: BannerView
var _info_name: Label
var _info_desc: Label
var _join_edit: LineEdit
var _join_button: Button
var _leave_button: Button
var _create_button: Button
var _sel_pattern: OptionButton
var _sel_palette: OptionButton
var _sel_emblem: OptionButton


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -440.0
	offset_top = -300.0
	offset_right = 440.0
	offset_bottom = 300.0
	_build_style()
	_build_children()
	_load_guild()
	_refresh()
	visible = false


func open() -> void:
	visible = true
	_refresh()


func close() -> void:
	visible = false


func _build_style() -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.08, 0.06, 0.97)
	bg.border_color = Color(0.75, 0.60, 0.30, 1.0)
	bg.set_border_width_all(3)
	bg.set_corner_radius_all(12)
	add_theme_stylebox_override("panel", bg)


func _build_children() -> void:
	var title: Label = _label("Guilde des aventuriers", 28, Color(1.0, 0.88, 0.60, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 12.0
	title.offset_bottom = 48.0
	add_child(title)

	var close_button := Button.new()
	close_button.text = "Fermer"
	close_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close_button.offset_left = -130.0
	close_button.offset_top = 12.0
	close_button.offset_right = -16.0
	close_button.offset_bottom = 48.0
	close_button.pressed.connect(close)
	add_child(close_button)

	_gold_label = _label("", 16, Color(1.0, 0.80, 0.35, 1.0))
	_gold_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_gold_label.offset_left = 20.0
	_gold_label.offset_top = 16.0
	_gold_label.offset_right = 300.0
	_gold_label.offset_bottom = 44.0
	add_child(_gold_label)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 24.0
	root.offset_top = 60.0
	root.offset_right = -24.0
	root.offset_bottom = -16.0
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	_status_label = _label("", 18, Color(1.0, 0.95, 0.85, 1.0))
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_status_label)

	# --- Vue « pas de guilde » : créer ou rejoindre ---
	_create_panel = VBoxContainer.new()
	_create_panel.add_theme_constant_override("separation", 8)
	root.add_child(_create_panel)

	_create_panel.add_child(_label("Créer une guilde — 10 000 or", 20, Color(1.0, 0.88, 0.60, 1.0)))
	var form := HBoxContainer.new()
	form.add_theme_constant_override("separation", 18)
	_create_panel.add_child(form)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(380, 0)
	left.add_theme_constant_override("separation", 6)
	form.add_child(left)
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "Nom de la guilde (20 car. max)"
	_name_edit.max_length = 20
	left.add_child(_name_edit)
	_desc_edit = TextEdit.new()
	_desc_edit.placeholder_text = "Description de la guilde..."
	_desc_edit.custom_minimum_size = Vector2(380, 90)
	left.add_child(_desc_edit)

	var pick := GridContainer.new()
	pick.columns = 2
	pick.add_theme_constant_override("h_separation", 8)
	pick.add_theme_constant_override("v_separation", 6)
	left.add_child(pick)
	pick.add_child(_label("Motif", 14, Color(0.9, 0.85, 0.7, 1.0)))
	_sel_pattern = OptionButton.new()
	for p: String in BannerView.PATTERN_NAMES:
		_sel_pattern.add_item(p)
	_sel_pattern.item_selected.connect(_on_banner_option_changed)
	pick.add_child(_sel_pattern)
	pick.add_child(_label("Couleurs", 14, Color(0.9, 0.85, 0.7, 1.0)))
	_sel_palette = OptionButton.new()
	for p2: String in BannerView.PALETTE_NAMES:
		_sel_palette.add_item(p2)
	_sel_palette.item_selected.connect(_on_banner_option_changed)
	pick.add_child(_sel_palette)
	pick.add_child(_label("Logo", 14, Color(0.9, 0.85, 0.7, 1.0)))
	_sel_emblem = OptionButton.new()
	for e: Array in EMBLEMS:
		_sel_emblem.add_item(str(e[0]))
	_sel_emblem.item_selected.connect(_on_banner_option_changed)
	pick.add_child(_sel_emblem)

	var import_btn := Button.new()
	import_btn.text = "Importer une image..."
	import_btn.pressed.connect(_on_import_pressed)
	left.add_child(import_btn)

	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 6)
	form.add_child(right)
	right.add_child(_label("Aperçu de la bannière", 14, Color(0.9, 0.85, 0.7, 1.0)))
	_banner_preview = BannerView.new()
	_banner_preview.custom_minimum_size = Vector2(300, 180)
	right.add_child(_banner_preview)

	_create_button = Button.new()
	_create_button.text = "Créer la guilde (10 000 or)"
	_create_button.custom_minimum_size = Vector2(300, 44)
	_create_button.pressed.connect(_on_create_pressed)
	right.add_child(_create_button)

	var join_row := HBoxContainer.new()
	join_row.add_theme_constant_override("separation", 8)
	_create_panel.add_child(join_row)
	_join_edit = LineEdit.new()
	_join_edit.placeholder_text = "Nom de la guilde à rejoindre"
	_join_edit.custom_minimum_size = Vector2(300, 40)
	join_row.add_child(_join_edit)
	_join_button = Button.new()
	_join_button.text = "Rejoindre"
	_join_button.custom_minimum_size = Vector2(160, 40)
	_join_button.pressed.connect(_on_join_pressed)
	join_row.add_child(_join_button)

	# --- Vue « guilde existante » ---
	_info_panel = VBoxContainer.new()
	_info_panel.add_theme_constant_override("separation", 10)
	root.add_child(_info_panel)
	var info_row := HBoxContainer.new()
	info_row.add_theme_constant_override("separation", 20)
	_info_panel.add_child(info_row)
	_info_banner = BannerView.new()
	_info_banner.custom_minimum_size = Vector2(320, 200)
	info_row.add_child(_info_banner)
	var info_text := VBoxContainer.new()
	info_text.add_theme_constant_override("separation", 8)
	info_row.add_child(info_text)
	_info_name = _label("", 26, Color(1.0, 0.88, 0.60, 1.0))
	info_text.add_child(_info_name)
	_info_desc = _label("", 15, Color(0.92, 0.88, 0.80, 1.0))
	_info_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	_info_desc.custom_minimum_size = Vector2(380, 120)
	info_text.add_child(_info_desc)
	_leave_button = Button.new()
	_leave_button.text = "Quitter la guilde"
	_leave_button.custom_minimum_size = Vector2(220, 40)
	_leave_button.pressed.connect(_on_leave_pressed)
	info_text.add_child(_leave_button)

	_feedback_label = _label("", 15, Color(1.0, 0.85, 0.45, 1.0))
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	root.add_child(_feedback_label)

	_import_dialog = FileDialog.new()
	_import_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_import_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_import_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp, *.bmp ; Images"])
	_import_dialog.title = "Choisir une image de bannière"
	_import_dialog.file_selected.connect(_on_import_selected)
	add_child(_import_dialog)

	_on_banner_option_changed(0)


func _refresh() -> void:
	_gold_label.text = "Or : " + str(Wallet.get_gold())
	var in_guild: bool = not _guild.is_empty()
	_create_panel.visible = not in_guild
	_info_panel.visible = in_guild
	if in_guild:
		_status_label.text = "Vous êtes membre de la guilde « " + str(_guild["name"]) + " »"
		_info_name.text = str(_guild["name"])
		_info_desc.text = str(_guild["description"])
		_info_banner.set_banner(_guild["banner"])
	else:
		_status_label.text = "Vous n'appartenez à aucune guilde."
		_create_button.disabled = Wallet.get_gold() < CREATE_COST


func _on_banner_option_changed(_index: int) -> void:
	_banner_draft = {
		"kind": "pattern",
		"pattern": _sel_pattern.selected,
		"palette": _sel_palette.selected,
		"emblem": str(EMBLEMS[_sel_emblem.selected][1]),
	}
	_banner_preview.set_banner(_banner_draft)


func _on_import_pressed() -> void:
	_import_dialog.popup_centered_ratio(0.6)


func _on_import_selected(path: String) -> void:
	var img: Image = Image.load_from_file(path)
	if img == null:
		_feedback_label.text = "Image illisible : essayez un autre fichier."
		return
	if img.get_width() > 512 or img.get_height() > 512:
		img.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(IMPORT_DIR))
	var dest: String = IMPORT_DIR + "banner_" + str(Time.get_unix_time_from_system()) + ".png"
	img.save_png(dest)
	_banner_draft = {"kind": "custom", "path": dest}
	_banner_preview.set_banner(_banner_draft)
	_feedback_label.text = "Image importée comme bannière."


func _on_create_pressed() -> void:
	var guild_name: String = _name_edit.text.strip_edges()
	var description: String = _desc_edit.text.strip_edges()
	if guild_name.is_empty():
		_feedback_label.text = "Donnez un nom à votre guilde."
		return
	if description.is_empty():
		_feedback_label.text = "Ajoutez une description à votre guilde."
		return
	if not Wallet.spend_gold(CREATE_COST):
		_feedback_label.text = "Or insuffisant : il faut 10 000 or pour créer une guilde."
		return
	_guild = {"name": guild_name, "description": description, "banner": _banner_draft.duplicate(true)}
	_save_guild()
	_feedback_label.text = "Guilde « " + guild_name + " » créée ! 10 000 or déduits."
	_refresh()


func _on_join_pressed() -> void:
	var guild_name: String = _join_edit.text.strip_edges()
	if guild_name.is_empty():
		_feedback_label.text = "Entrez le nom de la guilde à rejoindre."
		return
	_guild = {"name": guild_name, "description": "Guilde rejointe. Présentez-vous à vos nouveaux compagnons.", "banner": {"kind": "pattern", "pattern": 0, "palette": 1, "emblem": ""}}
	_save_guild()
	_feedback_label.text = "Vous avez rejoint la guilde « " + guild_name + " »."
	_refresh()


func _on_leave_pressed() -> void:
	_feedback_label.text = "Vous avez quitté la guilde « " + str(_guild.get("name", "")) + " »."
	_guild = {}
	_save_guild()
	_refresh()


func _load_guild() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		_guild = parsed


func _save_guild() -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(_guild))
		file.close()


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
