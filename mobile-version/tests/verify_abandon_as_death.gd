extends SceneTree
## Verifies DNG-54, "abandon must be like a death": abandoning an expedition (system back on the
## dungeon map, then Abandon) ends the run exactly like life reaching 0. The run XP is lost, the
## death penalty lowers maximum life (CombatRules.get_death_life_penalty), and on the last life
## the save is deleted (Game over). The dialog says it counts as a death and states the penalty,
## or that the hero would be lost (English and Spanish). Abandon stays blocked during a fight,
## and closing the app mid-dungeon still saves the run and resumes it with no penalty.
## DNG-55: with a death penalty already active the dialog also states the resulting total.
## Run: godot --headless --path . -s res://tests/verify_abandon_as_death.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const TEST_SAVE_PATH := "user://verify_abandon_as_death.json"
const TEST_SETTINGS_PATH := "user://verify_abandon_as_death.cfg"
## Level XP and run XP of the test hero, so the result can tell which one was lost.
const LEVEL_EXPERIENCE := 10
const RUN_EXPERIENCE := 7
## Expected words of the abandon dialog by language: it names the death and its accept button.
const DIALOG_TEXTS := {
	"en": {"death": "counts as a death", "accept": "Abandon", "lost": "hero would be lost"},
	"es": {"death": "cuenta como una muerte", "accept": "Abandonar", "lost": "perderías a este héroe"},
}
## DNG-55 total check: trained life and an active penalty (maximum 40 − 4 = 36, so this death adds
## 10 % of 36 rounded up = 4, total 8), and the expected dialog texts with and without it.
const TOTAL_LIFE := 40
const TOTAL_CURRENT_PENALTY := 4
const TOTAL_TEXTS := {
	"en": {
		"with_total": "Abandoning counts as a death: you lose your run XP (7) and 4 more maximum life (−8 in total) until you level up.",
		"without_total": "Abandoning counts as a death: you lose your run XP (7) and 4 maximum life until you level up.",
	},
	"es": {
		"with_total": "Abandonar cuenta como una muerte: perdés tu XP de expedición (7) y 4 de vida máxima más (en total −8) hasta subir de nivel.",
		"without_total": "Abandonar cuenta como una muerte: perdés tu XP de expedición (7) y 4 de vida máxima hasta subir de nivel.",
	},
}

func _init() -> void:
	var checks: Array[Callable] = [
		_check_abandon_applies_death_penalty,
		_check_abandon_matches_life_zero_death,
		_check_abandon_on_last_life_deletes_save,
		_check_dialog_warns.bind("en"),
		_check_dialog_warns.bind("es"),
		_check_dialog_states_total.bind("en"),
		_check_dialog_states_total.bind("es"),
		_check_blocked_during_fight,
		_check_app_close_still_resumes,
	]
	for check: Callable in checks:
		_reset_files("en")
		var passed: bool = await check.call()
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

## Instantiates the real main scene with test-only save and settings paths.
func _new_main() -> Control:
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	return main

## Removes and frees a main scene created by _new_main().
func _free_main(main: Control) -> void:
	get_root().remove_child(main)
	main.free()

## Reports `message`, frees `main` when given, and ends the run with exit code 1.
func _fail(message: String, main: Control = null) -> bool:
	push_error(message)
	if main != null:
		_free_main(main)
	TranslationServer.set_locale("en")
	_reset_files("en")
	quit(1)
	return false

## A new game in a real generated dungeon, with LEVEL_EXPERIENCE level XP and RUN_EXPERIENCE run
## XP, standing on the entrance of the exploration view.
func _main_in_dungeon() -> Control:
	var main := _new_main()
	await process_frame  # let the scene build its UI before using it
	main._start_new_game()
	main.player_state["current_experience"] = LEVEL_EXPERIENCE
	main.start_dungeon_exploration()
	main.player_state["dungeon_experience"] = RUN_EXPERIENCE
	return main

## Presses system back on the map and accepts the abandon dialog, then lets the death
## notification over the map end the run (what its timer does in the game).
func _abandon(main: Control) -> void:
	main.handle_back()
	main._confirm_pending_action()
	main._finish_depleted_dungeon_exit()

# --- checks -----------------------------------------------------------------------------

