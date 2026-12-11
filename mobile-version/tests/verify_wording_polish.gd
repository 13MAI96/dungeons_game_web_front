extends SceneTree
## Verifies the wording-polish change (DNG-49 fight log wording, DNG-52 wording polish), in English
## and Spanish:
##
## DNG-49
## 1. The hit tag is no longer "Golpe" in Spanish ("Impacto"), so a hit with the "Golpe" attack
##    never reads "Golpe Golpe"; no outcome tag repeats the first word of its sentence.
## 2. Who attacked is obvious: the player's lines start with "Your"/"Tu", the monster's lines name
##    the monster before the result, each entry carries its `source`, and the fight log gives the
##    two sides different sentence colours.
## DNG-52
## 3. The low-life and low-energy warnings say "Te queda 1 de vida." / "Te queda 1 de energía."
##    for exactly 1 and keep the plural otherwise; English says "You have 1 life left.".
## 4. The depletion lines ("Te quedaste sin energía.", "Perdiste toda la vida.") end with a full
##    stop, like the sentences joined after them.
## 5. The unreachable-tap line says "room"/"sala" like the rest of the game.
## 6. The hub back dialog asks "Back to the main menu?" / "¿Volver al menú principal?", which is
##    not the main menu's "Quit the game?" question.
## 7. The language buttons in Settings show endonyms ("English", "Español") in both languages.
## 8. The Rest result leaves out zero parts ("+3 energy, −5 mana", never "+0 life").
## 9. The Collect Treasure button shows its energy cost from CombatRules.ENERGY_QUEST_COST, like
##    Rest shows its mana cost, and the label fits the button.
## 10. The dungeon-complete result explains the level XP: run XP plus the completion bonus (1 per
##    monster), and the tutorial and the "Monsters left" help mention the bonus.
## Run: godot --headless --path . -s res://tests/verify_wording_polish.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const CombatFeedback := preload("res://scripts/combat_feedback.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const FightLog := preload("res://scripts/fight_log.gd")
const LocalizedNames := preload("res://scripts/localized_names.gd")
const StatHelp := preload("res://scripts/stat_help.gd")
const TEST_SAVE_PATH := "user://verify_wording_polish.json"
const TEST_SETTINGS_PATH := "user://verify_wording_polish.cfg"
const PLAYER_ABILITIES_JSON := "res://data/player_abilities.json"
const MONSTERS_JSON := "res://data/monsters.json"
## Locales every check runs in.
const LOCALES := ["en", "es"]
## Narrowest target phone (physical pixels): the Collect Treasure label is tightest there.
const NARROW_SCREEN := Vector2i(1080, 2220)

## Expected texts, by locale.
const EXPECTED := {
	"en": {
		"hit_tag": "Hit",
		"player_prefix": "Your ",
		"life_one": "You have 1 life left.",
		"life_two": "You have 2 life left.",
		"energy_one": "You have 1 energy left.",
		"energy_two": "You have 2 energy left.",
		"energy_depleted": "You ran out of energy.",
		"life_depleted": "You lost all your life.",
		"unreachable": "Can't reach that room.",
		"hub_back_title": "Back to the main menu?",
		"rest_all": "+3 life, +2 energy, −5 mana",
		"rest_no_life": "+2 energy, −5 mana",
		"treasure": "Collect Treasure · %d energy",
		"completion": "Dungeon complete: +41 level XP, +5 reputation.\nLevel XP: 36 run XP + 5 completion bonus (1 per monster).",
		"bonus_mention": "bonus of 1 level XP per monster",
	},
	"es": {
		"hit_tag": "Impacto",
		"player_prefix": "Tu ",
		"life_one": "Te queda 1 de vida.",
		"life_two": "Te quedan 2 de vida.",
		"energy_one": "Te queda 1 de energía.",
		"energy_two": "Te quedan 2 de energía.",
		"energy_depleted": "Te quedaste sin energía.",
		"life_depleted": "Perdiste toda la vida.",
		"unreachable": "No podés llegar a esa sala.",
		"hub_back_title": "¿Volver al menú principal?",
		"rest_all": "+3 de vida, +2 de energía, −5 de maná",
		"rest_no_life": "+2 de energía, −5 de maná",
		"treasure": "Recolectar Tesoro · %d energía",
		"completion": "Mazmorra completa: +41 de XP de nivel, +5 de reputación.\nXP de nivel: 36 de XP de expedición + 5 de bonificación por completarla (1 por monstruo).",
		"bonus_mention": "bonificación de 1 de XP de nivel por",
	},
}
## Language button labels: always the endonyms, whatever the current language.
const ENDONYMS := {"english": "English", "spanish": "Español"}
## Run XP of the completed test dungeon and its number of (defeated) monsters.
const COMPLETION_RUN_XP := 36
const COMPLETION_MONSTERS := 5

