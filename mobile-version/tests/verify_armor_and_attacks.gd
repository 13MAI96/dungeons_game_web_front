extends SceneTree
## Verifies the balance-tuning-3 change (DNG-39, Heavy Attack and Arcane Spark):
## 1. The data gives Heavy Attack (2 energy, no mana, double Strength bonus, ignores 10 armour) and
##    Arcane Spark (1 energy, 2 mana, ignores 10 armour) their new values; Strike and Aimed
##    Strike are unchanged.
## 2. Armour piercing lowers only the armour roll, and only against an armoured defender.
## 3. Heavy Attack deals twice Strike's damage minus 2 at every Strength.
## 4. Matchup niches (tools/attack_matchups.gd method): Heavy Attack needs the least energy
##    against armoured Giant Scorpions (level 7) and Golems (level 10), Aimed Strike against fast
##    Bats and Wasps, Strike against the Snake; for a level-10 Mage, Arcane Spark is the pick against
##    Golems and Giant Scorpions. Every attack has a share of the best mix.
## 5. The attack buttons show the piercing note ("−10 armor" / "−10 armadura") and every cost line
##    fits its half-width button (level-10 Mage, English and Spanish).
## Run: godot --headless --path . -s res://tests/verify_armor_and_attacks.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const PlaytestBot := preload("res://tools/playtest_bot.gd")
const AttackMatchups := preload("res://tools/attack_matchups.gd")
const AttackButtons := preload("res://scripts/attack_buttons.gd")
const TEST_SAVE_PATH := "user://verify_armor_and_attacks.json"
const TEST_SETTINGS_PATH := "user://verify_armor_and_attacks.cfg"
## Generated monsters per template in the matchup check (fixed seed, so the result is stable).
const MATCHUP_SAMPLES := 120
const MATCHUP_SEED := 1
## Expected values of the tuned attacks in data/player_abilities.json (DNG-39).
const EXPECTED_ATTACKS := {
	"heavy_attack": {"damage": 4, "energy_cost": 2, "mana_cost": 0, "armor_piercing": 10, "strength_bonus_multiplier": 2},
	"arcane_spark": {"damage": 2, "energy_cost": 1, "mana_cost": 2, "armor_piercing": 10, "strength_bonus_multiplier": 1},
	"basic_attack": {"damage": 3, "energy_cost": 1, "mana_cost": 0, "armor_piercing": 0, "strength_bonus_multiplier": 1},
	"aimed_strike": {"damage": 2, "energy_cost": 1, "mana_cost": 0, "armor_piercing": 0, "strength_bonus_multiplier": 1},
}

