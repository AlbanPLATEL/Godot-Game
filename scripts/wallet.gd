extends RefCounted
class_name Wallet

## Portefeuille partagé du joueur (or + inventaire), sauvegardé dans user://wallet.json.
## Toutes les fenêtres (Boutique, Alchimiste, Guilde, Mission) passent par ici.

const SAVE_PATH := "user://wallet.json"
const START_GOLD := 25000


static func _load() -> Dictionary:
	var fallback: Dictionary = {"gold": START_GOLD, "inventory": {}}
	if not FileAccess.file_exists(SAVE_PATH):
		return fallback
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return fallback
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return fallback
	return parsed


static func _save(data: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))
		file.close()


static func get_gold() -> int:
	var data: Dictionary = _load()
	return int(data.get("gold", START_GOLD))


static func add_gold(amount: int) -> void:
	var data: Dictionary = _load()
	data["gold"] = int(data.get("gold", START_GOLD)) + amount
	_save(data)


## Retire l'or si le joueur en a assez. Renvoie true si l'achat est possible.
static func spend_gold(amount: int) -> bool:
	var data: Dictionary = _load()
	var gold: int = int(data.get("gold", START_GOLD))
	if gold < amount:
		return false
	data["gold"] = gold - amount
	_save(data)
	return true


static func add_item(item_name: String, count: int = 1) -> void:
	var data: Dictionary = _load()
	var inventory: Dictionary = data.get("inventory", {})
	var nv: int = int(inventory.get(item_name, 0)) + count
	if nv <= 0:
		inventory.erase(item_name)
	else:
		inventory[item_name] = nv
	data["inventory"] = inventory
	_save(data)


static func get_inventory() -> Dictionary:
	var data: Dictionary = _load()
	var inventory: Dictionary = data.get("inventory", {})
	return inventory


static func get_item_quantite(item_name: String) -> int:
	return int(get_inventory().get(item_name, 0))


## Nombre de slots occupés (un nom = un slot, comme l'Inventaire Java).
static func inventory_slots() -> int:
	return get_inventory().size()


## Capacité : 36 slots de base + 4 par niveau de la branche Inventaire de l'Académie.
static func inventory_cap() -> int:
	var ProfileScript := preload("res://scripts/profile.gd")
	return 36 + 4 * int(ProfileScript.get_academie_level("utilite_inventaire"))


static func inventaire_peut_ajouter(item_name: String) -> bool:
	var inventory: Dictionary = get_inventory()
	if inventory.has(item_name):
		return true
	return inventory.size() < inventory_cap()


## Gain d'or avec retenue pour dette de la Bourse (port de Player.ajouterOr) :
## 25 % du gain (minimum 1) remboursent la dette, le solde est versé.
static func add_gold_gain(amount: int) -> void:
	if amount <= 0:
		return
	var ProfileScript := preload("res://scripts/profile.gd")
	var net: int = int(ProfileScript.note_gain_or(amount))
	if net > 0:
		add_gold(net)
	ProfileScript.note_or_peak()


## Retire une quantité d'un objet de pile (port d'Inventaire.retirerQuantite).
## Renvoie false (sans rien retirer) si la quantité disponible est insuffisante.
static func retirer_item(item_name: String, quantite: int) -> bool:
	if int(quantite) <= 0:
		return false
	var data: Dictionary = _load()
	var inventory: Dictionary = data.get("inventory", {})
	var dispose: int = int(inventory.get(item_name, 0))
	if dispose < int(quantite):
		return false
	var nv: int = dispose - int(quantite)
	if nv <= 0:
		inventory.erase(item_name)
	else:
		inventory[item_name] = nv
	data["inventory"] = inventory
	_save(data)
	return true


