extends Panel
class_name MessengerUI

## Messagerie : boîte de réception avec des messages du village, lecture et réponse.

const SAVE_PATH := "user://messages.json"

var _inbox_list: VBoxContainer
var _reader_title: Label
var _reader_body: Label
var _reply_edit: TextEdit
var _reply_feedback: Label
var _unread_label: Label
var _selected_id: String = ""
var _messages: Array = []


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -460.0
	offset_top = -290.0
	offset_right = 460.0
	offset_bottom = 290.0
	_build_style()
	_build_children()
	_load_messages()
	_refresh_inbox()
	visible = false


func open() -> void:
	visible = true
	_refresh_inbox()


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
	var title: Label = _label("Messagerie", 28, Color(1.0, 0.88, 0.60, 1.0))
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

	_unread_label = _label("", 15, Color(1.0, 0.80, 0.35, 1.0))
	_unread_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_unread_label.offset_left = 20.0
	_unread_label.offset_top = 16.0
	_unread_label.offset_right = 300.0
	_unread_label.offset_bottom = 44.0
	add_child(_unread_label)

	var left := ScrollContainer.new()
	left.set_anchors_preset(Control.PRESET_FULL_RECT)
	left.offset_left = 16.0
	left.offset_top = 60.0
	left.offset_right = -620.0
	left.offset_bottom = -16.0
	left.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(left)
	_inbox_list = VBoxContainer.new()
	_inbox_list.add_theme_constant_override("separation", 6)
	_inbox_list.custom_minimum_size = Vector2(300, 1)
	left.add_child(_inbox_list)

	var right := VBoxContainer.new()
	right.set_anchors_preset(Control.PRESET_FULL_RECT)
	right.offset_left = 330.0
	right.offset_top = 64.0
	right.offset_right = -16.0
	right.offset_bottom = -16.0
	right.add_theme_constant_override("separation", 10)
	add_child(right)

	_reader_title = _label("Sélectionnez un message", 20, Color(1.0, 0.88, 0.60, 1.0))
	_reader_title.autowrap_mode = TextServer.AUTOWRAP_WORD
	right.add_child(_reader_title)

	_reader_body = _label("", 15, Color(0.92, 0.88, 0.80, 1.0))
	_reader_body.autowrap_mode = TextServer.AUTOWRAP_WORD
	_reader_body.custom_minimum_size = Vector2(0, 200)
	right.add_child(_reader_body)

	right.add_child(_label("Répondre", 16, Color(1.0, 0.88, 0.60, 1.0)))
	_reply_edit = TextEdit.new()
	_reply_edit.custom_minimum_size = Vector2(0, 110)
	_reply_edit.placeholder_text = "Écrivez votre réponse..."
	right.add_child(_reply_edit)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	right.add_child(row)
	var send := Button.new()
	send.text = "Envoyer"
	send.custom_minimum_size = Vector2(160, 40)
	send.pressed.connect(_on_send_pressed)
	row.add_child(send)
	_reply_feedback = _label("", 14, Color(0.85, 0.80, 0.65, 1.0))
	_reply_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD
	_reply_feedback.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_reply_feedback)


func _refresh_inbox() -> void:
	for child in _inbox_list.get_children():
		_inbox_list.remove_child(child)
		child.queue_free()
	var unread: int = 0
	for m: Dictionary in _messages:
		if not bool(m.get("read", false)):
			unread += 1
		_inbox_list.add_child(_build_row(m))
	_unread_label.text = "Non lus : " + str(unread)


func _build_row(m: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(300, 64)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var marker: String = "" if bool(m.get("read", false)) else "● "
	b.text = marker + str(m.get("sender", "")) + "\n" + str(m.get("subject", "")) + "  (" + str(m.get("date", "")) + ")"
	b.pressed.connect(_show_message.bind(str(m.get("id", ""))))
	return b


func _show_message(id: String) -> void:
	_selected_id = id
	for m: Dictionary in _messages:
		if str(m.get("id", "")) == id:
			m["read"] = true
			_reader_title.text = str(m.get("subject", "")) + " — de " + str(m.get("sender", ""))
			_reader_body.text = str(m.get("body", ""))
			_reply_feedback.text = ""
			_save_messages()
			break
	_refresh_inbox()


func _on_send_pressed() -> void:
	var text: String = _reply_edit.text.strip_edges()
	if _selected_id == "":
		_reply_feedback.text = "Sélectionnez d'abord un message."
		return
	if text.is_empty():
		_reply_feedback.text = "Écrivez un message avant d'envoyer."
		return
	_reply_edit.text = ""
	_reply_feedback.text = "Message envoyé."


func _load_messages() -> void:
	_messages = [
		{"id": "m1", "sender": "Maire du village", "subject": "Bienvenue à Antigravity !", "date": "Il y a 2 jours", "read": false,
			"body": "Bienvenue dans notre village. La tour de cristal brille de nouveau depuis peu ; n'hésitez pas à aller y jeter un œil."},
		{"id": "m2", "sender": "Guilde des aventuriers", "subject": "Nouvelles missions disponibles", "date": "Hier", "read": false,
			"body": "De nouvelles missions quotidiennes et hebdomadaires sont affichées. Ouvrez le panneau Mission pour les consulter."},
		{"id": "m3", "sender": "Alchimiste", "subject": "Œufs frais arrivés", "date": "Aujourd'hui", "read": false,
			"body": "J'ai reçu une cargaison d'œufs rares pour mes préparations. Passez à l'atelier avant que le stock ne s'épuise."},
		{"id": "m4", "sender": "Messager royal", "subject": "Rassemblement à la tour", "date": "Aujourd'hui", "read": true,
			"body": "Les aventuriers sont convoqués près de la tour de cristal demain à l'aube. Apportez votre meilleur équipement."},
	]
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var reads: Dictionary = parsed.get("read", {})
	for m: Dictionary in _messages:
		if reads.has(str(m["id"])):
			m["read"] = bool(reads[str(m["id"])])


func _save_messages() -> void:
	var reads: Dictionary = {}
	for m: Dictionary in _messages:
		reads[str(m["id"])] = bool(m.get("read", false))
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"read": reads}))
		file.close()


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
