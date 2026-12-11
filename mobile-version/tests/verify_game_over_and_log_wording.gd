extends SceneTree
## Verifies the game-over-and-log-wording (DNG-38, DNG-40) and monster-log-wording (DNG-41)
## changes, in English and Spanish:
##
## 1. DNG-38 game over: when a death takes maximum life to 0, the death notice and the game-over
##    result say why the save was deleted (maximum life reached 0, the hero is lost), and the
##    save file is really gone.
## 2. DNG-38 last-life warning: main.next_death_deletes_save() agrees with the death rule for every
##    maximum life, and the low-life warning says "If you die now, this hero is lost and the save
##    is deleted" only when the next death would delete the save; otherwise it keeps the usual
##    "N maximum life until you level up" wording.
## 3. DNG-40 hit lines: the player's hit and critical lines name the attack used, marked as the
##    player's own ("Your Aimed Strike: 2 damage to Giant Scorpion", DNG-49).
## 4. DNG-40 + DNG-49: in the real fight log on the narrowest target phone, with the longest
##    monster name and every player attack, each hit and critical line is shown in full: it wraps
##    to at most two lines instead of being cut with an ellipsis, in the player's colour.
## 5. DNG-41 + DNG-49 monster lines: the monster's hit, critical, dodged and blocked lines name the
##    monster's attack first ("Giant Scorpion's Sting: 2 damage to you"), and the player's dodged
##    and blocked lines start with "Your" like the hit lines.
## 6. DNG-41 + DNG-49: the same full-line check as 4, for every monster attack in the game with
##    the longest monster name, in the monster's colour.
## Run: godot --headless --path . -s res://tests/verify_game_over_and_log_wording.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const CombatFeedback := preload("res://scripts/combat_feedback.gd")
const LocalizedNames := preload("res://scripts/localized_names.gd")
const FightLog := preload("res://scripts/fight_log.gd")
const TEST_SAVE_PATH := "user://verify_game_over_and_log_wording.json"
const TEST_SETTINGS_PATH := "user://verify_game_over_and_log_wording.cfg"
const MONSTERS_JSON := "res://data/monsters.json"
const PLAYER_ABILITIES_JSON := "res://data/player_abilities.json"
## Locales every check runs in.
const LOCALES := ["en", "es"]
## Narrowest target phone (physical pixels): the fight log line is shortest there.
const NARROW_SCREEN := Vector2i(1080, 2220)
## A two-digit damage, so the visible part of a hit line is as long as it gets.
const LONG_DAMAGE := 99
## Base maximum life of the test hero; the death penalty is stacked on top of it.
const BASE_MAX_LIFE := 10

## Words the game-over text must contain to state the cause, by locale.
const GAME_OVER_CAUSE := {
	"en": "Your maximum life reached 0, so this hero is lost and the save was deleted.",
	"es": "Tu vida máxima llegó a 0: este héroe se perdió y la partida se borró.",
}
## Phrase of the low-life warning that appears only when the next death deletes the save.
const LAST_LIFE_PHRASE := {
	"en": "If you die now, this hero is lost and the save is deleted",
	"es": "Si morís ahora, este héroe se pierde y la partida se borra",
}
## How the usual low-life warning states the death penalty (N filled in by the caller).
const PENALTY_PHRASE := {
	"en": "%d maximum life until you level up",
	"es": "%d de vida máxima hasta que subas de nivel",
}
## The same with a penalty already active (DNG-55): the added life and the resulting total.
const PENALTY_WITH_TOTAL_PHRASE := {
	"en": "%d more maximum life (−%d in total) until you level up",
	"es": "%d de vida máxima más (en total −%d) hasta que subas de nivel",
}
## Expected player hit and critical lines for Aimed Strike (2 damage) on a Giant Scorpion.
const EXPECTED_HIT_LINES := {
	"en": {"hit": "Your Aimed Strike: 2 damage to Giant Scorpion", "critical": "Your Aimed Strike: 2 critical damage to Giant Scorpion"},
	"es": {"hit": "Tu Golpe certero: 2 de daño a Escorpión gigante", "critical": "Tu Golpe certero: 2 de daño crítico a Escorpión gigante"},
}

