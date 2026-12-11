extends SceneTree
## Verifies the class-passives change (DNG-56):
## - each level-10 passive (Mana Shell, Shield Wall, Quick Hands) is active only for its class and
##   only from its unlock level, with the amount from data/player_abilities.json;
## - Mana Shell gives +amount mana after every fight round the player attacks in, capped at maximum mana;
## - Shield Wall counts +amount armor in the fight rolls against the Knight;
## - Quick Hands gives +amount energy only when the round wins the fight, capped at maximum
##   energy, and the victory result says so ("Quick Hands: +1 energy.");
## - the class cards describe each passive (English and Spanish) and state the free bonus every
##   2 levels with the exact amounts the level-up rule gives and the next level that gives it.
## Run: godot --headless --path . -s res://tests/verify_class_passives.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const StatOrder := preload("res://scripts/stat_order.gd")
const TEST_SAVE_PATH := "user://verify_class_passives.json"
const TEST_SETTINGS_PATH := "user://verify_class_passives.cfg"
## Each class, its passive ability id and the passive's effect.
const PASSIVES := {
	"mage": {"ability": "mana_shell", "effect": CombatRules.PASSIVE_EFFECT_MANA_RECOVERY},
	"knight": {"ability": "shield_wall", "effect": CombatRules.PASSIVE_EFFECT_ARMOR_BOOST},
	"thief": {"ability": "quick_hands", "effect": CombatRules.PASSIVE_EFFECT_ENERGY_RECOVERY},
}
## Amounts the owner accepted for DNG-56 (the data must keep them unless retuned on purpose).
const EXPECTED_AMOUNTS := {"mana_shell": 1, "shield_wall": 2, "quick_hands": 1}
## d20 rolls: 1 never beats armour (blocked), 20 is always a critical hit.
const ROLL_BLOCKED := 1.0
const ROLL_CRITICAL := 20.0

## Runs every check in order and stops at the first failure (exit code 1).
func _init() -> void:
	var checks: Array[Callable] = [
		_check_data_amounts,
		_check_passives_by_class_and_level,
		_check_mana_shell_round_and_cap,
		_check_shield_wall_armor,
		_check_quick_hands_win_only_and_cap,
		_check_victory_line,
		_check_class_cards_describe_passives,
		_check_class_card_free_bonus_matches_rule,
	]
	for check: Callable in checks:
		var passed: bool = await check.call()
		if not passed:
			return
	_reset_files("en")
	TranslationServer.set_locale("en")
	print("verify_class_passives: all checks passed")
	quit(0)

# --- helpers ----------------------------------------------------------------------------

## Clears the test save and writes settings for `locale` with the tutorial already seen.
func _reset_files(locale: String) -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale(locale, TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)

## Reports the failure, frees `main` when given and ends the run with exit code 1.
func _fail(message: String, main: Control = null) -> bool:
	if main != null:
		_free_main(main)
	push_error(message)
	TranslationServer.set_locale("en")
	_reset_files("en")
	quit(1)
	return false

## Removes and frees a main scene created by a check.
func _free_main(main: Control) -> void:
	get_root().remove_child(main)
	main.free()

## Default player at `level` with class `class_id` ("" for none) and full resources.
func _player(class_id: String, level: int) -> Dictionary:
	var player := CombatRules.create_default_player()
	player["level"] = level
	player["selected_class"] = class_id
	CombatRules.restore_status_after_alive_exit(player)
	return player

## Passive amount of `ability_id` as written in the data.
func _data_amount(ability_id: String) -> int:
	return int(CombatRules.get_player_ability(ability_id).get(CombatRules.PASSIVE_AMOUNT_FIELD, -1))

## A fight location with a monster that has `life` life, no armour and one 1-damage attack.
func _monster_location(life: int) -> Dictionary:
	var monster := {"name": "Rat", "level": 1, "life": life, "current_life": life, "max_life": life, "armor": 0, "speed": 1, "strength": 1, "mana": 0, "experience": 3,
		"attacks": [{"name": "Bite", "damage": 1, "critical_threshold": 20, "critical_damage_percent": 100, "mana_cost": 0, "effects": []}]}
	return {"column": 2, "row": 1, "type": DungeonGenerator.LOCATION_MONSTER, "visible": true, "visited": false, "content": monster}