## Abandoning loses the run XP (level XP is kept), applies the death penalty to maximum life,
## shows the Defeat result with the abandon line, and leaves no active run in the save.
func _check_abandon_applies_death_penalty() -> bool:
	var main: Control = await _main_in_dungeon()
	var expected_penalty := CombatRules.get_death_life_penalty(main.player_state)
	_abandon(main)
	var player: Dictionary = main.player_state
	if int(player["dungeon_experience"]) != 0 or int(player["current_experience"]) != LEVEL_EXPERIENCE:
		return _fail("Abandoning should lose the run XP and keep the level XP (run %s, level %s)." % [player["dungeon_experience"], player["current_experience"]], main)
	if CombatRules.get_life_penalty(player) != expected_penalty or not bool(player.get("life_sequel_active", false)):
		return _fail("Abandoning should apply the death penalty of %d maximum life (got %d)." % [expected_penalty, CombatRules.get_life_penalty(player)], main)
	var title: String = main.game_result_title.text
	var message: String = main.game_result_message.text
	if not main.new_game_view.visible or title != main.tr("RESULT_DEFEAT_TITLE") or not message.begins_with(main.tr("RESULT_ABANDONED_MESSAGE")):
		return _fail("Abandoning should end on the hub with the Defeat result (got '%s': '%s')." % [title, message], main)
	if not message.contains(main.tr("DUNGEON_EXPERIENCE_LOST") % str(RUN_EXPERIENCE)):
		return _fail("The abandon result should say how much run XP was lost: '%s'." % message, main)
	_free_main(main)
	var saved := SaveGame.load_player(CombatRules.create_default_player(), TEST_SAVE_PATH)
	if not bool(saved.get("success", false)) or not (saved.get("run", {}) as Dictionary).is_empty():
		return _fail("After abandoning the save should keep the hero with no active run.")
	if CombatRules.get_life_penalty(saved["player"]) != expected_penalty:
		return _fail("The saved hero should carry the death penalty after abandoning.")
	return true

## Abandoning leaves the hero in exactly the state a death by life reaching 0 does: the same
## code path (same life, energy, mana, penalty and experience afterwards).
func _check_abandon_matches_life_zero_death() -> bool:
	var abandoned: Control = await _main_in_dungeon()
	_abandon(abandoned)
	var after_abandon: Dictionary = abandoned.player_state.duplicate(true)
	_free_main(abandoned)
	_reset_files("en")
	var died: Control = await _main_in_dungeon()
	died.player_state["current_life"] = 0
	died._exit_dungeon_if_player_depleted()
	died._finish_depleted_dungeon_exit()
	var after_death: Dictionary = died.player_state.duplicate(true)
	_free_main(died)
	for key: String in ["current_life", "current_energy", "current_mana", "life_sequel_penalty", "current_experience", "dungeon_experience", "in_dungeon"]:
		if after_abandon.get(key) != after_death.get(key):
			return _fail("Abandoning and dying should leave the same %s (abandon %s, death %s)." % [key, after_abandon.get(key), after_death.get(key)])
	return true

## On the last life (the next death takes maximum life to 0) abandoning deletes the save and
## shows Game over on the main menu, like a death would.
func _check_abandon_on_last_life_deletes_save() -> bool:
	var main: Control = await _main_in_dungeon()
	main.player_state["life_sequel_active"] = true
	main.player_state["life_sequel_penalty"] = int(main.player_state["life"]) - 1  # 1 maximum life left
	main.player_state["current_life"] = 1
	if not main.next_death_deletes_save():
		return _fail("Test setup: the next death should delete the save.", main)
	_abandon(main)
	var title: String = main.game_result_title.text
	var on_menu: bool = main.main_menu_view.visible
	_free_main(main)
	if title != TranslationServer.translate("RESULT_GAME_OVER_TITLE") or not on_menu:
		return _fail("Abandoning on the last life should show Game over on the main menu (got '%s')." % title)
	if SaveGame.has_save(TEST_SAVE_PATH):
		return _fail("Abandoning on the last life should delete the save.")
	return true

