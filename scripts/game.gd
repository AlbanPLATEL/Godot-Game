extends Node2D
class_name Game

## Nombre total de lieux trouvés dans la scène (debug).
@onready var menu: Panel = $UI/Menu
@onready var menu_title: Label = $UI/Menu/Title
@onready var menu_desc: Label = $UI/Menu/Desc
@onready var close_button: Button = $UI/Menu/CloseButton
@onready var shop_ui: Panel = $UI/ShopUI
@onready var alchemist_ui: Panel = $UI/AlchemistUI
@onready var mission_ui: Panel = $UI/MissionUI
@onready var messenger_ui: Panel = $UI/MessengerUI
@onready var guild_ui: Panel = $UI/GuildUI
@onready var maps: Node2D = $Maps

## Fiche personnage (touche I) - référence dynamique
var fiche_personnage_instance: FichePersonnage = null

func _ready() -> void:
	for node in get_tree().get_nodes_in_group("locations"):
		var location := node as Location
		if location != null:
			location.selected.connect(_on_location_selected)
	close_button.pressed.connect(close_menu)
	$UI/BoutonPersonnage.pressed.connect(_on_toggle_fiche)
	Buildings.init(get_tree())
	close_menu()

func _on_location_selected(location_name: String, description: String) -> void:
	mission_ui.register_event("location")
	if location_name == "Tour de cristal" or location_name == "CrystalTower":
		mission_ui.register_event("tower")
	close_menu()
	if maps.handle_location(location_name):
		return
	if location_name == "Mission":
		close_menu()
		mission_ui.open()
	elif location_name == "Shop":
		close_menu()
		mission_ui.register_event("shop")
		shop_ui.open()
	elif location_name == "Alchimiste":
		close_menu()
		alchemist_ui.open()
	elif location_name == "Messagerie":
		close_menu()
		messenger_ui.open()
	elif location_name == "Guild":
		close_menu()
		guild_ui.open()
	else:
		menu_title.text = location_name
		menu_desc.text = description
		menu.visible = true

func close_menu() -> void:
	menu.visible = false
	shop_ui.close()
	alchemist_ui.close()
	mission_ui.close()
	messenger_ui.close()
	guild_ui.close()
	maps.close_panels()
	Buildings.close_all()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if Buildings.any_visible():
		Buildings.handle_escape()
		get_viewport().set_input_as_handled()
		return
	if mission_ui.visible and mission_ui.has_method("esc") and mission_ui.esc():
		get_viewport().set_input_as_handled()
		return
	if menu.visible:
		close_menu()
	elif shop_ui.visible or alchemist_ui.visible or mission_ui.visible or messenger_ui.visible or guild_ui.visible or maps.any_panel_visible():
		close_menu()
	else:
		return
	get_viewport().set_input_as_handled()

func _on_toggle_fiche() -> void:
	# Toggle fiche personnage visibility
	if fiche_personnage_instance == null:
		# Try to find or create the fiche personnage
		fiche_personnage_instance = $UI/FichePersonnage
		if fiche_personnage_instance == null:
			# Create instance if not in tree
			fiche_personnage_instance = FichePersonnage.new()
			add_child(fiche_personnage_instance)
	fiche_personnage_instance.visible = not fiche_personnage_instance.visible
	get_viewport().set_input_as_handled()
