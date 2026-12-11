extends SceneTree
## Verifies the passive-refund-polish change (DNG-58), in English and Spanish:
## a. The fight panel shows a level-10+ Knight's armour with Shield Wall included (16 armor reads
##    "18/18"), while the hub keeps the base stat ("16/16") and player_state is not changed. A
##    level-9 Knight sees the same value in both places. The fight armour help names the bonus.
## b. The Mage card says Mana Shell works after each round the player attacks, and the rule
##    agrees: an attack round restores mana, a failed flee does not.
## c. The Armor help on the monster's bar leaves out the player-only energy refund sentence; the
##    player's own armour bar (hub and fight) keeps it.
## d. A round whose blocked monster attack gave energy back takes two fight log lines, the refund
##    folded into the blocked line ("Rat's Bite: bounced off your armor, +1 energy"), also after a
##    failed flee; the log row keeps the sentence for the TextWrap orphan-word layout, and on the
##    narrowest target phone the refund line of every monster's own attacks is shown in full on
##    at most FightLog.MAX_LINES_PER_ENTRY lines.
## Run: godot --headless --path . -s res://tests/verify_passive_refund_polish.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const CombatFeedback := preload("res://scripts/combat_feedback.gd")
const FightLog := preload("res://scripts/fight_log.gd")
const StatHelp := preload("res://scripts/stat_help.gd")
## Labels laid out by TextWrap (DNG-57) may hold inserted line breaks; compare their original text.
const TextWrap := preload("res://scripts/text_wrap.gd")
const MONSTERS_JSON := "res://data/monsters.json"
## Narrowest target phone (same as tests/verify_game_over_and_log_wording.gd).
const NARROW_SCREEN := Vector2i(1080, 2220)
const TEST_SAVE_PATH := "user://verify_passive_refund_polish.json"
const TEST_SETTINGS_PATH := "user://verify_passive_refund_polish.cfg"
const LOCALES := ["en", "es"]
## Base armour of the test Knight; Shield Wall adds its data amount in fights.
const KNIGHT_ARMOR := 16
## Energy the test player starts a fight with: below the maximum, so a refund has room.
const START_ENERGY := 10
## Forced d20 rolls: 1 never beats armour (blocked) and never flees.
const ROLL_BLOCKED := 1.0
## Texts each check expects, by locale.
const EXPECTED := {
	"en": {
		"mage_card": "Mana Shell, +1 mana after each round you attack (up to your maximum).",
		"armor_base": "Protection. The higher it is, the higher the d20 roll an attacker needs to hit.",
		"refund": "When it blocks a monster's attack, you recover 1 energy, up to 3 times per fight.",
		"shield_wall": "Shield Wall adds +2 armor in fights; this bar already counts it.",
		"blocked_refund": "Rat's Bite: bounced off your armor, +1 energy",
	},
	"es": {
		"mage_card": "Escudo de maná, +1 de maná después de cada ronda en la que atacás (hasta tu máximo).",
		"armor_base": "Protección. Cuanto más alta, mayor es la tirada d20 que necesita el atacante para acertarte.",
		"refund": "Cuando bloquea el ataque de un monstruo, recuperás 1 de energía, hasta 3 veces por combate.",
		"shield_wall": "Muro de escudos suma +2 de armadura en los combates; esta barra ya lo cuenta.",
		"blocked_refund": "Mordida de Rata: rebotó en tu armadura, +1 de energía",
	},
}

## Runs every check in order and stops at the first failure (exit code 1).
func _init() -> void:
	var checks: Array[Callable] = []
	for locale: String in LOCALES:
		checks.append(_check_fight_armor_includes_shield_wall.bind(locale))
		checks.append(_check_mage_card_and_rule.bind(locale))
		checks.append(_check_armor_help_by_owner.bind(locale))
		checks.append(_check_refund_folded_into_blocked_line.bind(locale))
		checks.append(_check_refund_line_fits_narrow_phone.bind(locale))
	for check: Callable in checks:
		var passed: bool = await check.call()
		if not passed:
			return
	_reset_files("en")
	TranslationServer.set_locale("en")
	print("verify_passive_refund_polish: all checks passed")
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

## Real main scene in `locale` on a new game with a player of `class_id` at `level`.
func _new_main(locale: String, class_id: String, level: int) -> Control:
	_reset_files(locale)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	await process_frame
	main._start_new_game()
	main.player_state["level"] = level
	main.player_state["selected_class"] = class_id
	return main