func _init() -> void:
	var checks: Array[Callable] = [
		_check_hit_tag_never_repeats_attack,
		_check_log_shows_who_attacked,
		_check_singular_amount_left,
		_check_depletion_full_stops,
		_check_unreachable_says_room,
		_check_hub_back_dialog_title,
		_check_language_buttons_show_endonyms,
		_check_rest_result_omits_zero_parts,
		_check_treasure_button_shows_cost,
		_check_completion_explains_bonus,
	]
	for locale: String in LOCALES:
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

## Waits a few frames so containers finish their layout.
func _settle() -> void:
	for i in 3:
		await process_frame

## Puts `main` in a new game, inside a one-row corridor run standing on the entrance.
func _enter_corridor(main: Control) -> void:
	main._start_new_game()
	CombatRules.begin_dungeon_experience(main.player_state)
	var locations: Array = [{"column": 1, "row": 1, "type": DungeonGenerator.LOCATION_ENTRANCE, "visible": true, "visited": true, "content": {}}]
	for column in range(2, 4):
		locations.append({"column": column, "row": 1, "type": DungeonGenerator.LOCATION_EMPTY, "visible": true, "visited": false, "content": {}})
	main.dungeon = {"number_of_columns": 3, "number_of_rows": 1, "locations": locations}
	main.current_location = main.dungeon["locations"][0]
	main._show_dungeon_explore_view()

## English data names of every player attack and every monster attack, without repeats.
func _all_attack_names() -> Array[String]:
	var names: Array[String] = []
	for ability: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(PLAYER_ABILITIES_JSON)):
		if String(ability.get("type", "")) == "attack" and not names.has(String(ability["name"])):
			names.append(String(ability["name"]))
	for monster: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(MONSTERS_JSON)):
		for attack: Dictionary in monster["attacks"]:
			if not names.has(String(attack["name"])):
				names.append(String(attack["name"]))
	return names

# --- DNG-49: fight log ----------------------------------------------------------------------

## The hit tag is "Impacto" in Spanish, and for every attack in the game, as the player's or the
## monster's, no outcome tag is the first word of its sentence ("Golpe Golpe: ...").
func _check_hit_tag_never_repeats_attack(locale: String) -> bool:
	TranslationServer.set_locale(locale)
	var hit_tag := CombatFeedback.outcome_label(CombatFeedback.OUTCOME_HIT)
	if hit_tag != EXPECTED[locale]["hit_tag"]:
		return _fail("(%s) The hit tag should be \"%s\", got \"%s\"." % [locale, EXPECTED[locale]["hit_tag"], hit_tag])
	var results := [
		{"hit": true, "player_attack_damage": 3, "counterattack_hit": true, "counterattack_damage": 2},
		{"hit": true, "critical": true, "player_attack_damage": 6, "counterattack_hit": true, "counterattack_critical": true, "counterattack_damage": 4},
		{"dodged": true, "counterattack_dodged": true},
		{},
	]
	for attack_name: String in _all_attack_names():
		for base_result: Dictionary in results:
			var result := base_result.duplicate()
			result["monster_attack_name"] = attack_name
			for entry: Dictionary in CombatFeedback.entries_for_attack(result, "Rat", attack_name):
				var tag := CombatFeedback.outcome_label(String(entry["outcome"]))
				var first_word := String(entry["text"]).get_slice(" ", 0).trim_suffix(":")
				if first_word == tag:
					return _fail("(%s) The log line \"%s %s\" repeats its tag." % [locale, tag, entry["text"]])
	TranslationServer.set_locale("en")
	return true

