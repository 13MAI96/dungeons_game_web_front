extends SceneTree
## Verifies the armor-block-energy-refund change (DNG-37): when the player's armour fully blocks a
## monster's attack, the player recovers CombatRules.ARMOR_BLOCK_ENERGY_REFUND energy, at most
## CombatRules.ARMOR_BLOCK_REFUNDS_PER_FIGHT times per fight.
## 1. A full block (the monster's roll does not beat the armour) refunds energy, in a fight round
##    and after a failed flee.
## 2. No refund when the attack beats the armour ("partial block": the armour raised the roll
##    needed but the attack still landed and took life), on a critical, or on a dodge.
## 3. The refunds stop at the per-fight cap and start again in the next fight (start_fight()).
## 4. The refund never raises energy above the maximum (and a refund of 0 does not use the cap).
## 5. The fight log folds the refund into the blocked attack's line (DNG-58): "Rat's Bite: bounced
##    off your armor, +1 energy" / "Mordida de Rata: rebotó en tu armadura, +1 de energía", and
##    the plain blocked line once the cap is reached.
## 6. The Armor help and the tutorial energy page explain the refund with the real numbers.
##
## Forced rolls (CombatRules.attack_monster arguments), Rat (armour 4, 999 life) vs a new player
## (armour 3, Strength 3): monster roll 1 = blocked by armour, 19 + player dodge 1 = hit,
## 20 = critical, 19 + player dodge 20 = dodged. The player's own attack is forced to roll 1
## (blocked) so the Rat always survives and replies.
## Run: godot --headless --path . -s res://tests/verify_armor_energy_refund.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const CombatFeedback := preload("res://scripts/combat_feedback.gd")
const StatHelp := preload("res://scripts/stat_help.gd")
const Tutorial := preload("res://scripts/tutorial.gd")
const TEST_SAVE_PATH := "user://verify_armor_energy_refund.json"
const TEST_SETTINGS_PATH := "user://verify_armor_energy_refund.cfg"

## Monster counterattack rolls, as [monster attack roll, player dodge roll].
const COUNTER_BLOCKED := [1.0, 1.0]
const COUNTER_HIT := [19.0, 1.0]
const COUNTER_CRITICAL := [20.0, 1.0]
const COUNTER_DODGED := [19.0, 20.0]
## The player's attack roll: always blocked by the Rat's armour, so the Rat survives every round.
const PLAYER_BLOCKED_ROLL := 1.0
## Energy the test player starts each check with: below the maximum, so a refund has room.
const START_ENERGY := 10

func _init() -> void:
	_reset_files()
	SettingsStore.save_locale("en", TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)
	var checks: Array[Callable] = [
		_check_refund_on_full_block,
		_check_no_refund_when_attack_lands,
		_check_no_refund_on_dodge,
		_check_refund_after_failed_flee,
		_check_cap_per_fight_and_reset,
		_check_never_above_max_energy,
		_check_fight_log_line,
		_check_help_and_tutorial_texts,
	]
	for check: Callable in checks:
		var passed: bool = await check.call()
		if not passed:
			return
	_reset_files()
	quit(0)

# --- helpers ----------------------------------------------------------------------------

## Deletes the test save and settings files.
func _reset_files() -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)

## Reports a failed check and ends the test with exit code 1.
func _fail(message: String) -> bool:
	push_error(message)
	TranslationServer.set_locale("en")
	_reset_files()
	quit(1)
	return false

## A new player with START_ENERGY of its maximum energy left.
func _create_player() -> Dictionary:
	var player := CombatRules.create_default_player()
	player["current_energy"] = START_ENERGY
	return player

## A Rat that cannot die in these tests, with a single 1-damage Bite.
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

## A dungeon cell holding a fresh Rat.
func _create_location() -> Dictionary:
	return {"column": 2, "row": 1, "type": "MONSTER", "visible": true, "visited": false, "content": _create_rat()}

## One fight round with Strike: the player's attack is blocked, the Rat replies with `counter`.
func _round(player: Dictionary, location: Dictionary, counter: Array) -> Dictionary:
	return CombatRules.attack_monster(player, location, PLAYER_BLOCKED_ROLL, 1.0, counter[0], counter[1], 0, "basic_attack")

