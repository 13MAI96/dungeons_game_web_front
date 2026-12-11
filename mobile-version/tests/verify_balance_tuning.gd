extends SceneTree
## Verifies the balance-tuning-2 change (DNG-26, DNG-27, DNG-28, DNG-32):
## - level 1 ends at 70 XP while later thresholds stay at level x 100, and old saves pick up the
##   new threshold on load;
## - each Armor point gives +2 armor before a class (classes: Mage 1, Thief 2, Knight 4) and the
##   Level Up guide states it;
## - monsters of levels 5 to 9 get 3.5 scaling points per level (2.75 until the 2026-12-07
##   difficulty-retune), levels 4 and 10 keep 2;
## - difficulty-retune: every dungeon of player levels 1-4 has a sanctuary, from level 5 about
##   half of them do, and the how-to-play page states both numbers;
## - a successful treasure grants 12 run XP and some energy, and both treasure results
##   state their numbers in English and Spanish.
## Run: godot --headless --path . -s res://tests/verify_balance_tuning.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const Tutorial := preload("res://scripts/tutorial.gd")
const TEST_SAVE_PATH := "user://verify_balance_tuning.json"
const TEST_SETTINGS_PATH := "user://verify_balance_tuning.cfg"
## Scaling points a monster of each level must receive: floor((level - 1) x rate), with rate
## 3.5 for levels 5 to 9 and 2 otherwise.
const EXPECTED_MONSTER_POINTS := {1: 0, 4: 6, 5: 14, 7: 21, 9: 28, 10: 18, 12: 22}
## Sanctuary chance (percent) per player level: always below level 5, then 50 % (difficulty-retune).
const EXPECTED_SANCTUARY_CHANCE := {1: 100, 4: 100, 5: 50, 9: 50, 10: 50, 20: 50}
## Dungeons generated per level when counting how many have a sanctuary.
const SANCTUARY_SAMPLE_DUNGEONS := 200
## Armor gained per allocated point for each class id ("" = no class yet).
const EXPECTED_ARMOR_GROWTH := {"": 2, "mage": 1, "thief": 2, "knight": 4}
## Run XP a successful treasure grants at every level.
const EXPECTED_TREASURE_XP := 12

func _init() -> void:
	_reset_files()
	SettingsStore.save_locale("en", TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)
	var checks: Array[Callable] = [
		_check_experience_thresholds,
		_check_old_save_threshold_is_updated,
		_check_armor_growth_per_point,
		_check_level_up_guide_shows_armor_growth,
		_check_monster_scaling_points,
		_check_generated_monster_points,
		_check_sanctuary_chance,
		_check_generated_sanctuary_share,
		_check_tutorial_states_sanctuary_chance,
		_check_treasure_success_reward,
		_check_treasure_trap,
		_check_treasure_messages,
	]
	for check: Callable in checks:
		var passed: bool = await check.call()
		if not passed:
			return
	_reset_files()
	quit(0)

# --- helpers ----------------------------------------------------------------------------

func _reset_files() -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)

## Instantiates the real main scene with test-only save and settings paths.
func _new_main() -> Control:
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	return main

func _free_main(main: Control) -> void:
	get_root().remove_child(main)
	main.free()

func _fail(message: String) -> bool:
	push_error(message)
	quit(1)
	return false

## An unvisited quest (treasure) location.
func _quest_location() -> Dictionary:
	return {"type": DungeonGenerator.LOCATION_QUEST, "column": 1, "row": 1, "visited": false, "content": {}}

# --- DNG-26: faster first level ---------------------------------------------------------

func _check_experience_thresholds() -> bool:
	if CombatRules.get_experience_threshold(1) != 70:
		return _fail("Level 1 should end at 70 XP (got %d)." % CombatRules.get_experience_threshold(1))
	for level: int in [2, 3, 5, 10]:
		if CombatRules.get_experience_threshold(level) != level * 100:
			return _fail("Level %d should still end at %d XP." % [level, level * 100])
	if CombatRules.get_experience_threshold(11) != 1111:
		return _fail("Thresholds after level 10 should not change (level 11 = 1111).")
	var player := CombatRules.create_default_player()
	if int(player["experience_next_level"]) != 70:
		return _fail("A new player should need 70 XP for level 2.")
	player["current_experience"] = 70
	var converted := CombatRules.convert_available_level_ups(player)
	if int(converted["converted_levels"]) != 1 or int(player["level"]) != 2 or int(player["experience_next_level"]) != 200:
		return _fail("70 XP should reach level 2, and level 2 should then end at 200 XP.")
	return true