func _init() -> void:
	_reset_files()
	SettingsStore.save_locale("en", TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)
	var checks: Array[Callable] = [
		_check_attack_data,
		_check_armor_piercing_rule,
		_check_heavy_attack_damage_scales,
		_check_matchup_niches,
		_check_mage_matchup_niche,
		_check_buttons_show_piercing_and_fit,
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

func _fail(message: String) -> bool:
	push_error(message)
	TranslationServer.set_locale("en")
	_reset_files()
	quit(1)
	return false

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

## Player of `level` (default stats) with `class_id` chosen ("" for none).
func _player(level: int, class_id: String = "") -> Dictionary:
	var player := CombatRules.create_default_player()
	player["level"] = level
	player["selected_class"] = class_id
	return player

## A monster with `armor` and `speed` that cannot die in these tests, with one 1-damage Bite.
func _monster(armor: int, speed: int = 3, life: int = 999) -> Dictionary:
	return {
		"name": "Golem", "level": 1, "image": "Golem", "experience": 1,
		"life": life, "max_life": life, "current_life": life,
		"armor": armor, "current_armor": armor,
		"mana": 0, "max_mana": 0, "current_mana": 0,
		"strength": 1, "current_strength": 1,
		"speed": speed, "current_speed": speed,
		"attacks": [{"name": "Bite", "damage": 1, "critical_threshold": 20, "critical_damage_percent": 100, "mana_cost": 0, "effects": []}],
	}

## Starts a game with `player` and opens an encounter with `monster` inside a small run.
func _start_encounter(main: Control, player: Dictionary, monster: Dictionary) -> Dictionary:
	main._start_new_game()
	main.player_state = player
	CombatRules.begin_dungeon_experience(main.player_state)
	main.dungeon = {"number_of_columns": 2, "number_of_rows": 1, "q_locations": 2, "locations": []}
	var location := {"column": 2, "row": 1, "type": "MONSTER", "visible": true, "visited": false, "content": monster}
	main.dungeon["locations"] = [{"column": 1, "row": 1, "type": "ENTRANCE", "visible": true, "visited": true, "content": {}}, location]
	main.current_location = location
	main._show_monster_encounter(location)
	return location

## Average expected energy per kill of each attack alone (by id) and the average share of the
## best mix's rounds per attack, over MATCHUP_SAMPLES generated monsters of `template_name`
## for `player` (the same computation as tools/attack_matchups.gd).
func _matchup(player: Dictionary, template_name: String) -> Dictionary:
	var template := {}
	for candidate: Dictionary in DungeonGenerator.get_monster_templates():
		if String(candidate["name"]) == template_name:
			template = candidate
	var attacks := CombatRules.get_unlocked_attacks(player)
	var rng := RandomNumberGenerator.new()
	rng.seed = MATCHUP_SEED
	var energy := {}
	var share := {}
	for attack: Dictionary in attacks:
		energy[attack["id"]] = 0.0
		share[attack["id"]] = 0.0
	for sample in MATCHUP_SAMPLES:
		var monster := DungeonGenerator.create_monster_from_template_for_level(template, rng, int(player["level"]))
		var rounds := AttackMatchups.expected_rounds_per_attack(player, monster, attacks)
		var total_rounds := 0.0
		for value: float in rounds:
			total_rounds += value
		for index in attacks.size():
			var single: Array[Dictionary] = [attacks[index]]
			var id := String(attacks[index]["id"])
			energy[id] = float(energy[id]) + PlaytestBot.expected_energy_to_kill(player, monster, single) / MATCHUP_SAMPLES
			share[id] = float(share[id]) + rounds[index] / total_rounds / MATCHUP_SAMPLES
	var best := ""
	for id: String in energy:
		if best == "" or float(energy[id]) < float(energy[best]):
			best = id
	return {"energy": energy, "share": share, "best": best}

# --- DNG-39: Heavy Attack and Arcane Spark ----------------------------------------------

## The tuned values are in the data (and the field helpers read them).
func _check_attack_data() -> bool:
	for attack_id: String in EXPECTED_ATTACKS:
		var attack := CombatRules.get_player_ability(attack_id)
		var expected: Dictionary = EXPECTED_ATTACKS[attack_id]
		var got := {
			"damage": int(attack.get("damage", -1)),
			"energy_cost": int(attack.get("energy_cost", -1)),
			"mana_cost": int(attack.get("mana_cost", -1)),
			"armor_piercing": CombatRules.get_armor_piercing(attack),
			"strength_bonus_multiplier": CombatRules.get_strength_bonus_multiplier(attack),
		}
		if got != expected:
			return _fail("%s should have %s, got %s." % [attack_id, expected, got])
	return true

## Piercing lowers the armour roll against an armoured monster (Strike needs 14 against armour
## 10, Heavy Attack 9), changes nothing against an unarmoured one, and never touches dodge.
func _check_armor_piercing_rule() -> bool:
	var player := _player(5)
	var strike := CombatRules.get_player_ability("basic_attack")
	var heavy := CombatRules.get_player_ability("heavy_attack")
	var armoured := _monster(10)
	var unarmoured := _monster(0)
	if CombatRules.get_required_attack_roll(player, armoured, strike) != 14 or CombatRules.get_required_attack_roll(player, armoured, heavy) != 9:
		return _fail("Against armour 10 Strike should need 14 and Heavy Attack (ignores 10) 9.")
	if CombatRules.get_required_attack_roll(player, unarmoured, heavy) != CombatRules.get_required_attack_roll(player, unarmoured, strike):
		return _fail("Against an unarmoured monster piercing should change nothing.")
	if CombatRules.get_required_dodge_roll(player, armoured, heavy) != CombatRules.get_required_dodge_roll(player, armoured, strike):
		return _fail("Piercing should not change the dodge roll.")
	# The same roll of 12: Strike is blocked by the armour, Heavy Attack gets through.
	var strike_result := CombatRules.resolve_attack(player, armoured, strike, 12.0, 1.0)
	var heavy_result := CombatRules.resolve_attack(player, armoured, heavy, 12.0, 1.0)
	if not bool(strike_result["miss"]) or not bool(heavy_result["hit"]):
		return _fail("A roll of 12 should be blocked for Strike and hit with Heavy Attack: %s %s" % [strike_result, heavy_result])
	var chances := CombatRules.get_attack_outcome_chances(player, armoured, heavy)
	if not is_equal_approx(float(chances["miss"]), 0.4):
		return _fail("The odds should use the pierced armour (Heavy Attack blocked on 1-8: 40 %%), got %s." % chances)
	# Monster attacks carry no piercing field: the player's armour counts in full.
	if CombatRules.get_armor_piercing({"name": "Bite", "damage": 1}) != 0:
		return _fail("An attack without the field should not pierce armour.")
	return true

## Heavy Attack = two Strikes minus 2 damage at every Strength, so its damage per energy keeps
## pace with Strike while levelling (a single Strength bonus fell behind: never picked).
func _check_heavy_attack_damage_scales() -> bool:
	var strike := CombatRules.get_player_ability("basic_attack")
	var heavy := CombatRules.get_player_ability("heavy_attack")
	for strength in range(3, 26):
		var strike_damage := CombatRules.get_attack_damage(strike, false, strength)
		var heavy_damage := CombatRules.get_attack_damage(heavy, false, strength)
		if heavy_damage != 2 * strike_damage - 2:
			return _fail("At Strength %d Heavy Attack should deal %d (twice Strike's %d minus 2), got %d." % [strength, 2 * strike_damage - 2, strike_damage, heavy_damage])
	# Critical: +50 % of the full damage (Strength 9: 10 -> 15).
	if CombatRules.get_attack_damage(heavy, true, 9) != 15:
		return _fail("A Heavy Attack critical at Strength 9 should deal 15, got %d." % CombatRules.get_attack_damage(heavy, true, 9))
	return true

## The bot's default build at levels 7 and 10 (no class): each attack is the best alone against
## some monsters, and all three get a share of the best mix.
func _check_matchup_niches() -> bool:
	# Monsters Heavy Attack must win per level: armour grows with the monster level.
	var heavy_monsters := {7: ["Giant Scorpion"], 10: ["Golem", "Giant Scorpion"]}
	for level: int in [7, 10]:
		var player := AttackMatchups.create_bot_player(level)
		for monster_name: String in heavy_monsters[level]:
			var result := _matchup(player, monster_name)
			if result["best"] != "heavy_attack":
				return _fail("At level %d Heavy Attack should need the least energy against %s: %s" % [level, monster_name, result])
		for monster_name: String in ["Bat", "Wasp"]:
			var result := _matchup(player, monster_name)
			if result["best"] != "aimed_strike":
				return _fail("At level %d Aimed Strike should need the least energy against %s: %s" % [level, monster_name, result])
		var snake := _matchup(player, "Snake")
		if snake["best"] != "basic_attack":
			return _fail("At level %d Strike should still be the best attack against the Snake: %s" % [level, snake])
		var golem := _matchup(player, "Golem")
		for id: String in ["basic_attack", "aimed_strike", "heavy_attack"]:
			if float(golem["share"][id]) < 0.05:
				return _fail("At level %d the best mix against the Golem should use %s sometimes: %s" % [level, id, golem])
	return true

## A level-10 Mage built like the bot: Arcane Spark is the pick against Golems and Giant
## Scorpions, and Aimed Strike stays the pick against Bats.
func _check_mage_matchup_niche() -> bool:
	var mage := AttackMatchups.create_bot_player(10, "mage")
	for monster_name: String in ["Golem", "Giant Scorpion"]:
		var result := _matchup(mage, monster_name)
		if result["best"] != "arcane_spark":
			return _fail("A level-10 Mage should need the least energy against %s with Arcane Spark: %s" % [monster_name, result])
	var bat := _matchup(mage, "Bat")
	if bat["best"] != "aimed_strike":
		return _fail("Against Bats Aimed Strike should stay the Mage's best attack: %s" % bat)
	# The bot uses Arcane Spark to finish an armoured monster while two Rests of mana stay.
	var nearly_dead := _monster(12, 1, 2)
	mage["current_mana"] = PlaytestBot.MANA_RESERVE + 2
	if PlaytestBot.choose_attack(mage, nearly_dead) != "arcane_spark":
		return _fail("The Mage bot should finish an armoured monster with Arcane Spark when it has mana to spare.")
	return true

## Level-10 Mage: Heavy Attack and Arcane Spark show their piercing note, and on a 390 px wide
## screen every cost line fits inside its half-width button, in English and Spanish.
func _check_buttons_show_piercing_and_fit() -> bool:
	var main := _new_main()
	await process_frame
	_start_encounter(main, _player(10, "mage"), _monster(5))
	var failure := ""
	var notes := {}
	for locale: String in ["en", "es"]:
		TranslationServer.set_locale(locale)
		main._apply_menu_text()
		main._update_fight_availability()
		await process_frame
		await process_frame
		notes[locale] = [main.attack_buttons.get_detail_texts("heavy_attack").back(), main.attack_buttons.get_detail_texts("arcane_spark").back()]
		for button: Button in main.attack_buttons.buttons:
			var details := button.get_node("Content/Details") as Control
			var room := button.size.x - 2 * AttackButtons.CONTENT_MARGIN
			if details.get_combined_minimum_size().x > room:
				failure = "In '%s' the cost line of %s needs %.0f px but the button has %.0f." % [locale, button.get_node("Content/NameLabel").text, details.get_combined_minimum_size().x, room]
	TranslationServer.set_locale("en")
	_free_main(main)
	if failure != "":
		return _fail(failure)
	if notes["en"] != ["−10 armor", "−10 armor"] or notes["es"] != ["−10 armadura", "−10 armadura"]:
		return _fail("Piercing notes are wrong: %s" % notes)
	return true