## Instantiates the real main scene with test-only save and settings paths.
func _new_main() -> Control:
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	return main

## Removes and frees a main scene made by _new_main().
func _free_main(main: Control) -> void:
	get_root().remove_child(main)
	main.free()

## Opens a new fight with a fresh Rat inside a small run, the way stepping on it does.
func _start_encounter(main: Control) -> void:
	main.player_state["in_dungeon"] = true
	main.player_state["current_energy"] = START_ENERGY
	main.dungeon = {"number_of_columns": 2, "number_of_rows": 1, "q_locations": 2, "locations": []}
	var location := _create_location()
	main.dungeon["locations"] = [{"column": 1, "row": 1, "type": "ENTRANCE", "visible": true, "visited": true, "content": {}}, location]
	main.current_location = location
	CombatRules.start_fight(location)
	main._show_monster_encounter(location)

## One fight round in the real UI with the player's attack blocked and the Rat's reply `counter`.
func _fight_round(main: Control, counter: Array) -> void:
	main.next_attack_roll = PLAYER_BLOCKED_ROLL
	main.next_dodge_roll = 1.0
	main.next_counter_roll = counter[0]
	main.next_player_dodge_roll = counter[1]
	main._fight()
	main._hide_damage_overlay()

## Sentences of the fight log entries that report an armor block refund, oldest first.
func _refund_lines(main: Control) -> Array[String]:
	var lines: Array[String] = []
	for entry: Dictionary in main.fight_log.entries:
		if CombatFeedback.energy_refund(entry) > 0:
			lines.append(String(entry.get("text", "")))
	return lines

# --- checks -----------------------------------------------------------------------------

## A blocked counterattack costs the round's energy and gives ARMOR_BLOCK_ENERGY_REFUND back.
func _check_refund_on_full_block() -> bool:
	var player := _create_player()
	var location := _create_location()
	var life_before := int(player["current_life"])
	var result := _round(player, location, COUNTER_BLOCKED)
	if not bool(result["counterattack_miss"]) or bool(result["counterattack_dodged"]):
		return _fail("The forced counter roll should be blocked by armour: %s" % result)
	if not CombatRules.is_armor_block({"miss": true, "hit": false, "critical": false}):
		return _fail("An attack stopped by the armour check must count as an armour block.")
	if int(result["armor_energy_refund"]) != CombatRules.ARMOR_BLOCK_ENERGY_REFUND:
		return _fail("A full armour block should refund %d energy, got %s." % [CombatRules.ARMOR_BLOCK_ENERGY_REFUND, result["armor_energy_refund"]])
	var expected_energy := START_ENERGY - CombatRules.ENERGY_ATTACK_COST + CombatRules.ARMOR_BLOCK_ENERGY_REFUND
	if int(player["current_energy"]) != expected_energy:
		return _fail("Energy after a blocked round should be %d, got %d." % [expected_energy, player["current_energy"]])
	if int(player["current_life"]) != life_before:
		return _fail("A full armour block must not take life.")
	return true

## A counterattack that beats the armour ("partial block": the armour only raised the roll it
## needed) or a critical (bypasses armour) takes life and gives no energy back.
func _check_no_refund_when_attack_lands() -> bool:
	for counter: Array in [COUNTER_HIT, COUNTER_CRITICAL]:
		var player := _create_player()
		var location := _create_location()
		var life_before := int(player["current_life"])
		var result := _round(player, location, counter)
		if not bool(result["counterattack_hit"]) or int(player["current_life"]) >= life_before:
			return _fail("The forced counter roll %s should land and take life: %s" % [counter, result])
		if int(result["armor_energy_refund"]) != 0:
			return _fail("An attack that got past the armour must not refund energy (%s)." % [counter])
		if int(player["current_energy"]) != START_ENERGY - CombatRules.ENERGY_ATTACK_COST:
			return _fail("Energy after a landed counterattack should only lose the round's cost.")
	return true

