extends SceneTree
## Verifies the attack-selection change (DNG-25):
## 1. The unlocked attacks follow level and class (Strike and Aimed Strike at level 1, Heavy
##    Attack from 5, Arcane Spark for a level-10 Mage), and saves from before the change load and
##    get them without any new saved field.
## 2. The encounter shows one button per unlocked attack with its name, damage and costs; a
##    single attack fills its row.
## 3. An attack that cannot be paid is disabled with a short reason inside its button
##    ("Needs 2 mana" / "Necesitás 2 de maná"), the others stay usable and no hint line appears.
## 4. Tapping an attack button uses that attack: its energy and mana cost and its damage.
## 5. Aimed Strike's accuracy bonus makes fast monsters dodge less and changes nothing else.
## 6. The playtest bot picks a sensible attack (the surest blow to finish, Strike against slow
##    monsters, mana kept for a Rest, nothing when no attack can be paid).
## 7. With four attacks (level-10 Mage, Spanish) the encounter fits 1440x3088 and 1080x2220 and
##    does not move between rounds, also when a reason appears.
## Taps wait for main.is_input_cooldown_active() to be false (DNG-9).
## Run: godot --headless --path . -s res://tests/verify_attack_selection.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const PlaytestBot := preload("res://tools/playtest_bot.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")
const TEST_SAVE_PATH := "user://verify_attack_selection.json"
const TEST_SETTINGS_PATH := "user://verify_attack_selection.cfg"
## Phone screens (physical pixels) the encounter must fit: Galaxy S23 Ultra and Pixel 3a.
const SCREEN_SIZES := [Vector2i(1440, 3088), Vector2i(1080, 2220)]
## Forced rolls [attack, dodge] for a plain hit and the monster's reply rolls for a blocked bite.
const ROLLS_HIT := [15.0, 1.0]
## The monster's bite beats the player's armour and is dodged: no damage and, unlike an armour
## block, no energy refund (DNG-37), so each round's energy change is the attack's own cost.
const ROLLS_MONSTER_DODGED := [19.0, 20.0]
## Frames a tap test waits at most for the input cooldown to run out.
const MAX_COOLDOWN_FRAMES := 600

