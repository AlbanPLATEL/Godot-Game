extends Node

## Tests sans écriture de progression joueur (lecture seule + moteur en mémoire)
## pour la couche campagne : données, étoiles/objectifs, catalogue monstres,
## skills ennemis, wave builder (secteur / tour infinie / défis / boss tour),
## tables de butin, progression (lecture), flow (équipe + combat moteur complet).

const CD := preload("res://scripts/campaign/campagne_data.gd")
const MC := preload("res://scripts/campaign/monstre_catalog.gd")
const SF := preload("res://scripts/campaign/skill_factory_campagne.gd")
const WB := preload("res://scripts/campaign/wave_builder_campagne.gd")
const PC := preload("res://scripts/campaign/progression_campagne.gd")
const CR := preload("res://scripts/campaign/combat_rewards_campagne.gd")
const CF := preload("res://scripts/campaign/campaign_flow.gd")
const UnitClass := preload("res://scripts/battle/battle_unit.gd")

var failures: int = 0


func check(nom: String, ok: bool) -> void:
	if not ok:
		failures += 1
		print("FAIL : ", nom)
	else:
		print("ok   : ", nom)


func test_donnees_campagne() -> void:
	check("14 planètes", CD.planets().size() == 14)
	check("2 pages", CD.pages().size() == 2)
	check("fond campagne", CD.background_path().contains("arrière plan campagne"))
	var p1: Dictionary = CD.planet(1)
	check("planète 1 a 10 niveaux", p1.get("niveaux", []).size() == 10)
	check("secteur(25)=3", CD.secteur_pour_etage(25) == 3)
	check("niveauDansSecteur(25)=5", CD.niveau_dans_secteur(25) == 5)
	check("etageDuSecteur(3,4)=24", CD.etage_du_secteur(3, 4) == 24)
	check("DIFFICILE hp=1.65", absf(CD.difficulte("DIFFICILE").get("hp", 0.0) - 1.65) < 0.001)
	check("libelle demoniaque", CD.libelle_difficulte("demoniaque") == "Démoniaque")
	check("normaliser vide→MOYEN", CD.normaliser_difficulte("  ") == "MOYEN")
	check("normaliser minuscule", CD.normaliser_difficulte("cruel") == "CRUEL")
	check("difficultés=6", CD.difficultes().size() == 6)
	check("difficulte de base MOYEN", CD.est_difficulte_de_base("MOYEN"))


func test_etoiles_objectifs() -> void:
	check("etoiles intacte=3", CD.evaluer_objectifs(5, 5).get("etoiles", 0) == 3)
	check("etoiles moitie=2", CD.evaluer_objectifs(5, 3).get("etoiles", 0) == 2)
	check("etoiles 1 vivant=1", CD.evaluer_objectifs(5, 1).get("etoiles", 0) == 1)
	check("etoiles 0 vivant=1", CD.evaluer_objectifs(5, 0).get("etoiles", 0) == 1)
	check("defaite=0 étoiles", CD.compute_stars([], false) == 0)
	var pleins: Array = [
		{"hp": 100, "max_hp": 100}, {"hp": 80, "max_hp": 100},
		{"hp": 60, "max_hp": 100}, {"hp": 100, "max_hp": 100}]
	check("victoire pleine forme=3 étoiles", CD.compute_stars(pleins, true) == 3)
	var echelles: Array = [
		{"hp": 100, "max_hp": 100}, {"hp": 40, "max_hp": 100},
		{"hp": 60, "max_hp": 100}, {"hp": 100, "max_hp": 100}]
	check("victoire demi-forme=2 étoiles", CD.compute_stars(echelles, true) == 2)
	var faibles: Array = [
		{"hp": 10, "max_hp": 100}, {"hp": 5, "max_hp": 100},
		{"hp": 60, "max_hp": 100}, {"hp": 100, "max_hp": 100}]
	check("victoire blessés=1 étoile", CD.compute_stars(faibles, true) == 1)
	var sans_max: Array = [{"hp": 100}, {"hp": 100}]
	check("compute_stars sans max_hp ne plante pas", CD.compute_stars(sans_max, true) >= 1)