func _check_old_save_threshold_is_updated() -> bool:
	# A level-1 save written with the old rule stores "experience_next_level": 100.
	var player := CombatRules.create_default_player()
	player["experience_next_level"] = 100
	player["current_experience"] = 80
	player["reserved_progression_points"] = 0
	player["pending_level_points"] = 0
	if not SaveGame.save_player(player, TEST_SAVE_PATH):
		return _fail("Could not write the old-format test save.")
	var main := _new_main()
	await process_frame
	main._load_game()
	var threshold := int(main.player_state["experience_next_level"])
	var available := bool(main.player_state["level_up_available"])
	_free_main(main)
	SaveGame.delete_save(TEST_SAVE_PATH)
	if threshold != 70 or not available:
		return _fail("Loading an old level-1 save should use the 70 XP threshold and offer the level-up (got %d)." % threshold)
	return true

# --- DNG-27: Armor worth more per point -------------------------------------------------

func _check_armor_growth_per_point() -> bool:
	for class_id: String in EXPECTED_ARMOR_GROWTH:
		var player := CombatRules.create_default_player()
		player["selected_class"] = class_id
		var growth := CombatRules.get_stat_growth_for_player(player, "armor")
		if growth != int(EXPECTED_ARMOR_GROWTH[class_id]):
			return _fail("Armor growth for class '%s' should be %d (got %d)." % [class_id, EXPECTED_ARMOR_GROWTH[class_id], growth])
	var hero := CombatRules.create_default_player()
	var armor_before := int(hero["armor"])
	var result := CombatRules.confirm_level_allocation(hero, {"armor": 2})
	if not bool(result["confirmed"]) or int(hero["armor"]) != armor_before + 4 or int(hero["current_armor"]) != armor_before + 4:
		return _fail("Two Armor points should add +4 armor before a class is chosen.")
	if int(CombatRules.STAT_GROWTH["speed"]) != 1 or int(CombatRules.STAT_GROWTH["strength"]) != 1:
		return _fail("Only Armor changes: Speed and Strength stay at +1 per point.")
	if int(DungeonGenerator.STAT_GROWTH["armor"]) != 1:
		return _fail("Monster armor scaling should stay at +1 per point.")
	return true

func _check_level_up_guide_shows_armor_growth() -> bool:
	var main := _new_main()
	await process_frame
	main._start_new_game()
	main._show_level_allocation_view()
	await process_frame
	var found := false
	for label: Label in main.level_allocation_view.find_children("*", "Label", true, false):
		if label.text.begins_with("Armor:") and label.text.contains("+2 per point"):
			found = true
	_free_main(main)
	SaveGame.delete_save(TEST_SAVE_PATH)
	if not found:
		return _fail("The Level Up guide should say 'Armor: +2 per point'.")
	return true

# --- difficulty-retune: fewer sanctuaries from player level 5 -------------------------------

## The sanctuary chance read by the generator and the tutorial matches the tuned values.
func _check_sanctuary_chance() -> bool:
	for level: int in EXPECTED_SANCTUARY_CHANCE:
		var chance := DungeonGenerator.get_sanctuary_chance_percent(level)
		if chance != int(EXPECTED_SANCTUARY_CHANCE[level]):
			return _fail("Dungeons for a level-%d player should have a sanctuary %d%% of the time (got %d%%)." % [level, EXPECTED_SANCTUARY_CHANCE[level], chance])
	return true

## Generates SANCTUARY_SAMPLE_DUNGEONS dungeons for levels 1, 4, 5 and 9 and counts sanctuaries:
## levels 1 and 4 always have exactly one, levels 5 and 9 have one in 35-65 % of the dungeons
## (50 % expected) and never more than one.
func _check_generated_sanctuary_share() -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for level: int in [1, 4, 5, 9]:
		var with_sanctuary := 0
		for _sample in range(SANCTUARY_SAMPLE_DUNGEONS):
			var dungeon := DungeonGenerator.create_dungeon(1, rng, level)
			var sanctuaries := 0
			for location: Dictionary in dungeon["locations"]:
				sanctuaries += int(location.get("type") == DungeonGenerator.LOCATION_SANCTUARY)
			if sanctuaries > 1:
				return _fail("A level-%d dungeon should have at most one sanctuary (got %d)." % [level, sanctuaries])
			with_sanctuary += sanctuaries
		var share := float(with_sanctuary) / SANCTUARY_SAMPLE_DUNGEONS
		if level < DungeonGenerator.SANCTUARY_CHANCE_FROM_LEVEL and with_sanctuary != SANCTUARY_SAMPLE_DUNGEONS:
			return _fail("Every level-%d dungeon should have a sanctuary (%d of %d)." % [level, with_sanctuary, SANCTUARY_SAMPLE_DUNGEONS])
		if level >= DungeonGenerator.SANCTUARY_CHANCE_FROM_LEVEL and (share < 0.35 or share > 0.65):
			return _fail("About half of the level-%d dungeons should have a sanctuary (got %.0f%%)." % [level, share * 100.0])
	return true