## The abandon dialog in `locale` says it counts as a death, states the maximum life it costs
## and the run XP, names the Abandon action, and on the last life says the hero would be lost.
func _check_dialog_warns(locale: String) -> bool:
	_reset_files(locale)
	var main: Control = await _main_in_dungeon()
	var expected: Dictionary = DIALOG_TEXTS[locale]
	var penalty := CombatRules.get_death_life_penalty(main.player_state)
	main.handle_back()
	var message: String = main.confirmation_message.text
	var accept: String = main.confirmation_accept_button.text
	if not main.action_confirmation.visible or not message.contains(String(expected["death"])):
		return _fail("%s abandon dialog should say it counts as a death: '%s'." % [locale, message], main)
	if not message.contains(str(penalty)) or not message.contains(str(RUN_EXPERIENCE)) or message.contains("{"):
		return _fail("%s abandon dialog should state the %d maximum life and %d run XP lost: '%s'." % [locale, penalty, RUN_EXPERIENCE, message], main)
	if accept != String(expected["accept"]):
		return _fail("%s abandon dialog should name the action '%s' (got '%s')." % [locale, expected["accept"], accept], main)
	main._cancel_pending_action()
	main.player_state["life_sequel_active"] = true
	main.player_state["life_sequel_penalty"] = int(main.player_state["life"]) - 1
	main.player_state["current_life"] = 1
	main.handle_back()
	var last_life_message: String = main.confirmation_message.text
	main._cancel_pending_action()
	var still_in_run: bool = not main.dungeon.is_empty() and main.dungeon_explore_view.visible
	_free_main(main)
	if not last_life_message.contains(String(expected["lost"])) or not last_life_message.contains(String(expected["death"])):
		return _fail("%s abandon dialog on the last life should say the hero would be lost: '%s'." % [locale, last_life_message])
	if not still_in_run:
		return _fail("Cancelling the abandon dialog should keep the run going.")
	return true

## DNG-55: the abandon dialog in `locale` states only the added penalty when none is active yet,
## and also the resulting total ("4 more maximum life (−8 in total)") when one already is.
func _check_dialog_states_total(locale: String) -> bool:
	_reset_files(locale)
	var main: Control = await _main_in_dungeon()
	var expected: Dictionary = TOTAL_TEXTS[locale]
	# No penalty yet: maximum life 40, so the death adds 4 and there is no total to state.
	main.player_state["life"] = TOTAL_LIFE
	main.player_state["current_life"] = TOTAL_LIFE
	main.handle_back()
	var without_total: String = main.confirmation_message.text
	main._cancel_pending_action()
	# Penalty 4 already active: maximum life 36, the death adds 4 more, 8 in total.
	main.player_state["life_sequel_active"] = true
	main.player_state["life_sequel_penalty"] = TOTAL_CURRENT_PENALTY
	main.player_state["current_life"] = TOTAL_LIFE - TOTAL_CURRENT_PENALTY
	main.handle_back()
	var with_total: String = main.confirmation_message.text
	main._cancel_pending_action()
	_free_main(main)
	if without_total != String(expected["without_total"]):
		return _fail("%s abandon dialog without a penalty should be '%s', got '%s'." % [locale, expected["without_total"], without_total])
	if with_total != String(expected["with_total"]):
		return _fail("%s abandon dialog with a penalty should state the total: '%s', got '%s'." % [locale, expected["with_total"], with_total])
	return true

## Back during a fight does not offer to abandon (the fight must be fought or fled).
func _check_blocked_during_fight() -> bool:
	var main: Control = await _main_in_dungeon()
	var monster_cell: Dictionary = {}
	for location: Dictionary in main.dungeon["locations"]:
		if DungeonGenerator.is_monster_alive(location):
			monster_cell = location
			break
	if monster_cell.is_empty():
		return _fail("Test setup: the dungeon should have a monster.", main)
	main.current_location = monster_cell
	main._show_monster_encounter(monster_cell)
	main.handle_back()
	var asked: bool = main.action_confirmation.visible
	var penalty := CombatRules.get_life_penalty(main.player_state)
	_free_main(main)
	if asked or penalty != 0:
		return _fail("Back during a fight should not offer to abandon (dialog %s, penalty %d)." % [asked, penalty])
	return true

## Closing the app mid-dungeon is not an abandon: the run is saved and Load resumes it in the
## dungeon with the run XP intact and no death penalty.
func _check_app_close_still_resumes() -> bool:
	var main: Control = await _main_in_dungeon()
	main._persist_run_checkpoint()
	main.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	_free_main(main)
	var resumed := _new_main()
	await process_frame
	resumed._load_game()
	var in_run: bool = not resumed.dungeon.is_empty() and resumed.dungeon_explore_view.visible
	var run_experience := int(resumed.player_state.get("dungeon_experience", 0))
	var penalty := CombatRules.get_life_penalty(resumed.player_state)
	_free_main(resumed)
	if not in_run or run_experience != RUN_EXPERIENCE or penalty != 0:
		return _fail("Closing the app should save and resume the run (in run %s, run XP %d, penalty %d)." % [in_run, run_experience, penalty])
	return true