## Quantité totale d'un matériau du catalogue (port d'Inventaire.getQuantiteTotale) :
## les clés du portefeuille sont des noms d'objets (manifests des boutiques),
## on résout par correspondance de jetons (accents pliés, insensible à la casse).
static func quantite_materiau(id: String) -> int:
	var inventory: Dictionary = get_inventory()
	var total := 0
	for cle: String in inventory.keys():
		if _materiau_correspond(str(cle), str(id)):
			total += int(inventory.get(cle, 0))
	return total


## Consomme une quantité d'un matériau (port de la boucle de retrait de
## eveillerItem : les exemplaires sont détachés clé par clé). Renvoie true si
## toute la quantité a pu être retirée.
static func retirer_materiau(id: String, quantite: int) -> bool:
	if int(quantite) <= 0:
		return true
	if quantite_materiau(id) < int(quantite):
		return false
	var restante: int = int(quantite)
	var data: Dictionary = _load()
	var inventory: Dictionary = data.get("inventory", {})
	var cles: Array = inventory.keys()
	cles.sort_custom(func(a, b):
		var pa: int = 1 if _materiau_exact(str(a), str(id)) else 0
		var pb: int = 1 if _materiau_exact(str(b), str(id)) else 0
		return pa > pb)
	for cle: Variant in cles:
		if restante <= 0:
			break
		var nom: String = str(cle)
		if not _materiau_correspond(nom, str(id)):
			continue
		var dispose: int = int(inventory.get(nom, 0))
		if dispose <= 0:
			continue
		var prise: int = mini(dispose, restante)
		restante -= prise
		var nv: int = dispose - prise
		if nv <= 0:
			inventory.erase(nom)
		else:
			inventory[nom] = nv
	data["inventory"] = inventory
	_save(data)
	return restante <= 0


## Jetons d'un identifiant ou d'un nom de matériau (pliage des accents).
static func _materiau_jetons(texte: String) -> Array:
	var s: String = _plier_accents(str(texte)).to_lower()
	var out: Array = []
	var courant := ""
	for i: int in range(s.length()):
		var c: String = s[i]
		var alnum: bool = (c >= "a" and c <= "z") or (c >= "0" and c <= "9")
		if alnum:
			courant += c
		elif not courant.is_empty():
			out.append(courant)
			courant = ""
	if not courant.is_empty():
		out.append(courant)
	return out


static func _plier_accents(texte: String) -> String:
	var s: String = str(texte)
	var paires := [["é", "e"], ["è", "e"], ["ê", "e"], ["ë", "e"], ["à", "a"], ["â", "a"],
		["ä", "a"], ["î", "i"], ["ï", "i"], ["ô", "o"], ["ö", "o"], ["ù", "u"], ["û", "u"],
		["ü", "u"], ["ç", "c"], ["œ", "oe"]]
	for p: Array in paires:
		s = s.replace(str(p[0]), str(p[1]))
	return s


## Correspondance exacte (normalisée) ou par jetons : tous les jetons de
## l'identifiant OU du nom catalogue sont présents dans la clé du portefeuille.
static func _materiau_correspond(cle: String, id: String) -> bool:
	if _materiau_exact(cle, id):
		return true
	var ItemsCatalog := preload("res://scripts/items_catalog.gd")
	var jetons_cle: Array = _materiau_jetons(cle)
	return _jetons_contenus(_materiau_jetons(id), jetons_cle) \
		or _jetons_contenus(_materiau_jetons(str(ItemsCatalog.nom(id))), jetons_cle)


static func _materiau_exact(cle: String, id: String) -> bool:
	var ItemsCatalog := preload("res://scripts/items_catalog.gd")
	var norm_cle: String = _plier_accents(str(cle)).to_lower()
	return norm_cle == _plier_accents(str(id)).to_lower() \
		or norm_cle == _plier_accents(str(ItemsCatalog.nom(id))).to_lower()


static func _jetons_contenus(a: Array, b: Array) -> bool:
	for jeton: Variant in a:
		if not b.has(str(jeton)):
			return false
	return true