## Expected monster lines for Sting (2 damage, 4 on a critical) from a Giant Scorpion, by outcome.
const EXPECTED_MONSTER_LINES := {
	"en": {
		"hit": "Giant Scorpion's Sting: 2 damage to you",
		"critical": "Giant Scorpion's Sting: 4 critical damage to you",
		"dodged": "Giant Scorpion's Sting: you dodged it",
		"blocked": "Giant Scorpion's Sting: bounced off your armor",
	},
	"es": {
		"hit": "Picadura de Escorpión gigante: te hizo 2 de daño",
		"critical": "Picadura de Escorpión gigante: te hizo 4 de daño crítico",
		"dodged": "Picadura de Escorpión gigante: esquivaste el ataque",
		"blocked": "Picadura de Escorpión gigante: rebotó en tu armadura",
	},
}
## CombatRules flags (and damage) of the monster's attack that produce each outcome.
const MONSTER_OUTCOME_RESULTS := {
	"hit": {"counterattack_hit": true, "counterattack_damage": 2},
	"critical": {"counterattack_hit": true, "counterattack_critical": true, "counterattack_damage": 4},
	"dodged": {"counterattack_dodged": true},
	"blocked": {},
}
## Expected player dodged and blocked lines for Aimed Strike on a Giant Scorpion (DNG-41).
const EXPECTED_PLAYER_NO_DAMAGE_LINES := {
	"en": {"dodged": "Your Aimed Strike: Giant Scorpion dodged it", "blocked": "Your Aimed Strike: bounced off Giant Scorpion's armor"},
	"es": {"dodged": "Tu Golpe certero: Escorpión gigante esquivó el ataque", "blocked": "Tu Golpe certero: rebotó en la armadura de Escorpión gigante"},
}

func _init() -> void:
	for locale: String in LOCALES:
		var checks: Array[Callable] = [
			_check_game_over_states_cause,
			_check_last_life_warning,
			_check_hit_lines_name_attack,
			_check_attack_and_damage_stay_visible,
			_check_monster_lines_start_with_attack,
			_check_monster_attack_and_damage_stay_visible,
		]
		for check: Callable in checks:
			var passed: bool = await check.call(locale)
			if not passed:
				return
	_reset_files("en")
	TranslationServer.set_locale("en")
	quit(0)

# --- helpers ----------------------------------------------------------------------------

## Clears the test save and writes settings for `locale` with the tutorial already seen.
func _reset_files(locale: String) -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale(locale, TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)

## Reports a failed check and ends the run with exit code 1. Returns false for `return _fail()`.
func _fail(message: String) -> bool:
	push_error(message)
	_reset_files("en")
	TranslationServer.set_locale("en")
	quit(1)
	return false

## Instantiates the real main scene in `locale`, with test-only save and settings paths, and
## waits one frame for it to build its UI.
func _new_main(locale: String) -> Control:
	_reset_files(locale)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	await process_frame
	return main

## Removes and frees a main scene created by _new_main().
func _free_main(main: Control) -> void:
	get_root().remove_child(main)
	main.free()

## Gives the hero BASE_MAX_LIFE base maximum life minus a stacked death penalty, so its
## effective maximum life is `effective_max_life`, with `current_life` left.
func _set_hero_life(main: Control, effective_max_life: int, current_life: int) -> void:
	main.player_state["life"] = BASE_MAX_LIFE
	main.player_state["life_sequel_penalty"] = BASE_MAX_LIFE - effective_max_life
	main.player_state["life_sequel_active"] = effective_max_life < BASE_MAX_LIFE
	main.player_state["current_life"] = current_life

## A two-cell run: the entrance, then a quest cell to the right (a failed quest costs life).
func _quest_dungeon() -> Dictionary:
	return {
		"number_of_columns": 2, "number_of_rows": 1, "q_locations": 2,
		"locations": [
			{"column": 1, "row": 1, "type": "ENTRANCE", "content": {}, "visited": true, "visible": true},
			{"column": 2, "row": 1, "type": "QUEST", "content": {}, "visited": false, "visible": false},
		],
	}

## Monster from data/monsters.json whose display name in the current locale is the longest.
func _longest_named_monster() -> Dictionary:
	var monsters: Array = JSON.parse_string(FileAccess.get_file_as_string(MONSTERS_JSON))
	var longest: Dictionary = {}
	for monster: Dictionary in monsters:
		if longest.is_empty() or LocalizedNames.monster(String(monster["name"])).length() > LocalizedNames.monster(String(longest["name"])).length():
			longest = monster
	return longest

## English data names of every player attack (abilities of type "attack").
func _player_attack_names() -> Array[String]:
	var names: Array[String] = []
	for ability: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(PLAYER_ABILITIES_JSON)):
		if String(ability.get("type", "")) == "attack":
			names.append(String(ability["name"]))
	return names

## English data names of every attack a monster can use (data/monsters.json), without repeats.
func _monster_attack_names() -> Array[String]:
	var names: Array[String] = []
	for monster: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(MONSTERS_JSON)):
		for attack: Dictionary in monster["attacks"]:
			if not names.has(String(attack["name"])):
				names.append(String(attack["name"]))
	return names