## The how-to-play sanctuary page states the level and the chance, in English and Spanish.
func _check_tutorial_states_sanctuary_chance() -> bool:
	var expected := {
		"en": "From level 5, only about 50% of dungeons have one.",
		"es": "Desde el nivel 5, solo alrededor del 50% de las mazmorras tiene uno.",
	}
	var arguments := Tutorial._get_body_arguments("sanctuary")
	for locale: String in expected:
		TranslationServer.set_locale(locale)
		var body := tr("TUTORIAL_SANCTUARY_BODY") % arguments
		if not body.contains(String(expected[locale])):
			TranslationServer.set_locale("en")
			return _fail("The %s sanctuary page should say \"%s\": %s" % [locale, expected[locale], body])
	TranslationServer.set_locale("en")
	return true

# --- DNG-28: harder monster levels 5 to 9 -----------------------------------------------

func _check_monster_scaling_points() -> bool:
	for level: int in EXPECTED_MONSTER_POINTS:
		var points := DungeonGenerator.get_monster_scaling_points(level)
		if points != int(EXPECTED_MONSTER_POINTS[level]):
			return _fail("A level-%d monster should get %d scaling points (got %d)." % [level, EXPECTED_MONSTER_POINTS[level], points])
	return true

## Builds monsters of fixed levels from a template and counts the points they really received
## (each stat's increase divided by its growth per point).
func _check_generated_monster_points() -> bool:
	var template := {"name": "Probe", "life": 10, "armor": 0, "mana": 0, "strength": 0, "speed": 0, "experience": 1, "image": "Rat"}
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for level: int in [4, 5, 9, 10]:
		template["level"] = level
		var monster := DungeonGenerator.create_monster_from_template_for_level(template, rng, level)
		var points := 0
		for stat: String in DungeonGenerator.STAT_GROWTH:
			var increase := int(monster[stat]) - int(template[stat])
			points += increase / int(DungeonGenerator.STAT_GROWTH[stat])
		if points != int(EXPECTED_MONSTER_POINTS[level]):
			return _fail("A generated level-%d monster should have %d scaling points (got %d)." % [level, EXPECTED_MONSTER_POINTS[level], points])
	return true

# --- DNG-32: treasures worth the risk ---------------------------------------------------

func _check_treasure_success_reward() -> bool:
	if CombatRules.QUEST_REWARD_EXPERIENCE != EXPECTED_TREASURE_XP or CombatRules.QUEST_SUCCESS_ROLL != 10:
		return _fail("A treasure should give %d run XP and keep the d20 success roll at 10." % EXPECTED_TREASURE_XP)
	var player := CombatRules.create_default_player()
	CombatRules.begin_dungeon_experience(player)
	player["current_energy"] = 10
	var result := CombatRules.resolve_quest(player, _quest_location(), float(CombatRules.QUEST_SUCCESS_ROLL))
	# 10 - 1 (cost) + 10 % of 25 rounded (3) = 12 energy; 12 run XP.
	if not bool(result["success"]) or int(result["experience_gained"]) != 12 or int(player["dungeon_experience"]) != 12:
		return _fail("A treasure should add 12 run XP.")
	if int(result["energy_restored"]) != 3 or int(player["current_energy"]) != 12:
		return _fail("A treasure should restore 10 %% of maximum energy (got %d)." % int(result["energy_restored"]))
	player["current_energy"] = int(player["energy"])
	var capped := CombatRules.resolve_quest(player, _quest_location(), 20.0)
	if int(player["current_energy"]) != int(player["energy"]) or int(capped["energy_restored"]) != 1:
		return _fail("The treasure energy refill should stop at maximum energy and report the real gain.")
	return true

func _check_treasure_trap() -> bool:
	var player := CombatRules.create_default_player()
	var result := CombatRules.resolve_quest(player, _quest_location(), float(CombatRules.QUEST_SUCCESS_ROLL - 1))
	if bool(result["success"]) or int(result["life_lost"]) != CombatRules.QUEST_FAILURE_DAMAGE or int(player["current_life"]) != 10 - CombatRules.QUEST_FAILURE_DAMAGE:
		return _fail("A d20 roll below %d should be a trap that takes %d life." % [CombatRules.QUEST_SUCCESS_ROLL, CombatRules.QUEST_FAILURE_DAMAGE])
	if int(player["dungeon_experience"]) != 0 or int(player["current_experience"]) != 0:
		return _fail("A trap should give no experience.")
	return true

func _check_treasure_messages() -> bool:
	var main := _new_main()
	await process_frame
	var success := {"success": true, "experience_gained": 12, "energy_restored": 3}
	var trap := {"success": false, "life_lost": 2}
	var english := [main.format_treasure_result(success), main.format_treasure_result(trap)]
	main._select_locale("es")
	var spanish := [main.format_treasure_result(success), main.format_treasure_result(trap)]
	main._select_locale("en")
	_free_main(main)
	var expected_english := ["Treasure! +12 run XP, +3 energy.", "It was a trap: −2 life."]
	var expected_spanish := ["¡Tesoro! +12 de XP de expedición, +3 de energía.", "Era una trampa: −2 de vida."]
	if english != expected_english:
		return _fail("English treasure messages should state the numbers: %s" % [english])
	if spanish != expected_spanish:
		return _fail("Spanish treasure messages should state the numbers: %s" % [spanish])
	return true