## A round's two entries carry their source; the player's line starts with "Your"/"Tu", the
## monster's line names the monster before the colon; the real fight log colours the two
## sentences differently.
func _check_log_shows_who_attacked(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	var result := {"hit": true, "player_attack_damage": 3, "monster_attack_name": "Bite", "counterattack_hit": true, "counterattack_damage": 2}
	var entries: Array[Dictionary] = CombatFeedback.entries_for_attack(result, "Rat", "Strike")
	main.fight_log.add_entries(entries)
	await _settle()
	var player_entry: Dictionary = entries[0]
	var monster_entry: Dictionary = entries[1]
	var monster_name := LocalizedNames.monster("Rat")
	var player_color: Color = (main.fight_log.get_child(0).get_node("Text") as Label).get_theme_color("font_color")
	var monster_color: Color = (main.fight_log.get_child(1).get_node("Text") as Label).get_theme_color("font_color")
	_free_main(main)
	if player_entry.get("source") != CombatFeedback.SOURCE_PLAYER or monster_entry.get("source") != CombatFeedback.SOURCE_MONSTER:
		return _fail("(%s) Log entries should carry who attacked: %s" % [locale, entries])
	if not String(player_entry["text"]).begins_with(EXPECTED[locale]["player_prefix"]):
		return _fail("(%s) The player's line should start with \"%s\": %s" % [locale, EXPECTED[locale]["player_prefix"], player_entry["text"]])
	var monster_text := String(monster_entry["text"])
	if monster_text.begins_with(EXPECTED[locale]["player_prefix"]) or not monster_text.get_slice(":", 0).contains(monster_name):
		return _fail("(%s) The monster's line should name the monster before the result: %s" % [locale, monster_text])
	if player_color == monster_color or player_color != FightLog.COLOR_PLAYER_SENTENCE or monster_color != FightLog.COLOR_MONSTER_SENTENCE:
		return _fail("(%s) The player's and the monster's lines should use their own colours." % locale)
	return true

# --- DNG-52: wording polish -----------------------------------------------------------------

## The low-life and low-energy warnings open with a singular sentence for 1 and a plural one for 2.
func _check_singular_amount_left(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	_enter_corridor(main)
	main.player_state["dungeon_experience"] = 5
	var messages := {}
	for amount: int in [1, 2]:
		main.dungeon.erase(main.LOW_LIFE_WARNED_FLAG)
		main.dungeon.erase(main.LOW_ENERGY_WARNED_FLAG)
		main.player_state["life"] = 20
		main.player_state["current_life"] = amount
		main.player_state["energy"] = 20
		main.player_state["current_energy"] = amount
		messages["life_%d" % amount] = String(main._build_low_life_warning().get("message", ""))
		messages["energy_%d" % amount] = String(main._build_low_energy_warning().get("message", ""))
	_free_main(main)
	var expected_starts := {"life_1": "life_one", "life_2": "life_two", "energy_1": "energy_one", "energy_2": "energy_two"}
	for message_id: String in expected_starts:
		var start: String = EXPECTED[locale][expected_starts[message_id]]
		var message: String = messages[message_id]
		if not message.begins_with(start + " ") or message.contains("{"):
			return _fail("(%s) The %s warning should start with \"%s\", got \"%s\"." % [locale, message_id, start, message])
	return true

## The energy and life depletion lines are full sentences ending with a full stop.
func _check_depletion_full_stops(locale: String) -> bool:
	TranslationServer.set_locale(locale)
	var energy := TranslationServer.translate("DUNGEON_ENERGY_DEPLETED")
	var life := TranslationServer.translate("DUNGEON_LIFE_DEPLETED")
	var retreat := TranslationServer.translate("EXPLORE_RETREAT_DEPLETED")
	TranslationServer.set_locale("en")
	if energy != EXPECTED[locale]["energy_depleted"] or retreat != EXPECTED[locale]["energy_depleted"]:
		return _fail("(%s) The energy depletion line should be \"%s\", got \"%s\" / \"%s\"." % [locale, EXPECTED[locale]["energy_depleted"], energy, retreat])
	if life != EXPECTED[locale]["life_depleted"]:
		return _fail("(%s) The life depletion line should be \"%s\", got \"%s\"." % [locale, EXPECTED[locale]["life_depleted"], life])
	return true

## The unreachable-tap feedback calls a map cell a room ("sala"), like the tutorial and help.
func _check_unreachable_says_room(locale: String) -> bool:
	TranslationServer.set_locale(locale)
	var text := TranslationServer.translate("MAP_TAP_UNREACHABLE")
	TranslationServer.set_locale("en")
	if text != EXPECTED[locale]["unreachable"]:
		return _fail("(%s) The unreachable tap line should be \"%s\", got \"%s\"." % [locale, EXPECTED[locale]["unreachable"], text])
	return true

## The hub Exit dialog asks to go back to the main menu, unlike the main menu's quit question.
func _check_hub_back_dialog_title(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._start_new_game()
	main._request_exit_to_menu()
	await process_frame
	var title := String(main.confirmation_title.text)
	var quit_title: String = main.tr("CONFIRM_QUIT_TITLE")
	_free_main(main)
	if title != EXPECTED[locale]["hub_back_title"] or title == quit_title:
		return _fail("(%s) The hub Exit dialog should ask \"%s\", got \"%s\"." % [locale, EXPECTED[locale]["hub_back_title"], title])
	return true

## Settings shows "English" and "Español" on the language buttons in both languages.
func _check_language_buttons_show_endonyms(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._show_settings_view()
	var english := String(main.settings_english_button.text)
	var spanish := String(main.settings_spanish_button.text)
	_free_main(main)
	if english != ENDONYMS["english"] or spanish != ENDONYMS["spanish"]:
		return _fail("(%s) The language buttons should read \"%s\" and \"%s\", got \"%s\" and \"%s\"." % [locale, ENDONYMS["english"], ENDONYMS["spanish"], english, spanish])
	return true

## The Rest result lists only the amounts that changed.
func _check_rest_result_omits_zero_parts(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	var all_parts: String = main._format_rest_result({"life_restored": 3, "energy_restored": 2, "mana_spent": 5})
	var no_life: String = main._format_rest_result({"life_restored": 0, "energy_restored": 2, "mana_spent": 5})
	_free_main(main)
	if all_parts != EXPECTED[locale]["rest_all"]:
		return _fail("(%s) The Rest result should be \"%s\", got \"%s\"." % [locale, EXPECTED[locale]["rest_all"], all_parts])
	if no_life != EXPECTED[locale]["rest_no_life"]:
		return _fail("(%s) A Rest with full life should say \"%s\", got \"%s\"." % [locale, EXPECTED[locale]["rest_no_life"], no_life])
	return true

## The Collect Treasure button shows its energy cost and the label fits the button on the
## narrowest phone.
func _check_treasure_button_shows_cost(locale: String) -> bool:
	var original_size := get_root().size
	get_root().size = NARROW_SCREEN
	var main: Control = await _new_main(locale)
	_enter_corridor(main)
	main.collect_treasure_button.visible = true
	await _settle()
	var button: Button = main.collect_treasure_button
	var expected: String = EXPECTED[locale]["treasure"] % CombatRules.ENERGY_QUEST_COST
	var font := button.get_theme_font("font")
	var text_width := font.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
	var room := button.size.x - button.get_theme_stylebox("normal").get_minimum_size().x
	var text := button.text
	_free_main(main)
	get_root().size = original_size
	await process_frame
	if text != expected:
		return _fail("(%s) The Collect Treasure button should read \"%s\", got \"%s\"." % [locale, expected, text])
	if text_width > room:
		return _fail("(%s) \"%s\" (%.0f px) should fit the Collect Treasure button (%.0f px)." % [locale, text, text_width, room])
	return true

## Completing a dungeon with 36 run XP and 5 monsters shows "+41 level XP" and explains it as
## 36 run XP + 5 completion bonus; the tutorial and the Monsters left help mention the bonus.
func _check_completion_explains_bonus(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._start_new_game()
	CombatRules.begin_dungeon_experience(main.player_state)
	main.player_state["dungeon_experience"] = COMPLETION_RUN_XP
	var locations: Array = [{"column": 1, "row": 1, "type": DungeonGenerator.LOCATION_ENTRANCE, "visible": true, "visited": true, "content": {}}]
	for column in range(2, 2 + COMPLETION_MONSTERS):
		locations.append({"column": column, "row": 1, "type": DungeonGenerator.LOCATION_MONSTER, "visible": true, "visited": true, "content": {"life": 0}})
	main.dungeon = {"number_of_columns": 1 + COMPLETION_MONSTERS, "number_of_rows": 1, "locations": locations}
	var experience_before := int(main.player_state.get("current_experience", 0))
	main._complete_dungeon_if_ready(0)
	var message := String(main.game_result_message.text)
	var gained := int(main.player_state.get("current_experience", 0)) - experience_before
	var tutorial_body := ""
	for index in main.tutorial_overlay.page_count():
		if String(main.tutorial_overlay.PAGES[index]["id"]) == "experience":
			tutorial_body = main.tutorial_overlay.get_page_body(index)
	_free_main(main)
	TranslationServer.set_locale(locale)
	var help := StatHelp.get_stat_description("monsters_left")
	TranslationServer.set_locale("en")
	var expected_gain := COMPLETION_RUN_XP + COMPLETION_MONSTERS * CombatRules.DUNGEON_COMPLETION_XP_PER_MONSTER
	if gained != expected_gain:
		return _fail("(%s) The completion rule should still add %d level XP, added %d." % [locale, expected_gain, gained])
	if message != EXPECTED[locale]["completion"]:
		return _fail("(%s) The completion result should be \"%s\", got \"%s\"." % [locale, EXPECTED[locale]["completion"], message])
	for text: String in [tutorial_body, help]:
		if not text.contains(EXPECTED[locale]["bonus_mention"]):
			return _fail("(%s) \"%s\" should mention the completion bonus (\"%s\")." % [locale, text, EXPECTED[locale]["bonus_mention"]])
	return true