func test_catalogue_monstres() -> void:
	var m: Dictionary = MC.monster(1, 0)
	check("monstre(1,0) existe", not m.is_empty())
	check("sprite Mob/PNG", MC.sprite_path(str(m.get("sprite", ""))).begins_with("res://assets/resources/Mob/PNG/"))
	check("monstre(14,7) cycle planète 1", MC.monster(14, 7).get("nom") == MC.monster(1, 7).get("nom"))
	check("effectifs planète 1 = 8", MC.effectifs(1) == 8)
	check("fond planète 1", MC.fond_path("resources/Paysage/planete 1.png") == "res://assets/resources/Paysage/planete 1.png")


func test_skills_ennemis() -> void:
	var m: Dictionary = MC.monster(1, 0)
	var skills: Array = SF.enemy_skills("Kragmor", m, CD.element_moteur("FEU"), 1, false)
	check("skills=3 max", skills.size() <= SF.MAX_SKILLS)
	check("skill basic Attaque", str(skills[0].get("name", "")).contains("Attaque"))
	var boss_skills: Array = SF.enemy_skills("Boss", m, CD.element_moteur("FEU"), 5, true)
	check("boss a absolue", str(boss_skills[2].get("name", "")).contains("absolue"))


func test_wave_builder_secteur() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var wb := WB.new(10, "MOYEN", {}, rng)
	check("sector=1", wb.sector() == 1)
	check("local=10", wb.local_level() == 10)
	check("total_waves=5", wb.total_waves == 5)
	check("zombie secteur 1 (impair)", wb.zombie_sector())
	var waves: Array = wb.waves()
	check("5 vagues", waves.size() == 5)
	check("vague 1 = 1 ennemi", waves[0].size() == 1)
	check("vague 5 boss", wb.is_boss_wave(5))
	check("composition condensée ≤4", waves[4].size() <= 4)
	check("victoryExperience>0", wb.victory_experience() > 0)
	var boss_unit: Dictionary = waves[4][0]
	check("boss wave 5", bool(boss_unit.get("boss", false)))
	check("ennemi a 3 skills max", int(boss_unit.get("skills", []).size()) <= 3)
	var wb_nz := WB.new(20, "MOYEN", {}, rng)
	check("pas zombie secteur 2", not wb_nz.zombie_sector())


func test_wave_builder_tours() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var wb2 := WB.new(85, "MOYEN", {"profil_special": WB.PROFIL_TOUR_INFINIE}, rng)
	check("infinie total_waves=0", wb2.total_waves == 0)
	check("infinie is_endless", wb2.is_endless())
	check("infinie boss wave 10", wb2.is_boss_wave(10))
	check("infinie pas boss wave 9", not wb2.is_boss_wave(9))
	check("infinie enemy_count wave 1=1", wb2.enemy_count(1) == 1)
	var vague10: Array = wb2.wave(10)
	check("infinie vague 10 = 1 boss", vague10.size() == 1 and bool(vague10[0].get("boss", false)))
	var wb3 := WB.new(21, "MOYEN", {"profil_special": WB.PROFIL_TOUR_DEFIS}, rng)
	check("defis is_defis", wb3.is_defis())
	check("defis endless", wb3.is_endless())
	var vague1: Array = wb3.wave(1)
	check("defis vague 1 non vide", vague1.size() >= 1)
	check("defis modificateur random appliqué", not wb3.modifier(1).is_empty())
	check("defis modificateur a pv/atk", wb3.modifier(1).has("pv") and wb3.modifier(1).has("atk"))
	var wb4 := WB.new(100, "MOYEN", {"profil_special": WB.PROFIL_BOSS_TOUR}, rng)
	check("boss tour is_tower_boss", wb4.is_tower_boss())
	var vague_boss: Array = wb4.wave(1)
	check("boss tour Gardien du vide", vague_boss.size() == 1 and str(vague_boss[0].get("name", "")).contains("Gardien du vide"))
	check("boss tour sprite void", str(vague_boss[0].get("sprite", "")).contains("Boss/boss_10_the_void"))
	var wb5 := WB.new(100, "MOYEN", {"profil_special": WB.PROFIL_BOSS_TOUR, "boss_final": true, "total_vagues": 1}, rng)
	check("boss tour boss_final", wb5.is_boss_wave(1))
	var vb2: Array = wb5.wave(1)
	check("boss tour unité boss=true", bool(vb2[0].get("boss", false)))
	check("boss tour sprite Boss/", str(vb2[0].get("sprite", "")).begins_with("res://assets/resources/Boss/"))