## One Strike round with forced rolls: `attack_roll` for the player, the monster's reply blocked.
func _strike(player: Dictionary, location: Dictionary, attack_roll: float) -> Dictionary:
	return CombatRules.attack_monster(player, location, attack_roll, ROLL_BLOCKED, ROLL_BLOCKED, ROLL_BLOCKED, 0, "basic_attack")

## Real main scene in `locale` on a new game with the player at `level` and class `class_id`.
func _new_main(locale: String, level: int, class_id: String) -> Control:
	_reset_files(locale)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	await process_frame
	main._start_new_game()
	main.player_state["level"] = level
	main.player_state["selected_class"] = class_id
	main.player_state["reserved_progression_points"] = CombatRules.LEVEL_UP_POINTS
	main.player_state["pending_level_points"] = CombatRules.LEVEL_UP_POINTS
	return main

## Description caption of the class card `card_name` on Level Up.
func _card_text(main: Control, card_name: String) -> String:
	return (main.class_choice_container.get_node("%s/Content/ClassDescription" % card_name) as Label).text

# --- checks -----------------------------------------------------------------------------

## The three passives carry the agreed amounts in the data, at level 10, for one class each.
func _check_data_amounts() -> bool:
	for class_id: String in PASSIVES:
		var ability_id := String(PASSIVES[class_id]["ability"])
		var ability := CombatRules.get_player_ability(ability_id)
		if _data_amount(ability_id) != int(EXPECTED_AMOUNTS[ability_id]):
			return _fail("%s should have passive_amount %d in the data (got %d)." % [ability_id, EXPECTED_AMOUNTS[ability_id], _data_amount(ability_id)])
		if int(ability.get("unlock_level", 0)) != CombatRules.CLASS_CHOICE_LEVEL or Array(ability.get("class_requirements", [])) != [class_id]:
			return _fail("%s should unlock at level 10 for the %s only." % [ability_id, class_id])
	return true

## Each passive applies from level 10 for its class only: other classes, no class and level 9 get 0.
func _check_passives_by_class_and_level() -> bool:
	for owner_class: String in PASSIVES:
		var effect := String(PASSIVES[owner_class]["effect"])
		var amount := _data_amount(String(PASSIVES[owner_class]["ability"]))
		for class_id: String in ["", "mage", "knight", "thief"]:
			for level: int in [9, 10, 15]:
				var expected := amount if class_id == owner_class and level >= CombatRules.CLASS_CHOICE_LEVEL else 0
				var got := CombatRules.get_passive_amount(_player(class_id, level), effect)
				if got != expected:
					return _fail("%s at level %d should get %d from %s (got %d)." % [class_id if class_id != "" else "no class", level, expected, effect, got])
	if CombatRules.get_passive_amount({"name": "Rat", "level": 20, "armor": 3}, CombatRules.PASSIVE_EFFECT_ARMOR_BOOST) != 0:
		return _fail("Monsters must never get a class passive.")
	return true

## Mana Shell: +1 mana after a fight round for a level-10 Mage, never above maximum mana, and
## nothing for a Knight.
func _check_mana_shell_round_and_cap() -> bool:
	var amount := _data_amount("mana_shell")
	var mage := _player("mage", 10)
	mage["current_mana"] = 2
	var result := _strike(mage, _monster_location(50), ROLL_BLOCKED)
	if int(mage["current_mana"]) != 2 + amount or int(result.get("passive_mana_restored", -1)) != amount:
		return _fail("Mana Shell should add %d mana after the round (mana %d, result %s)." % [amount, mage["current_mana"], result.get("passive_mana_restored")])
	var full_mage := _player("mage", 10)
	var full_result := _strike(full_mage, _monster_location(50), ROLL_BLOCKED)
	if int(full_mage["current_mana"]) != int(full_mage["mana"]) or int(full_result.get("passive_mana_restored", -1)) != 0:
		return _fail("Mana Shell must not raise mana above its maximum.")
	var low_mage := _player("mage", 9)
	low_mage["current_mana"] = 2
	_strike(low_mage, _monster_location(50), ROLL_BLOCKED)
	var knight := _player("knight", 10)
	knight["current_mana"] = 2
	_strike(knight, _monster_location(50), ROLL_BLOCKED)
	if int(low_mage["current_mana"]) != 2 or int(knight["current_mana"]) != 2:
		return _fail("Only a Mage from level 10 recovers mana in fight rounds.")
	return true