## Removes and frees a main scene made by _new_main().
func _free_main(main: Control) -> void:
	get_root().remove_child(main)
	main.free()

## A Rat that cannot die in these tests (armour 4, 999 life), with a single 1-damage Bite.
func _create_rat() -> Dictionary:
	return {
		"name": "Rat", "level": 1, "image": "Rat", "experience": 1,
		"life": 999, "max_life": 999, "current_life": 999,
		"armor": 4, "current_armor": 4,
		"mana": 0, "max_mana": 0, "current_mana": 0,
		"strength": 1, "current_strength": 1,
		"speed": 3, "current_speed": 3,
		"attacks": [{"name": "Bite", "damage": 1, "critical_threshold": 20, "critical_damage_percent": 100, "mana_cost": 0, "effects": []}],
	}

## Opens a new fight with a fresh Rat inside a small run, the way stepping on it does.
func _start_encounter(main: Control) -> Dictionary:
	main.player_state["in_dungeon"] = true
	main.player_state["current_energy"] = START_ENERGY
	main.dungeon = {"number_of_columns": 2, "number_of_rows": 1, "q_locations": 2, "locations": []}
	var location := {"column": 2, "row": 1, "type": "MONSTER", "visible": true, "visited": false, "content": _create_rat()}
	main.dungeon["locations"] = [{"column": 1, "row": 1, "type": "ENTRANCE", "visible": true, "visited": true, "content": {}}, location]
	main.current_location = location
	CombatRules.start_fight(location)
	main._show_monster_encounter(location)
	return location

## Text of the "current/max" value of the armour bar inside `container`.
func _armor_value(container: Control) -> String:
	return (container.get_node("ArmorStatBar/Value") as Label).text

## Taps the armour bar inside `container` (press and release on the same spot) and returns the
## description the stat help popup shows; the popup is closed again.
func _tap_armor_help(main: Control, container: Control) -> String:
	var row := container.get_node("ArmorStatBar") as Control
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = Vector2(4, 4)
		row.gui_input.emit(event)
	var text: String = TextWrap.source_text(main.stat_help_popup.description_label) if main.stat_help_popup.is_open() else ""
	main.stat_help_popup.close()
	return text

# --- checks -----------------------------------------------------------------------------

## (a) A level-10 Knight's fight panel counts Shield Wall in the armour bar, the hub does not,
## and player_state keeps the base stat. A level-9 Knight shows the base armour in the fight too.
func _check_fight_armor_includes_shield_wall(locale: String) -> bool:
	var bonus := int(CombatRules.get_player_ability("shield_wall").get(CombatRules.PASSIVE_AMOUNT_FIELD, 0))
	var main: Control = await _new_main(locale, "knight", CombatRules.CLASS_CHOICE_LEVEL)
	main.player_state["armor"] = KNIGHT_ARMOR
	main.player_state["current_armor"] = KNIGHT_ARMOR
	main._apply_player_stats()
	var base_text := "%d/%d" % [KNIGHT_ARMOR, KNIGHT_ARMOR]
	if _armor_value(main.stats_column) != base_text:
		return _fail("[%s] The hub should show the Knight's base armor %s, got %s." % [locale, base_text, _armor_value(main.stats_column)], main)
	_start_encounter(main)
	var fight_text := "%d/%d" % [KNIGHT_ARMOR + bonus, KNIGHT_ARMOR + bonus]
	if bonus <= 0 or _armor_value(main.encounter_player_stat_bars) != fight_text:
		return _fail("[%s] The fight panel should show the armor with Shield Wall %s, got %s." % [locale, fight_text, _armor_value(main.encounter_player_stat_bars)], main)
	if int(main.player_state["armor"]) != KNIGHT_ARMOR or int(main.player_state["current_armor"]) != KNIGHT_ARMOR:
		return _fail("[%s] Showing the fight armor must not change the Knight's armor stat." % locale, main)
	var fight_help := _tap_armor_help(main, main.encounter_player_stat_bars)
	var expected: Dictionary = EXPECTED[locale]
	if not fight_help.ends_with(String(expected["shield_wall"])):
		return _fail("[%s] The fight armor help should name Shield Wall's bonus (got '%s')." % [locale, fight_help], main)
	# Back on the hub the base stat is shown again, and its help does not name the fight bonus.
	main._apply_player_stats()
	if _armor_value(main.stats_column) != base_text or _tap_armor_help(main, main.stats_column).contains(String(expected["shield_wall"])):
		return _fail("[%s] The hub should keep the base armor and its plain help." % locale, main)
	# Level 9: no Shield Wall yet, the fight panel shows the base armor and plain help.
	main.player_state["level"] = CombatRules.CLASS_CHOICE_LEVEL - 1
	_start_encounter(main)
	if _armor_value(main.encounter_player_stat_bars) != base_text:
		return _fail("[%s] A level-9 Knight should see the base armor in fights, got %s." % [locale, _armor_value(main.encounter_player_stat_bars)], main)
	if _tap_armor_help(main, main.encounter_player_stat_bars).contains(String(expected["shield_wall"])):
		return _fail("[%s] Without Shield Wall the fight armor help must not mention it." % locale, main)
	_free_main(main)
	return true