## A dodged counterattack beat the armour and was avoided by the dodge roll: not an armour block.
func _check_no_refund_on_dodge() -> bool:
	var player := _create_player()
	var location := _create_location()
	var result := _round(player, location, COUNTER_DODGED)
	if not bool(result["counterattack_dodged"]):
		return _fail("The forced counter roll should be dodged: %s" % result)
	if int(result["armor_energy_refund"]) != 0:
		return _fail("A dodge is not an armour block and must not refund energy.")
	if CombatRules.is_armor_block({"miss": false, "hit": false, "critical": false, "dodged": true}):
		return _fail("is_armor_block() must be false for a dodge.")
	if int(player["current_energy"]) != START_ENERGY - CombatRules.ENERGY_ATTACK_COST:
		return _fail("Energy after a dodged counterattack should only lose the round's cost.")
	return true

## The monster's attack after a failed flee is a monster attack too: a full block refunds energy.
func _check_refund_after_failed_flee() -> bool:
	var player := _create_player()
	player["speed"] = 0
	player["current_speed"] = 0
	var location := _create_location()
	# Flee roll 1 with Speed 0 against the Rat's 3 fails; the Rat's Bite then rolls 1 (blocked).
	var result := CombatRules.attempt_flee(player, location, 1.0, COUNTER_BLOCKED[0], COUNTER_BLOCKED[1], 0)
	if not bool(result["failed"]) or not bool(result["counterattack_miss"]):
		return _fail("The forced flee should fail and the counterattack be blocked: %s" % result)
	if int(result["armor_energy_refund"]) != CombatRules.ARMOR_BLOCK_ENERGY_REFUND:
		return _fail("A blocked counterattack after a failed flee should refund energy.")
	var expected_energy := START_ENERGY - CombatRules.ENERGY_MOVE_COST + CombatRules.ARMOR_BLOCK_ENERGY_REFUND
	if int(player["current_energy"]) != expected_energy:
		return _fail("Energy after a failed flee with a block should be %d, got %d." % [expected_energy, player["current_energy"]])
	return true

## Only ARMOR_BLOCK_REFUNDS_PER_FIGHT blocks of one fight refund energy; start_fight() (a new
## encounter, also with the same monster after fleeing) allows them again.
func _check_cap_per_fight_and_reset() -> bool:
	var player := _create_player()
	var location := _create_location()
	var refunds: Array[int] = []
	for i in CombatRules.ARMOR_BLOCK_REFUNDS_PER_FIGHT + 2:
		refunds.append(int(_round(player, location, COUNTER_BLOCKED)["armor_energy_refund"]))
	var expected: Array[int] = []
	for i in CombatRules.ARMOR_BLOCK_REFUNDS_PER_FIGHT + 2:
		expected.append(CombatRules.ARMOR_BLOCK_ENERGY_REFUND if i < CombatRules.ARMOR_BLOCK_REFUNDS_PER_FIGHT else 0)
	if refunds != expected:
		return _fail("Refunds per blocked round should be %s (cap per fight), got %s." % [expected, refunds])
	CombatRules.start_fight(location)
	if int(_round(player, location, COUNTER_BLOCKED)["armor_energy_refund"]) != CombatRules.ARMOR_BLOCK_ENERGY_REFUND:
		return _fail("The refund cap should start again in the next fight.")
	# A different monster's fight has its own count, even without start_fight().
	var other_location := _create_location()
	if int(_round(player, other_location, COUNTER_BLOCKED)["armor_energy_refund"]) != CombatRules.ARMOR_BLOCK_ENERGY_REFUND:
		return _fail("A fight with another monster should have its own refunds.")
	return true

## The refund never raises energy above the maximum, and a refund that gives nothing (energy
## already full) does not use one of the fight's refunds.
func _check_never_above_max_energy() -> bool:
	var player := _create_player()
	var location := _create_location()
	var monster: Dictionary = location["content"]
	var maximum := int(player["energy"])
	player["current_energy"] = maximum
	var counter := {"miss": true, "hit": false, "critical": false, "dodged": false}
	if CombatRules.apply_armor_block_refund(player, monster, counter) != 0 or int(player["current_energy"]) != maximum:
		return _fail("A refund at full energy must give nothing and keep energy at the maximum.")
	if int(monster.get(CombatRules.ARMOR_BLOCK_REFUNDS_FIELD, 0)) != 0:
		return _fail("A refund of 0 must not count against the per-fight cap.")
	# A blocked round at full energy: the round costs 1 and the refund brings it back to the maximum.
	_round(player, location, COUNTER_BLOCKED)
	if int(player["current_energy"]) != maximum:
		return _fail("After a blocked round at full energy, energy should be back at %d, got %d." % [maximum, player["current_energy"]])
	return true