## Shield Wall: a level-10 Knight is as hard to hit as a classless player with 2 more armour.
func _check_shield_wall_armor() -> bool:
	var amount := _data_amount("shield_wall")
	var monster: Dictionary = _monster_location(10)["content"]
	var attack: Dictionary = monster["attacks"][0]
	var knight := _player("knight", 10)
	for armor: int in [0, 4, 6]:
		knight["current_armor"] = armor
		var plain := _player("", 10)
		plain["current_armor"] = armor + amount
		var expected := CombatRules.get_required_attack_roll(monster, plain, attack)
		if CombatRules.get_required_attack_roll(monster, knight, attack) != expected:
			return _fail("Shield Wall should count %d more armor (armor %d)." % [amount, armor])
	var thief := _player("thief", 10)
	var plain_thief := _player("", 10)
	if CombatRules.get_required_attack_roll(monster, thief, attack) != CombatRules.get_required_attack_roll(monster, plain_thief, attack):
		return _fail("Shield Wall must not apply to other classes.")
	if int(knight["armor"]) != int(_player("knight", 10)["armor"]):
		return _fail("Shield Wall must not change the armor stat itself (only fight rolls).")
	return true

## Quick Hands: +1 energy only on a won round, capped at maximum energy; nothing for a Mage.
func _check_quick_hands_win_only_and_cap() -> bool:
	var amount := _data_amount("quick_hands")
	var cost := int(CombatRules.get_player_ability("basic_attack").get("energy_cost", 1))
	var thief := _player("thief", 10)
	thief["current_energy"] = 5
	var lost := _strike(thief, _monster_location(50), ROLL_BLOCKED)
	# The monster's blocked reply may refund energy through the armor rule (DNG-37); that is not Quick Hands.
	var armor_refund := int(lost.get("armor_energy_refund", 0))
	if int(thief["current_energy"]) != 5 - cost + armor_refund or int(lost.get("passive_energy_restored", -1)) != 0:
		return _fail("Quick Hands must not give energy while the fight goes on.")
	var won := _strike(thief, _monster_location(1), ROLL_CRITICAL)
	if not bool(won["monster_defeated"]) or int(thief["current_energy"]) != 5 - 2 * cost + armor_refund + amount or int(won.get("passive_energy_restored", -1)) != amount:
		return _fail("Quick Hands should add %d energy after a won fight (energy %d)." % [amount, thief["current_energy"]])
	var capped := _player("thief", 10)
	capped["current_energy"] = int(capped["energy"])
	capped["energy"] = int(capped["energy"]) - cost  # Maximum just below the energy before the blow.
	_strike(capped, _monster_location(1), ROLL_CRITICAL)
	if int(capped["current_energy"]) > int(capped["energy"]):
		return _fail("Quick Hands must not raise energy above its maximum.")
	var mage := _player("mage", 10)
	mage["current_energy"] = 5
	_strike(mage, _monster_location(1), ROLL_CRITICAL)
	if int(mage["current_energy"]) != 5 - cost:
		return _fail("Only a Thief from level 10 recovers energy after a won fight.")
	return true

## Winning a fight as a level-10 Thief shows "Quick Hands: +1 energy." on the victory result
## (EN and ES, voseo file); a Knight's victory has no such line.
func _check_victory_line() -> bool:
	for case: Dictionary in [{"locale": "en", "class": "thief", "line": "Quick Hands: +1 energy."},
			{"locale": "es", "class": "thief", "line": "Manos rápidas: +1 de energía."},
			{"locale": "en", "class": "knight", "line": ""}]:
		var main: Control = await _new_main(String(case["locale"]), CombatRules.CLASS_CHOICE_LEVEL, String(case["class"]))
		CombatRules.begin_dungeon_experience(main.player_state)
		var locations: Array = [{"column": 1, "row": 1, "type": DungeonGenerator.LOCATION_ENTRANCE, "visible": true, "visited": true, "content": {}}]
		locations.append(_monster_location(1))
		locations.append(_monster_location(1))
		locations[2]["column"] = 3
		main.dungeon = {"number_of_columns": 3, "number_of_rows": 1, "locations": locations}
		main.current_location = main.dungeon["locations"][0]
		main.previous_location = {}
		main.active_monster_location = {}
		main._mark_visible_locations()
		main._render_map()
		main._update_direction_buttons()
		main._update_exploration_actions()
		main._show_dungeon_explore_view()
		main.player_state["current_energy"] = 10
		main.move_player("right")
		main.next_attack_roll = ROLL_CRITICAL
		main._fight()
		var message: String = main.fight_victory_message.text
		var shown: bool = main.fight_victory_modal.visible
		_free_main(main)
		if not shown:
			return _fail("The test fight should end with the victory result.")
		var line := String(case["line"])
		if line != "" and not message.contains(line):
			return _fail("The %s victory result should say '%s' (got '%s')." % [case["locale"], line, message])
		if line == "" and (message.contains("Quick Hands") or message.contains("energy.")):
			return _fail("A Knight's victory must not mention Quick Hands (got '%s')." % message)
	return true