## (b) The Mage card states "after each round you attack", and the rule agrees: Mana Shell
## restores mana after an attack round but not after a failed flee.
func _check_mage_card_and_rule(locale: String) -> bool:
	var main: Control = await _new_main(locale, "", CombatRules.CLASS_CHOICE_LEVEL)
	main.player_state["reserved_progression_points"] = CombatRules.LEVEL_UP_POINTS
	main.player_state["pending_level_points"] = CombatRules.LEVEL_UP_POINTS
	main._show_level_allocation_view()
	var card := TextWrap.source_text(main.class_choice_container.get_node("MageClassOption/Content/ClassDescription") as Label)
	if not card.contains(String(EXPECTED[locale]["mage_card"])):
		return _fail("[%s] The Mage card should read '%s' (got '%s')." % [locale, EXPECTED[locale]["mage_card"], card], main)
	_free_main(main)
	var mage := CombatRules.create_default_player()
	mage["level"] = CombatRules.CLASS_CHOICE_LEVEL
	mage["selected_class"] = "mage"
	CombatRules.restore_status_after_alive_exit(mage)
	mage["current_mana"] = 0
	mage["speed"] = 0
	mage["current_speed"] = 0
	var location := {"column": 2, "row": 1, "type": "MONSTER", "visible": true, "visited": false, "content": _create_rat()}
	var flee := CombatRules.attempt_flee(mage, location, ROLL_BLOCKED, ROLL_BLOCKED, ROLL_BLOCKED, 0)
	if not bool(flee.get("failed", false)) or int(mage["current_mana"]) != 0:
		return _fail("[%s] A failed flee must not trigger Mana Shell (mana %d)." % [locale, mage["current_mana"]])
	CombatRules.attack_monster(mage, location, ROLL_BLOCKED, ROLL_BLOCKED, ROLL_BLOCKED, ROLL_BLOCKED, 0, "basic_attack")
	if int(mage["current_mana"]) <= 0:
		return _fail("[%s] An attack round should trigger Mana Shell." % locale)
	return true

## (c) The monster's Armor help is the base sentence only; the player's armour help adds the
## energy refund (hub and fight panel).
func _check_armor_help_by_owner(locale: String) -> bool:
	var main: Control = await _new_main(locale, "", 1)
	var expected: Dictionary = EXPECTED[locale]
	_start_encounter(main)
	var monster_help := _tap_armor_help(main, main.monster_stat_bars)
	if monster_help != String(expected["armor_base"]):
		return _fail("[%s] The monster's Armor help should leave out the refund: '%s'." % [locale, monster_help], main)
	var player_help := _tap_armor_help(main, main.encounter_player_stat_bars)
	var player_expected := "%s %s" % [expected["armor_base"], expected["refund"]]
	if player_help != player_expected:
		return _fail("[%s] The player's fight Armor help should be '%s' (got '%s')." % [locale, player_expected, player_help], main)
	if StatHelp.get_stat_description("armor") != player_expected:
		return _fail("[%s] The shared Armor description (hub, Level Up) should keep the refund." % locale, main)
	if StatHelp.get_stat_description("armor", {StatHelp.HELP_CONTEXT_MONSTER: true}) != String(expected["armor_base"]):
		return _fail("[%s] The monster Armor description should be the base sentence only." % locale, main)
	_free_main(main)
	return true