func test_modificateurs_et_difficulte() -> void:
	check("MODIFICATEURS=4", WB.MODIFICATEURS.size() == 4)
	var enrages: Dictionary = WB.MODIFICATEURS[0]
	check("ENNEMIS_ENRAGES atk=1.3", absf(float(enrages.get("atk", 1.0)) - 1.3) < 0.001)
	check("ajuster_hp FACILE 1000=820", CD.ajuster_hp("FACILE", 1000) == 820)
	check("ajuster_attaque INFERNAL 100=345", CD.ajuster_attaque("INFERNAL", 100) == 345)
	check("ajuster_vitesse DEMONIAQUE 50=78", CD.ajuster_vitesse("DEMONIAQUE", 50) == 78)
	check("ajuster_niveau CRUEL 1=16", CD.ajuster_niveau("CRUEL", 1) == 16)


func test_butin() -> void:
	var loot1: Array = CR.loot_table(1, true)
	check("loot s1 boss=3", loot1.size() == 3)
	var loot10: Array = CR.loot_table(10, false)
	check("loot s10 normal=3", loot10.size() == 3)
	check("loot s10 boss galactite", str(loot_table_boss(10)[2].get("item_id", "")) == "fragment_galactite")
	var loot3: Array = CR.loot_table(3, false)
	check("loot s3=3", loot3.size() == 3)


func loot_table_boss(sector: int) -> Array:
	return CR.loot_table(sector, true)


func test_progression_lecture() -> void:
	check("etage 1 debloque MOYEN", PC.est_etage_campagne_debloque(1, "MOYEN"))
	check("difficulte FACILE debloquee", PC.est_difficulte_campagne_debloquee("FACILE"))
	check("fragments count>=0", PC.get_fragments_gravite_campagne() >= 0)
	check("boss tour bool", PC.est_boss_tour_campagne_vaincu() is bool)
	check("niveau debloque p1>=1", PC.niveau_debloque(1) >= 1)
	check("etoiles planete>=0", PC.etoiles_planete(1) >= 0)
	check("etoiles total>=0", PC.etoiles_total() >= 0)
	check("secteurs missions tableau", PC.get_secteurs_missions_compagnons() is Array)
	check("etage max debloque>=2", PC.get_etage_max_debloque() >= 2)


func test_flow_equipe() -> void:
	var dispo: Array = CF.compagnons_disponibles()
	check("compagnons dispo tableau", dispo is Array)
	var fam: Dictionary = CF.familier_actif()
	check("familier actif dictionnaire", fam is Dictionary)
	var membres: Array = CF.construire_membres([])
	check("4 héros team.json", membres.size() == 4)
	check("membres is_hero", bool(membres[0].get("is_hero", false)))
	var alliees: Array = CF.unites_alliees(membres)
	check("unites=4", alliees.size() == 4)
	check("unites ont hp", int(alliees[0].get("hp", 0)) > 0)
	var hero: Dictionary = alliees[0]
	check("hero max_hp>0 via UnitClass", UnitClass.max_hp(hero) > 0)


func test_flow_combat_complet() -> void:
	var ctx_combat := CF.nouveau_combat_secteur(10, "MOYEN", [], 20240601)
	check("ctx a engine", ctx_combat.get("engine", null) != null)
	check("ctx a waves", ctx_combat.get("waves", null) != null)
	check("ctx compagnons tableau", ctx_combat.get("compagnons", []) is Array)
	var engine: Variant = ctx_combat.get("engine", null)
	var events: Array = engine.run_to_end()
	var res: Dictionary = engine.result()
	check("combat a victory", res.has("victory"))
	check("combat a members", res.has("members"))
	check("combat a stars", res.has("stars"))
	check("combat events>0", events.size() > 0)
	print("combat étage 10 : victory=", res.get("victory"), " étoiles=", res.get("stars"))
	var membres_res: Array = res.get("members", [])
	check("resultat members=4", membres_res.size() == 4)
	check("members ont max_hp", int(membres_res[0].get("max_hp", 0)) > 0)
	check("compute_stars result>=1", CD.compute_stars(membres_res, bool(res.get("victory", false))) >= 1)


func test_systeme_a_planetes() -> void:
	var membres: Array = CF.construire_membres([])
	var extra: Array = []
	for mm: Dictionary in membres:
		if bool(mm.get("is_hero", false)):
			continue
		var u: Dictionary = mm.get("unit", {})
		if not u.is_empty():
			extra.append(u)
	check("systeme A extra vide sans compagnons", extra.is_empty())
	var runner: Variant = CF.nouveau_combat_planete(1, 1, 4242)
	check("combat planète 1 niveau 1 moteur", runner != null)