## Opens a real main scene in `locale` on the narrowest target phone, in an encounter with the
## monster whose name is the longest in that locale. Returns {"main", "monster_name",
## "original_size"}; pass it to _close_narrow_encounter() when done.
func _open_narrow_encounter(locale: String) -> Dictionary:
	var original_size := get_root().size
	get_root().size = NARROW_SCREEN
	var main: Control = await _new_main(locale)
	var data_monster := _longest_named_monster()
	var location := {"column": 2, "row": 1, "type": "MONSTER", "visible": true, "visited": false,
		"content": {"name": data_monster["name"], "level": 10, "life": 999, "max_life": 999, "current_life": 999, "attacks": data_monster["attacks"]}}
	main.player_state["in_dungeon"] = true
	main.dungeon = {"number_of_columns": 2, "number_of_rows": 1, "locations": [location]}
	main.current_location = location
	main._show_monster_encounter(location)
	return {"main": main, "monster_name": LocalizedNames.monster(String(data_monster["name"])), "original_size": original_size}

## Frees the scene opened by _open_narrow_encounter() and restores the window size.
func _close_narrow_encounter(encounter: Dictionary) -> void:
	_free_main(encounter["main"])
	get_root().size = encounter["original_size"]
	await process_frame

## Adds one hit or critical `line` to the real fight log of `main` and checks how it is shown
## (DNG-49): the newest row is visible, its sentence names `shown_attack` and the damage, takes at
## most FightLog.MAX_LINES_PER_ENTRY lines, every line is visible (no ellipsis), and it uses the
## colour of `source`. Returns {"failure": "" or why it failed, "wrapped": true when the line
## needed more than one line}.
func _check_line_shown_in_full(main: Control, locale: String, line: String, outcome: String, target: String, source: String, shown_attack: String) -> Dictionary:
	var one: Array[Dictionary] = [{"outcome": outcome, "target": target, "source": source, "damage": LONG_DAMAGE, "text": line}]
	main.fight_log.add_entries(one)
	for i in 3:
		await process_frame
	var newest: Control = main.fight_log.get_child(main.fight_log.get_child_count() - 1)
	var sentence := newest.get_node("Text") as Label
	var lines := sentence.get_line_count()
	var expected_color: Color = FightLog.COLOR_PLAYER_SENTENCE if source == CombatFeedback.SOURCE_PLAYER else FightLog.COLOR_MONSTER_SENTENCE
	var failure := ""
	if not line.contains(shown_attack) or not line.contains(str(LONG_DAMAGE)):
		failure = "(%s) \"%s\" should name the attack and the damage." % [locale, line]
	# The label may break the sentence before its last two words (no orphan word, DNG-55).
	elif not newest.visible or sentence.text.replace("\n", " ") != line:
		failure = "(%s) \"%s\" should be shown as the newest log entry." % [locale, line]
	elif sentence.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING or sentence.get_visible_line_count() < lines:
		failure = "(%s) \"%s\" should be shown in full, never cut with an ellipsis." % [locale, line]
	elif lines > FightLog.MAX_LINES_PER_ENTRY or not is_equal_approx(newest.size.y, FightLog.ROW_HEIGHT * lines):
		failure = "(%s) \"%s\" should take at most %d lines of %d px, got %d lines in %.1f px." % [locale, line, FightLog.MAX_LINES_PER_ENTRY, FightLog.ROW_HEIGHT, lines, newest.size.y]
	elif sentence.get_theme_color("font_color") != expected_color:
		failure = "(%s) \"%s\" should use the %s colour." % [locale, line, source]
	return {"failure": failure, "wrapped": lines > 1}

# --- DNG-38: game over states the cause ---------------------------------------------------