## (d) A round with a refund takes two log lines: the player's attack and the blocked Bite with the
## refund folded in. After a failed flee the refund also rides on the blocked line.
func _check_refund_folded_into_blocked_line(locale: String) -> bool:
	var main: Control = await _new_main(locale, "", 1)
	var expected_line := String(EXPECTED[locale]["blocked_refund"])
	_start_encounter(main)
	main.next_attack_roll = ROLL_BLOCKED
	main.next_dodge_roll = ROLL_BLOCKED
	main.next_counter_roll = ROLL_BLOCKED
	main.next_player_dodge_roll = ROLL_BLOCKED
	main._fight()
	main._hide_damage_overlay()
	var entries: Array[Dictionary] = main.fight_log.entries
	if entries.size() != 2:
		return _fail("[%s] A round with a refund should take 2 log lines, got %s." % [locale, main.fight_log.get_entry_texts()], main)
	var last: Dictionary = entries[1]
	if String(last["text"]) != expected_line or String(last["outcome"]) != CombatFeedback.OUTCOME_BLOCKED:
		return _fail("[%s] The blocked line should carry the refund '%s', got %s." % [locale, expected_line, last], main)
	if CombatFeedback.energy_refund(last) != CombatRules.ARMOR_BLOCK_ENERGY_REFUND:
		return _fail("[%s] The blocked entry should record the refund for the playtest bot." % locale, main)
	if int(main.player_state["current_energy"]) != START_ENERGY - CombatRules.ENERGY_ATTACK_COST + CombatRules.ARMOR_BLOCK_ENERGY_REFUND:
		return _fail("[%s] The refund should still be given (energy %d)." % [locale, main.player_state["current_energy"]], main)
	# The log row keeps the sentence as written, so TextWrap lays it out without an orphan word.
	var newest_row := main.fight_log.get_child(main.fight_log.get_child_count() - 1) as Control
	if String(newest_row.get_meta(FightLog.SENTENCE_META, "")) != expected_line:
		return _fail("[%s] The fight log row should keep the refund sentence for its layout." % locale, main)
	# A failed flee with a blocked Bite: the flee line and the blocked line with the refund.
	var location := {"column": 2, "row": 1, "type": "MONSTER", "visible": true, "visited": false, "content": _create_rat()}
	var player := CombatRules.create_default_player()
	player["current_energy"] = START_ENERGY
	player["speed"] = 0
	player["current_speed"] = 0
	var flee := CombatRules.attempt_flee(player, location, ROLL_BLOCKED, ROLL_BLOCKED, ROLL_BLOCKED, 0)
	var flee_entries := CombatFeedback.entries_for_flee(flee, "Rat")
	if flee_entries.size() != 2 or String(flee_entries[1]["text"]) != expected_line:
		return _fail("[%s] A failed flee with a refund should log 2 lines ending with '%s', got %s." % [locale, expected_line, flee_entries], main)
	_free_main(main)
	return true

## (d) On the narrowest target phone, the blocked line with the refund of every attack of every
## monster in data/monsters.json (with that monster's own name, as the game shows it) is shown in
## full on at most two log lines. The longest Spanish one is "Mordida de telaraña de Araña
## gigante: rebotó en tu armadura, +1 de energía".
func _check_refund_line_fits_narrow_phone(locale: String) -> bool:
	var original_size := get_root().size
	get_root().size = NARROW_SCREEN
	await process_frame
	var main: Control = await _new_main(locale, "", 1)
	_start_encounter(main)
	var monsters: Array = JSON.parse_string(FileAccess.get_file_as_string(MONSTERS_JSON))
	var failure := ""
	for monster: Dictionary in monsters:
		for attack: Dictionary in monster["attacks"]:
			# A round whose player attack and monster reply were both blocked, with a refund.
			var result := {"monster_attack_name": attack["name"], "armor_energy_refund": CombatRules.ARMOR_BLOCK_ENERGY_REFUND}
			main.fight_log.add_entries(CombatFeedback.entries_for_attack(result, String(monster["name"]), "Strike"))
			for i in 3:
				await process_frame
			var newest := main.fight_log.get_child(main.fight_log.get_child_count() - 1) as Control
			var sentence := newest.get_node("Text") as Label
			var lines := sentence.get_line_count()
			if not newest.visible or lines > FightLog.MAX_LINES_PER_ENTRY or sentence.get_visible_line_count() < lines:
				failure = "[%s] \"%s\" should be shown in full on at most %d lines (got %d)." % [locale, sentence.text, FightLog.MAX_LINES_PER_ENTRY, lines]
				break
		if failure != "":
			break
	_free_main(main)
	get_root().size = original_size
	await process_frame
	if failure != "":
		return _fail(failure)
	return true