## The class choice cards describe each passive, its amount and that it unlocks at level 10.
func _check_class_cards_describe_passives() -> bool:
	var expected := {
		"en": {
			"Mage": "Passive from level 10: Mana Shell, +%d mana after each round you attack (up to your maximum)." % _data_amount("mana_shell"),
			"Knight": "Passive from level 10: Shield Wall, +%d armor in fights." % _data_amount("shield_wall"),
			"Thief": "Passive from level 10: Quick Hands, +%d energy after every fight you win (up to your maximum)." % _data_amount("quick_hands"),
		},
		"es": {
			"Mage": "Pasiva desde el nivel 10: Escudo de maná, +%d de maná después de cada ronda en la que atacás (hasta tu máximo)." % _data_amount("mana_shell"),
			"Knight": "Pasiva desde el nivel 10: Muro de escudos, +%d de armadura en los combates." % _data_amount("shield_wall"),
			"Thief": "Pasiva desde el nivel 10: Manos rápidas, +%d de energía después de cada combate que ganás (hasta tu máximo)." % _data_amount("quick_hands"),
		},
	}
	for locale: String in expected:
		var main: Control = await _new_main(locale, CombatRules.CLASS_CHOICE_LEVEL, "")
		main._show_level_allocation_view()
		for class_name_key: String in expected[locale]:
			var text := _card_text(main, "%sClassOption" % class_name_key)
			if not text.contains(String(expected[locale][class_name_key])):
				return _fail("The %s %s card should describe its passive (got '%s')." % [locale, class_name_key, text], main)
		_free_main(main)
	# The chosen class card (Level Up after choosing) keeps the passive line.
	var chosen: Control = await _new_main("en", 12, "knight")
	chosen._show_level_allocation_view()
	var chosen_text := _card_text(chosen, "ChosenClassCard")
	if not chosen_text.contains("Shield Wall, +2 armor in fights.") or not chosen_text.contains("(next at level 14)"):
		return _fail("The chosen class card should keep the passive and the next bonus level (got '%s')." % chosen_text, chosen)
	_free_main(chosen)
	return true

## The "Every 2 levels, free" line shows exactly what the level-up rule gives: each class levels
## from 11 to 12 for real (CombatRules.convert_available_level_ups()) and the card must list the
## measured stat gains, while the odd level 11 -> nothing.
func _check_class_card_free_bonus_matches_rule() -> bool:
	var main: Control = await _new_main("en", CombatRules.CLASS_CHOICE_LEVEL, "")
	main._show_level_allocation_view()
	for class_id: String in PASSIVES:
		var gains := _measure_level_up_gains(class_id, 11)
		if not _measure_level_up_gains(class_id, 10).is_empty():
			return _fail("Reaching the odd level 11 must give the %s no free bonus." % class_id, main)
		var parts: Array[String] = []
		for stat_key: String in StatOrder.select(gains.keys()):
			parts.append("%s +%d" % [main.StatHelp.get_stat_name(stat_key), gains[stat_key]])
		var line := "Every 2 levels, free (next at level 12): %s" % " · ".join(parts)
		var text := _card_text(main, "%sClassOption" % class_id.capitalize())
		if parts.is_empty() or not text.contains(line):
			return _fail("The %s card should read '%s' like the rule gives (got '%s')." % [class_id, line, text], main)
	_free_main(main)
	return true

## Stat maxima a player of `class_id` gains by levelling up once from `from_level` with
## convert_available_level_ups() (only the automatic class bonus; points are not spent).
func _measure_level_up_gains(class_id: String, from_level: int) -> Dictionary:
	var player := _player(class_id, from_level)
	player["current_experience"] = CombatRules.get_experience_threshold(from_level)
	var before := player.duplicate(true)
	CombatRules.convert_available_level_ups(player)
	var gains := {}
	for stat_key: String in CombatRules.STAT_GROWTH:
		var gain := int(player.get(stat_key, 0)) - int(before.get(stat_key, 0))
		if gain != 0:
			gains[stat_key] = gain
	return gains