## A hero with 1 maximum life left dies on a failed quest: the death notice and the game-over
## result explain that maximum life reached 0 and the save was deleted, and the save is gone.
func _check_game_over_states_cause(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._start_new_game()
	_set_hero_life(main, 1, 1)
	main.player_state["in_dungeon"] = true
	SaveGame.save_player(main.player_state, TEST_SAVE_PATH)
	main.dungeon = _quest_dungeon()
	main.current_location = main.dungeon["locations"][0]
	main._mark_visible_locations()
	main._render_map()
	main._show_dungeon_explore_view()
	main.next_quest_roll = 0.0  # Always fails: the trap takes the last life.
	main.move_player("right")
	await process_frame
	main._collect_treasure()
	await process_frame
	var cause: String = GAME_OVER_CAUSE[locale]
	var notice := String(main.damage_overlay_text.text)
	await create_timer(1.0).timeout  # The notice closes, then the game-over result opens.
	var result_title := String(main.game_result_title.text)
	var result_message := String(main.game_result_message.text)
	var save_left := SaveGame.has_save(TEST_SAVE_PATH)
	var result_shown: bool = main.game_result_modal.visible
	var game_over_title := TranslationServer.translate("RESULT_GAME_OVER_TITLE")
	_free_main(main)
	if not notice.contains(cause):
		return _fail("(%s) The death notice should explain \"%s\", got \"%s\"." % [locale, cause, notice])
	if not result_shown or result_title != game_over_title or not result_message.contains(cause):
		return _fail("(%s) The game-over result should be \"%s\" and explain \"%s\", got \"%s\" / \"%s\"." % [locale, game_over_title, cause, result_title, result_message])
	if save_left:
		return _fail("(%s) The save should be deleted when maximum life reaches 0." % locale)
	return true

# --- DNG-38: last-life warning ------------------------------------------------------------

## next_death_deletes_save() matches the rule for every maximum life, and the low-life warning
## says the hero would be lost only when it is true (effective maximum life 1 with the 10 % rule).
func _check_last_life_warning(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._start_new_game()
	main.dungeon = {"locations": []}  # An active run without any warning shown yet.
	for effective_max_life in range(1, BASE_MAX_LIFE + 1):
		_set_hero_life(main, effective_max_life, 1)
		var penalty: int = CombatRules.get_death_life_penalty(main.player_state)
		var rule_deletes := effective_max_life - penalty <= 0
		var predicted: bool = main.next_death_deletes_save()
		if predicted != rule_deletes:
			_free_main(main)
			return _fail("With %d maximum life the next death %s delete the save." % [effective_max_life, "should" if rule_deletes else "should not"])
		var warning: Dictionary = main._build_low_life_warning()
		var message := String(warning.get("message", ""))
		var says_last_life := message.contains(LAST_LIFE_PHRASE[locale])
		if warning.is_empty() or says_last_life != rule_deletes:
			_free_main(main)
			return _fail("(%s) With %d maximum life and 1 life left the low-life warning should %s \"%s\", got \"%s\"." % [locale, effective_max_life, "say" if rule_deletes else "not say", LAST_LIFE_PHRASE[locale], message])
		var current_penalty := CombatRules.get_life_penalty(main.player_state)
		var expected_phrase: String = PENALTY_PHRASE[locale] % penalty
		if current_penalty > 0:
			expected_phrase = PENALTY_WITH_TOTAL_PHRASE[locale] % [penalty, current_penalty + penalty]
		if not rule_deletes and not message.contains(expected_phrase):
			_free_main(main)
			return _fail("(%s) The usual low-life warning should say \"%s\", got \"%s\"." % [locale, expected_phrase, message])
		if message.contains("{"):
			_free_main(main)
			return _fail("(%s) The low-life warning has an unfilled placeholder: \"%s\"." % [locale, message])
	# The deciding check must not change the real hero.
	_set_hero_life(main, 1, 1)
	main.next_death_deletes_save()
	var untouched: bool = int(main.player_state["life_sequel_penalty"]) == BASE_MAX_LIFE - 1 and not bool(main.player_state.get("save_deleted", false))
	_free_main(main)
	if not untouched:
		return _fail("next_death_deletes_save() should not change the player state.")
	return true

# --- DNG-41: monster lines start with the attack ---------------------------------------

## The monster's hit, critical, dodged and blocked lines (Sting from a Giant Scorpion), and the
## player's dodged and blocked lines (Aimed Strike), are exactly the expected sentences: the
## attacker's attack first, then what it did (DNG-49).
func _check_monster_lines_start_with_attack(locale: String) -> bool:
	TranslationServer.set_locale(locale)
	for outcome: String in MONSTER_OUTCOME_RESULTS:
		var result: Dictionary = (MONSTER_OUTCOME_RESULTS[outcome] as Dictionary).duplicate()
		result["monster_attack_name"] = "Sting"
		result["hit"] = true  # The player's attack hits; the monster's reply is the second entry.
		result["player_attack_damage"] = 1
		var entries: Array[Dictionary] = CombatFeedback.entries_for_attack(result, "Giant Scorpion", "Aimed Strike")
		var text := String(entries[1]["text"]) if entries.size() == 2 else ""
		var expected: String = EXPECTED_MONSTER_LINES[locale][outcome]
		if text != expected or String(entries[1].get("outcome", "")) != outcome:
			return _fail("(%s) The monster's %s line should be \"%s\", got \"%s\"." % [locale, outcome, expected, text])
	var player_results := {"dodged": {"dodged": true}, "blocked": {}}
	for outcome: String in player_results:
		var entries: Array[Dictionary] = CombatFeedback.entries_for_attack(player_results[outcome], "Giant Scorpion", "Aimed Strike")
		var text := String(entries[0]["text"]) if not entries.is_empty() else ""
		var expected: String = EXPECTED_PLAYER_NO_DAMAGE_LINES[locale][outcome]
		if text != expected:
			return _fail("(%s) The player's %s line should be \"%s\", got \"%s\"." % [locale, outcome, expected, text])
	TranslationServer.set_locale("en")
	return true

## In the real fight log on the narrowest phone, every monster attack's hit and critical line
## with the longest monster name is shown in full, wrapped to at most two lines (DNG-49); in
## Spanish at least one line must wrap, so the check means something.
func _check_monster_attack_and_damage_stay_visible(locale: String) -> bool:
	var encounter: Dictionary = await _open_narrow_encounter(locale)
	var main: Control = encounter["main"]
	var monster_name: String = encounter["monster_name"]
	var failure := ""
	var wrapped_somewhere := false
	for attack_name: String in _monster_attack_names():
		var shown_attack := LocalizedNames.ability(attack_name)
		for outcome: String in [CombatFeedback.OUTCOME_HIT, CombatFeedback.OUTCOME_CRITICAL]:
			var line := CombatFeedback._format(CombatFeedback.MONSTER_ATTACK_TEXT_KEYS[outcome], monster_name, shown_attack, LONG_DAMAGE)
			var fit: Dictionary = await _check_line_shown_in_full(main, locale, line, outcome, CombatFeedback.TARGET_PLAYER, CombatFeedback.SOURCE_MONSTER, shown_attack)
			failure = fit["failure"]
			wrapped_somewhere = wrapped_somewhere or bool(fit["wrapped"])
			if failure != "":
				break
		if failure != "":
			break
	await _close_narrow_encounter(encounter)
	if failure != "":
		return _fail(failure)
	if locale == "es" and not wrapped_somewhere:
		return _fail("The Spanish monster lines with the longest monster name should be long enough to wrap, so the check means something.")
	return true

# --- DNG-40: hit lines name the attack ----------------------------------------------------

## The player's hit and critical lines name the attack, marked as the player's ("Your"/"Tu").
func _check_hit_lines_name_attack(locale: String) -> bool:
	TranslationServer.set_locale(locale)
	var results := {
		"hit": {"hit": true, "player_attack_damage": 2},
		"critical": {"hit": true, "critical": true, "player_attack_damage": 2},
	}
	for outcome: String in results:
		var entries: Array[Dictionary] = CombatFeedback.entries_for_attack(results[outcome], "Giant Scorpion", "Aimed Strike")
		var text := String(entries[0]["text"]) if not entries.is_empty() else ""
		var expected: String = EXPECTED_HIT_LINES[locale][outcome]
		if text != expected:
			return _fail("(%s) The player's %s line should be \"%s\", got \"%s\"." % [locale, outcome, expected, text])
	TranslationServer.set_locale("en")
	return true

## In the real fight log on the narrowest phone, every player attack's hit and critical line on
## the longest-named monster is shown in full, wrapped to at most two lines (DNG-49); in Spanish
## at least one line must wrap, so the check means something.
func _check_attack_and_damage_stay_visible(locale: String) -> bool:
	var encounter: Dictionary = await _open_narrow_encounter(locale)
	var main: Control = encounter["main"]
	var monster_name: String = encounter["monster_name"]
	var failure := ""
	var wrapped_somewhere := false
	for attack_name: String in _player_attack_names():
		var shown_attack := LocalizedNames.ability(attack_name)
		for outcome: String in [CombatFeedback.OUTCOME_HIT, CombatFeedback.OUTCOME_CRITICAL]:
			var line := CombatFeedback._format(CombatFeedback.PLAYER_ATTACK_TEXT_KEYS[outcome], monster_name, shown_attack, LONG_DAMAGE)
			var fit: Dictionary = await _check_line_shown_in_full(main, locale, line, outcome, CombatFeedback.TARGET_MONSTER, CombatFeedback.SOURCE_PLAYER, shown_attack)
			failure = fit["failure"]
			wrapped_somewhere = wrapped_somewhere or bool(fit["wrapped"])
			if failure != "":
				break
		if failure != "":
			break
	await _close_narrow_encounter(encounter)
	if failure != "":
		return _fail(failure)
	if locale == "es" and not wrapped_somewhere:
		return _fail("The Spanish lines with the longest monster name should be long enough to wrap, so the check means something.")
	return true