## The blocked attack's log line carries the refund (EN and ES, DNG-58), and the plain blocked
## line comes back once the fight's refunds are used up.
func _check_fight_log_line() -> bool:
	var expected_lines := {
		"en": "Rat's Bite: bounced off your armor, +%d energy" % CombatRules.ARMOR_BLOCK_ENERGY_REFUND,
		"es": "Mordida de Rata: rebotó en tu armadura, +%d de energía" % CombatRules.ARMOR_BLOCK_ENERGY_REFUND,
	}
	for locale: String in expected_lines:
		var main := _new_main()
		await process_frame
		TranslationServer.set_locale(locale)
		_start_encounter(main)
		await process_frame
		_fight_round(main, COUNTER_BLOCKED)
		var entries: Array[Dictionary] = main.fight_log.entries
		var last: Dictionary = entries[entries.size() - 1]
		if String(last.get("outcome", "")) != CombatFeedback.OUTCOME_BLOCKED or String(last.get("text", "")) != expected_lines[locale]:
			_free_main(main)
			return _fail("[%s] The last log entry should be the blocked attack with the refund %s, got %s." % [locale, expected_lines[locale], last])
		if entries.size() != 2:
			_free_main(main)
			return _fail("[%s] A round with a refund should take 2 log entries, got %d." % [locale, entries.size()])
		if CombatFeedback.float_text(last) != CombatFeedback.outcome_label(CombatFeedback.OUTCOME_BLOCKED):
			_free_main(main)
			return _fail("The blocked attack with a refund should still float the outcome word.")
		# The remaining refunds of this fight, then one more blocked round: no new refund line.
		for i in CombatRules.ARMOR_BLOCK_REFUNDS_PER_FIGHT - 1:
			_fight_round(main, COUNTER_BLOCKED)
		var energy_before := int(main.player_state["current_energy"])
		_fight_round(main, COUNTER_BLOCKED)
		var newest: Dictionary = main.fight_log.entries[main.fight_log.entries.size() - 1]
		if String(newest.get("outcome", "")) != CombatFeedback.OUTCOME_BLOCKED or CombatFeedback.energy_refund(newest) != 0:
			_free_main(main)
			return _fail("[%s] Past the cap the round should end with the plain blocked attack: %s" % [locale, newest])
		if int(main.player_state["current_energy"]) != energy_before - CombatRules.ENERGY_ATTACK_COST:
			_free_main(main)
			return _fail("[%s] Past the cap a blocked round should not refund energy." % locale)
		# A new encounter gives the refunds again.
		_start_encounter(main)
		_fight_round(main, COUNTER_BLOCKED)
		if _refund_lines(main).size() != 1:
			_free_main(main)
			return _fail("[%s] A new fight should log the refund line again." % locale)
		TranslationServer.set_locale("en")
		_free_main(main)
	return true

## The Armor help and the tutorial energy page explain the refund with the real numbers (EN, ES).
func _check_help_and_tutorial_texts() -> bool:
	var expected := {
		"en": ["you recover %d energy, up to %d times per fight.", "you recover %d energy (up to %d times per fight)."],
		"es": ["recuperás %d de energía, hasta %d veces por combate.", "recuperás %d de energía (hasta %d veces por combate)."],
	}
	for locale: String in expected:
		TranslationServer.set_locale(locale)
		var numbers := [CombatRules.ARMOR_BLOCK_ENERGY_REFUND, CombatRules.ARMOR_BLOCK_REFUNDS_PER_FIGHT]
		var help := StatHelp.get_stat_description("armor")
		if not help.contains(String(expected[locale][0]) % numbers):
			return _fail("[%s] The Armor help should explain the refund: %s" % [locale, help])
		var tutorial := Tutorial.new()
		var energy_page := -1
		for index in Tutorial.PAGES.size():
			if String(Tutorial.PAGES[index]["id"]) == "energy":
				energy_page = index
		var body := tutorial.get_page_body(energy_page)
		tutorial.free()
		if not body.contains(String(expected[locale][1]) % numbers):
			return _fail("[%s] The tutorial energy page should explain the refund: %s" % [locale, body])
	TranslationServer.set_locale("en")
	return true