func _init() -> void:
	_reset_files()
	SettingsStore.save_locale("en", TEST_SETTINGS_PATH)
	var checks: Array[Callable] = [
		_check_unlocked_attacks_follow_level_and_class,
		_check_old_save_gets_attacks,
		_check_one_button_per_attack,
		_check_single_attack_fills_row,
		_check_unaffordable_attack_shows_reason,
		_check_tapped_attack_is_used,
		_check_aimed_strike_accuracy,
		_check_bot_attack_choice,
		_check_layout_fits_and_stays,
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

## Ids of the attacks CombatRules unlocks for `player`, in order.
func _unlocked_ids(player: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for attack: Dictionary in CombatRules.get_unlocked_attacks(player):
		ids.append(String(attack["id"]))
	return ids

## A monster that cannot die in these tests, with one 1-damage Bite. `speed` sets its dodge.
func _create_monster(speed: int = 3, life: int = 999) -> Dictionary:
	return {
		"name": "Rat", "level": 1, "image": "Rat", "experience": 1,
		"life": life, "max_life": life, "current_life": life,
		"armor": 4, "current_armor": 4,
		"mana": 0, "max_mana": 0, "current_mana": 0,
		"strength": 1, "current_strength": 1,
		"speed": speed, "current_speed": speed,
		"attacks": [{"name": "Bite", "damage": 1, "critical_threshold": 20, "critical_damage_percent": 100, "mana_cost": 0, "effects": []}],
	}

## Starts a game with `player` and opens an encounter with `monster` inside a small run.
func _start_encounter(main: Control, player: Dictionary, monster: Dictionary) -> void:
	main._start_new_game()
	main.player_state = player
	CombatRules.begin_dungeon_experience(main.player_state)
	main.dungeon = {"number_of_columns": 2, "number_of_rows": 1, "q_locations": 2, "locations": []}
	var location := {"column": 2, "row": 1, "type": "MONSTER", "visible": true, "visited": false, "content": monster}
	main.dungeon["locations"] = [{"column": 1, "row": 1, "type": "ENTRANCE", "visible": true, "visited": true, "content": {}}, location]
	main.current_location = location
	main._show_monster_encounter(location)

## Forces the next round: the player's attack hits and the player dodges the monster's bite.
func _force_hit_round(main: Control) -> void:
	main.next_attack_roll = ROLLS_HIT[0]
	main.next_dodge_roll = ROLLS_HIT[1]
	main.next_counter_roll = ROLLS_MONSTER_DODGED[0]
	main.next_player_dodge_roll = ROLLS_MONSTER_DODGED[1]

## Sends a real tap (press and release) at the centre of `control`.
func _tap(control: Control) -> void:
	var position := control.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = position
		event.global_position = position
		get_root().push_input(event, true)

## Waits until taps are accepted again after the last screen change (DNG-9).
func _wait_for_input(main: Control) -> void:
	for frame in MAX_COOLDOWN_FRAMES:
		if not main.is_input_cooldown_active():
			return
		await process_frame

## Cost line texts and reason of the button of `attack_id`.
func _button_state(main: Control, attack_id: String) -> Dictionary:
	var button: Button = main.attack_buttons.get_button(attack_id)
	return {
		"exists": button != null,
		"disabled": button != null and button.disabled,
		"details": main.attack_buttons.get_detail_texts(attack_id),
		"reason": main.attack_buttons.get_reason(attack_id),
		"name": (button.get_node("Content/NameLabel") as Label).text if button != null else "",
	}

# --- checks -----------------------------------------------------------------------------

## Level 1 has a real choice; Heavy Attack joins at 5 and Arcane Spark only for a level-10 Mage.
func _check_unlocked_attacks_follow_level_and_class() -> bool:
	var expected := {
		1: ["basic_attack", "aimed_strike"],
		5: ["basic_attack", "aimed_strike", "heavy_attack"],
	}
	for level: int in expected:
		if _unlocked_ids(_player(level)) != Array(expected[level], TYPE_STRING, "", null):
			return _fail("Level %d should unlock %s, got %s." % [level, expected[level], _unlocked_ids(_player(level))])
	if _unlocked_ids(_player(10, "mage")) != ["basic_attack", "aimed_strike", "heavy_attack", "arcane_spark"]:
		return _fail("A level-10 Mage should also unlock Arcane Spark, got %s." % [_unlocked_ids(_player(10, "mage"))])
	if _unlocked_ids(_player(10, "knight")).has("arcane_spark"):
		return _fail("Arcane Spark is for Mages only.")
	# Passive and self-effect abilities (Guarded Rest, Mana Shell) are never fight buttons.
	for attack: Dictionary in CombatRules.get_unlocked_attacks(_player(10, "mage")):
		if String(attack["type"]) != CombatRules.ABILITY_TYPE_ATTACK:
			return _fail("Only attacks should be offered in a fight, got %s." % attack["id"])
	var locked: Dictionary = CombatRules.attack_monster(_player(1), {"content": _create_monster()}, 15.0, 1.0, 1.0, 1.0, -1, "heavy_attack")
	if not bool(locked["attack_unavailable"]) or bool(locked["hit"]):
		return _fail("A locked attack must not be usable: %s" % locked)
	return true

## A save written before DNG-25 (only Strike stored in "attacks") loads, offers every attack the
## level unlocks, and the selection adds nothing to the saved player.
func _check_old_save_gets_attacks() -> bool:
	var old_player := CombatRules.create_default_player()
	old_player["level"] = 5
	old_player["attacks"] = [{"id": "basic_attack", "name": "Strike", "type": "attack", "damage": 3, "energy_cost": 1, "mana_cost": 0}]
	var saved_keys := old_player.keys()
	saved_keys.sort()
	if not SaveGame.save_player(old_player, TEST_SAVE_PATH):
		return _fail("The old-format save should be written.")
	var main := _new_main()
	await process_frame
	main._load_game()
	var ids := _unlocked_ids(main.player_state)
	var loaded_keys: Array = main.player_state.keys()
	loaded_keys.sort()
	main._persist_player_state()
	var reloaded := SaveGame.load_player(CombatRules.create_default_player(), TEST_SAVE_PATH)
	_free_main(main)
	SaveGame.delete_save(TEST_SAVE_PATH)
	if ids != ["basic_attack", "aimed_strike", "heavy_attack"]:
		return _fail("An old level-5 save should get Strike, Aimed Strike and Heavy Attack, got %s." % [ids])
	if loaded_keys != saved_keys:
		return _fail("Attack selection should not add saved fields: %s -> %s" % [saved_keys, loaded_keys])
	if not bool(reloaded.get("success", false)):
		return _fail("The save should still load after being written again.")
	return true

## One button per unlocked attack, in order, each with its name and its damage / energy / mana
## numbers; the first one is the encounter's Fight button. Names and notes are translated.
func _check_one_button_per_attack() -> bool:
	var main := _new_main()
	await process_frame
	_start_encounter(main, _player(10, "mage"), _create_monster())
	var ids: Array[String] = main.attack_buttons.attack_ids
	var strike := _button_state(main, "basic_attack")
	var aimed := _button_state(main, "aimed_strike")
	var heavy := _button_state(main, "heavy_attack")
	var spark := _button_state(main, "arcane_spark")
	var first_is_fight: bool = main.attack_buttons.get_button("basic_attack") == main.fight_button
	var row_count: int = main.attack_buttons.get_child_count()
	var too_small := ""
	for button: Button in main.attack_buttons.buttons:
		if button.get_combined_minimum_size().y < UiTheme.BUTTON_HEIGHT:
			too_small = button.name
	TranslationServer.set_locale("es")
	main._apply_menu_text()
	var spanish_aimed := _button_state(main, "aimed_strike")
	var spanish_strike := _button_state(main, "basic_attack")
	TranslationServer.set_locale("en")
	_free_main(main)
	if ids != ["basic_attack", "aimed_strike", "heavy_attack", "arcane_spark"] or row_count != 2:
		return _fail("A level-10 Mage should see four attack buttons in two rows, got %s in %d rows." % [ids, row_count])
	if not first_is_fight:
		return _fail("The first attack button should be the encounter's Fight button.")
	if too_small != "":
		return _fail("Attack button %s should be at least %d px tall." % [too_small, UiTheme.BUTTON_HEIGHT])
	if strike["name"] != "Strike" or strike["details"] != ["3", "1"]:
		return _fail("Strike should show 3 damage and 1 energy, got %s." % strike)
	if aimed["name"] != "Aimed Strike" or aimed["details"] != ["2", "1", "−25% dodge"]:
		return _fail("Aimed Strike should show 2 damage, 1 energy and its accuracy note, got %s." % aimed)
	# Heavy Attack costs no mana (DNG-39), so its mana pair is hidden and its piercing note shows.
	if heavy["details"] != ["4", "2", "−10 armor"] or spark["details"] != ["2", "1", "2", "−10 armor"]:
		return _fail("Heavy Attack and Arcane Spark should show damage, energy, mana and armour piercing, got %s %s." % [heavy, spark])
	if spanish_strike["name"] != "Golpe" or spanish_aimed["name"] != "Golpe certero" or spanish_aimed["details"] != ["2", "1", "−25% esquiva"]:
		return _fail("Spanish attack buttons are wrong: %s %s." % [spanish_strike, spanish_aimed])
	return true

## With a single attack the screen stays simple: one wide button, as wide as its row.
func _check_single_attack_fills_row() -> bool:
	var main := _new_main()
	await process_frame
	_start_encounter(main, _player(1), _create_monster())
	var only_strike: Array[Dictionary] = [{"id": "basic_attack", "name": "Strike", "damage": 3, "energy_cost": 1, "mana_cost": 0}]
	main.attack_buttons.set_options(only_strike)
	await process_frame
	await process_frame
	var buttons: Array[Button] = main.attack_buttons.buttons
	var row_width: float = (main.attack_buttons.get_child(0) as Control).size.x
	var button_width: float = buttons[0].size.x
	var button_count := buttons.size()
	_free_main(main)
	if button_count != 1 or absf(button_width - row_width) > 1.0:
		return _fail("A single attack should be one button filling its row (%d buttons, %.0f of %.0f px)." % [button_count, button_width, row_width])
	return true

## Arcane Spark without enough mana (or Heavy Attack without enough energy) is disabled with its
## reason inside the button; Strike and Aimed Strike stay usable, the hint line stays hidden, and
## tapping it does nothing.
func _check_unaffordable_attack_shows_reason() -> bool:
	var main := _new_main()
	await process_frame
	var player := _player(10, "mage")
	player["current_mana"] = 1
	_start_encounter(main, player, _create_monster())
	var spark := _button_state(main, "arcane_spark")
	var strike := _button_state(main, "basic_attack")
	var aimed := _button_state(main, "aimed_strike")
	var hint_visible: bool = main.encounter_feedback.visible
	await _wait_for_input(main)
	var energy_before := int(main.player_state["current_energy"])
	_tap(main.attack_buttons.get_button("arcane_spark"))
	await process_frame
	var energy_after := int(main.player_state["current_energy"])
	TranslationServer.set_locale("es")
	main._apply_menu_text()
	var spanish_mana_reason := String(_button_state(main, "arcane_spark")["reason"])
	main.player_state["current_mana"] = 10
	main.player_state["current_energy"] = 1
	main._update_fight_availability()
	var spanish_energy_reason := String(_button_state(main, "heavy_attack")["reason"])
	TranslationServer.set_locale("en")
	main._apply_menu_text()
	var energy_reason := String(_button_state(main, "heavy_attack")["reason"])
	_free_main(main)
	if not spark["disabled"] or spark["reason"] != "Needs 2 mana":
		return _fail("Arcane Spark with 1 mana should be disabled with 'Needs 2 mana', got %s." % spark)
	if strike["disabled"] or aimed["disabled"] or strike["reason"] != "" or hint_visible:
		return _fail("Strike and Aimed Strike should stay usable and no hint should show while one attack is affordable.")
	if energy_after != energy_before:
		return _fail("Tapping a disabled attack should do nothing.")
	if spanish_mana_reason != "Necesitás 2 de maná" or spanish_energy_reason != "Necesitás 2 de energía" or energy_reason != "Needs 2 energy":
		return _fail("Reasons are wrong: '%s' / '%s' / '%s'." % [spanish_mana_reason, spanish_energy_reason, energy_reason])
	return true

## Tapping Aimed Strike, then Heavy Attack, spends each one's cost and deals each one's damage;
## the fight log names the attack used, on a hit ("Your Aimed Strike: 2 damage to Rat", DNG-40,
## DNG-49) and when blocked ("Your Aimed Strike: bounced off Rat's armor").
func _check_tapped_attack_is_used() -> bool:
	var main := _new_main()
	await process_frame
	_start_encounter(main, _player(5), _create_monster())
	var monster: Dictionary = main.active_monster_location["content"]
	var results: Array[Dictionary] = []
	# [attack id, player attack roll]: 15 hits the Rat's armour, 1 is blocked by it.
	for step: Array in [["aimed_strike", 15.0], ["heavy_attack", 15.0], ["aimed_strike", 1.0]]:
		var before := {"life": int(monster["current_life"]), "energy": int(main.player_state["current_energy"]), "mana": int(main.player_state["current_mana"])}
		_force_hit_round(main)
		main.next_attack_roll = float(step[1])
		await _wait_for_input(main)
		_tap(main.attack_buttons.get_button(String(step[0])))
		await process_frame
		var entries: Array[Dictionary] = main.fight_log.entries
		results.append({
			"damage": before["life"] - int(monster["current_life"]),
			"energy": before["energy"] - int(main.player_state["current_energy"]),
			"mana": before["mana"] - int(main.player_state["current_mana"]),
			"log": String(entries[entries.size() - 2]["text"]) if entries.size() >= 2 else "",
		})
	_free_main(main)
	var expected := [
		{"damage": 2, "energy": 1, "mana": 0, "log": "Your Aimed Strike: 2 damage to Rat"},
		{"damage": 4, "energy": 2, "mana": 0, "log": "Your Heavy Attack: 4 damage to Rat"},
		{"damage": 0, "energy": 1, "mana": 0, "log": "Your Aimed Strike: bounced off Rat's armor"},
	]
	for index in expected.size():
		var wanted: Dictionary = expected[index]
		var got: Dictionary = results[index]
		if got != wanted:
			return _fail("Tapped attack %d should give %s, got %s." % [index + 1, wanted, got])
	return true

## Aimed Strike's accuracy bonus raises the dodge roll a fast monster needs (it dodges Strike
## on a 15, Aimed Strike only on a 20) and changes nothing against armour or slow monsters.
func _check_aimed_strike_accuracy() -> bool:
	var player := _player(1)
	var strike := CombatRules.get_player_ability("basic_attack")
	var aimed := CombatRules.get_player_ability("aimed_strike")
	if not (int(aimed["damage"]) < int(strike["damage"]) and int(aimed["energy_cost"]) == int(strike["energy_cost"]) and CombatRules.get_accuracy_bonus(aimed) > 0):
		return _fail("Aimed Strike should deal less damage than Strike for the same energy, with an accuracy bonus.")
	var fast := _create_monster(12)  # Wasp speed: dodges Strike on 15+.
	var slow := _create_monster(1)
	if CombatRules.get_required_dodge_roll(player, fast, strike) != 15 or CombatRules.get_required_dodge_roll(player, fast, aimed) != 20:
		return _fail("Against a fast monster Aimed Strike should only be dodged on a 20 (Strike on 15+).")
	if CombatRules.get_required_dodge_roll(player, slow, aimed) != CombatRules.get_required_dodge_roll(player, slow, strike):
		return _fail("Against a slow monster the accuracy bonus should change nothing.")
	# The same rolls: Strike is dodged on a 17, Aimed Strike lands.
	var strike_result := CombatRules.resolve_attack(player, fast, strike, 15.0, 17.0)
	var aimed_result := CombatRules.resolve_attack(player, fast, aimed, 15.0, 17.0)
	if not bool(strike_result["dodged"]) or not bool(aimed_result["hit"]):
		return _fail("A dodge roll of 17 should dodge Strike but not Aimed Strike: %s %s" % [strike_result, aimed_result])
	var strike_chances := CombatRules.get_attack_outcome_chances(player, fast, strike)
	var aimed_chances := CombatRules.get_attack_outcome_chances(player, fast, aimed)
	if not is_equal_approx(float(strike_chances["miss"]), float(aimed_chances["miss"])) or float(aimed_chances["dodged"]) >= float(strike_chances["dodged"]):
		return _fail("Accuracy should lower only the dodge chance: %s vs %s" % [strike_chances, aimed_chances])
	var total := 0.0
	for key: String in aimed_chances:
		total += float(aimed_chances[key])
	if not is_equal_approx(total, 1.0):
		return _fail("Outcome chances should add up to 1, got %.3f." % total)
	return true

## The playtest bot finishes a fast monster with the surer Aimed Strike, uses Strike against a
## slow sturdy one, keeps mana for a Rest, and has no attack when none can be paid.
func _check_bot_attack_choice() -> bool:
	var player := _player(1)
	var finishing := PlaytestBot.choose_attack(player, _create_monster(12, 2))
	var sturdy_slow := PlaytestBot.choose_attack(player, _create_monster(1, 40))
	var mage := _player(10, "mage")
	mage["current_mana"] = 20
	# Arcane Spark ignores 10 armour (DNG-39): the surest one-energy blow to finish a heavily
	# armoured monster.
	var armoured := _create_monster(1, 2)
	armoured["armor"] = 12
	armoured["current_armor"] = 12
	var with_mana := PlaytestBot.choose_attack(mage, armoured)
	mage["current_mana"] = PlaytestBot.MANA_RESERVE + 1  # Arcane Spark would eat the Rest mana.
	var keeping_rest := PlaytestBot.choose_attack(mage, armoured)
	player["current_energy"] = 0
	var exhausted := PlaytestBot.choose_attack(player, _create_monster())
	if finishing != "aimed_strike":
		return _fail("With 2 life left on a fast monster the bot should finish with Aimed Strike, got %s." % finishing)
	if sturdy_slow != "basic_attack":
		return _fail("Against a slow sturdy monster the bot should use Strike, got %s." % sturdy_slow)
	if with_mana != "arcane_spark" or keeping_rest == "arcane_spark":
		return _fail("A Mage bot should use Arcane Spark only while mana for a Rest is left (%s, %s)." % [with_mana, keeping_rest])
	if exhausted != "":
		return _fail("With no energy the bot should have no attack, got %s." % exhausted)
	return true

## Level-10 Mage in Spanish (four buttons, longest names): on both phones the log sits between
## the fighters and the buttons, everything is on screen, and nothing moves between rounds,
## also when Arcane Spark runs out of mana and shows its reason.
func _check_layout_fits_and_stays() -> bool:
	SettingsStore.save_locale("es", TEST_SETTINGS_PATH)
	var main := _new_main()
	await process_frame
	var player := _player(10, "mage")
	player["current_mana"] = 2  # One Arcane Spark, then its reason appears.
	# Maximum mana 1: Mana Shell (DNG-56, +1 mana per round) refills at most to 1, so the second
	# Arcane Spark stays unaffordable and its reason shows.
	player["mana"] = 1
	player["current_energy"] = 99
	_start_encounter(main, player, _create_monster())
	var original_size := get_root().size
	var failure := ""
	for screen_size: Vector2i in SCREEN_SIZES:
		get_root().size = screen_size
		await process_frame
		await process_frame
		var before := _encounter_rects(main)
		var viewport_height: float = main.get_viewport_rect().size.y
		var last_button: Rect2 = (before["buttons"] as Array).back()
		if (before["flee"] as Rect2).end.y > viewport_height:
			failure = "On %s the Flee button should stay on screen." % screen_size
		elif (before["log"] as Rect2).end.y > (before["buttons"][0] as Rect2).position.y or last_button.end.y > (before["flee"] as Rect2).position.y:
			failure = "On %s the log, the attack buttons and Flee should not overlap." % screen_size
		elif (before["player"] as Rect2).end.y > (before["log"] as Rect2).position.y:
			failure = "On %s the fight log should not overlap the player panel." % screen_size
		if failure != "":
			break
		for round_index in 2:
			_force_hit_round(main)
			main._fight("arcane_spark" if round_index == 0 else "basic_attack")
			await process_frame
			await process_frame
			if _encounter_rects(main) != before:
				failure = "On %s the encounter layout moved after round %d." % [screen_size, round_index + 1]
				break
		if failure == "" and String(_button_state(main, "arcane_spark")["reason"]) != "Necesitás 2 de maná":
			failure = "Arcane Spark should show its mana reason after spending the mana."
		if failure != "":
			break
		main.player_state["current_mana"] = 2
		main._update_fight_availability()
	get_root().size = original_size
	_free_main(main)
	SettingsStore.save_locale("en", TEST_SETTINGS_PATH)
	TranslationServer.set_locale("en")
	if failure != "":
		return _fail(failure)
	return true

## Global rects of the encounter parts that must not move: player panel, fight log, every attack
## button and Flee.
func _encounter_rects(main: Control) -> Dictionary:
	var buttons: Array[Rect2] = []
	for button: Button in main.attack_buttons.buttons:
		buttons.append(button.get_global_rect())
	return {
		"player": main.encounter_player_stat_bars.get_global_rect(),
		"portrait": main.encounter_player_asset.get_global_rect(),
		"log": main.fight_log.get_global_rect(),
		"buttons": buttons,
		"flee": main.flee_button.get_global_rect(),
	}
