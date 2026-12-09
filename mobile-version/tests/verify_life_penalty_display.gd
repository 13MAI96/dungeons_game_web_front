extends SceneTree
## Verifies DNG-46: the life display and the low-life warning use the maximum life after the death
## penalty (CombatRules.get_effective_max_life(): `life` minus `life_sequel_penalty`, until the
## next level up), not the raw `life` stat.
## - after a death, the life bar of the exploration view, the hub and the fight panel reads
##   "6/6" (not "6/10") and its track is full;
## - a sanctuary ("fully restored") fills the life bar;
## - the low-life warning measures against the reduced maximum;
## - the "(max −N until level up)" hint shows only while a penalty is active (EN and ES) and is
##   gone after a level up.
## Run: godot --headless --path . -s res://tests/verify_life_penalty_display.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const TEST_SAVE_PATH := "user://verify_life_penalty_display.json"
const TEST_SETTINGS_PATH := "user://verify_life_penalty_display.cfg"
## Raw maximum life of a new level-1 player.
const RAW_MAX_LIFE := 10
## Death penalty used by the checks: the "6/10" case of the ticket (maximum life 10 − 4 = 6).
const PENALTY := 4
## A level-1 Rat for the fight panel (same as tests/verify_run_safety.gd).
const RAT := {"name": "Rat", "level": 1, "life": 1, "current_life": 1, "max_life": 1, "armor": 0, "speed": 1, "strength": 1, "mana": 0, "experience": 4, "attacks": []}

func _init() -> void:
	_reset_files("en")
	var checks: Array[Callable] = [
		_check_bars_show_reduced_maximum,
		_check_sanctuary_fills_bar,
		_check_low_life_warning_uses_reduced_maximum,
		_check_hint_only_with_penalty,
		_check_hint_spanish,
		_check_hint_gone_after_level_up,
	]
	for check: Callable in checks:
		var passed: bool = await check.call()
		if not passed:
			return
	_reset_files("en")
	TranslationServer.set_locale("en")
	print("verify_life_penalty_display: all checks passed")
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

## Reports the failure, cleans up and ends the test with exit code 1.
func _fail(message: String) -> bool:
	push_error(message)
	_reset_files("en")
	TranslationServer.set_locale("en")
	quit(1)
	return false

## A `columns` x 1 row of empty, visible cells with the entrance on (1, 1); `special` maps
## "column,row" to a location type.
func _grid(columns: int, special: Dictionary = {}) -> Dictionary:
	var locations: Array = []
	for column in range(1, columns + 1):
		var cell := {"column": column, "row": 1, "type": DungeonGenerator.LOCATION_EMPTY, "visible": true, "visited": false, "content": {}}
		cell["type"] = String(special.get("%d,1" % column, cell["type"]))
		if column == 1:
			cell["type"] = DungeonGenerator.LOCATION_ENTRANCE
		locations.append(cell)
	return {"number_of_columns": columns, "number_of_rows": 1, "locations": locations}

## Starts a new level-1 game (10 life) with a death penalty of `penalty` and current life
## `current_life`, inside `dungeon` on its entrance, and shows the exploration view.
func _main_with_penalty(dungeon: Dictionary, penalty: int, current_life: int) -> Control:
	var main := _new_main()
	await process_frame  # let the scene build its UI before using it
	main._start_new_game()
	main.player_state["life_sequel_active"] = penalty > 0
	main.player_state["life_sequel_penalty"] = penalty
	main.player_state["current_life"] = current_life
	CombatRules.begin_dungeon_experience(main.player_state)
	main.dungeon = dungeon
	main.current_location = DungeonGenerator.get_location(dungeon, 1, 1)
	main.previous_location = {}
	main.active_monster_location = {}
	main._mark_visible_locations()
	main._render_map()
	main._update_direction_buttons()
	main._update_exploration_actions()
	main._show_dungeon_explore_view()
	main._apply_player_stats()
	await process_frame
	return main

## Life row ("LifeStatBar") of a stat bar container.
func _life_row(container: Node) -> Node:
	return container.get_node_or_null("LifeStatBar")

## "current/max" text of the life row of `container`, or "" when there is none.
func _life_value(container: Node) -> String:
	var row := _life_row(container)
	return "" if row == null else String((row.get_node("Value") as Label).text)

## True when the life bar track of `container` is full (value equals its maximum).
func _life_bar_full(container: Node) -> bool:
	var bar := _life_row(container).get_node("Bar") as ProgressBar
	return is_equal_approx(bar.value, bar.max_value)

## Text of the penalty hint in `container`, or "" when there is no hint.
func _hint_text(container: Node) -> String:
	var hint := container.get_node_or_null("LifePenaltyHint") as Label
	return "" if hint == null else String(hint.text)

## Title of the open result modal, or "" when it is closed.
func _open_warning_title(main: Control) -> String:
	return String(main.game_result_title.text) if main.game_result_modal.visible else ""

# --- checks -------------------------------------------------------------------------------

## A fully healed hero after deaths (life 10, penalty 4, current 6) reads "6/6" with a full
## track in the exploration view, the hub and the fight panel; the monster bar is unchanged.
func _check_bars_show_reduced_maximum() -> bool:
	var effective := RAW_MAX_LIFE - PENALTY
	var main: Control = await _main_with_penalty(_grid(3), PENALTY, effective)
	var exploration := _life_value(main.exploration_stats_container)
	var exploration_full := _life_bar_full(main.exploration_stats_container)
	var hub := _life_value(main.stats_column)
	var hub_full := _life_bar_full(main.stats_column)
	var rat := RAT.duplicate(true)
	main.active_monster_location = {"column": 2, "row": 1, "type": DungeonGenerator.LOCATION_MONSTER, "content": rat}
	main._update_monster_encounter()
	var fight := _life_value(main.encounter_player_stat_bars)
	var fight_full := _life_bar_full(main.encounter_player_stat_bars)
	var monster := _life_value(main.monster_stat_bars)
	var monster_hint := _hint_text(main.monster_stat_bars)
	_free_main(main)
	var expected := "%d/%d" % [effective, effective]
	if CombatRules.get_effective_max_life({"life": RAW_MAX_LIFE, "life_sequel_penalty": PENALTY}) != effective:
		return _fail("get_effective_max_life() should be life minus the penalty (%d)." % effective)
	for screen: Array in [["Exploration", exploration, exploration_full], ["Hub", hub, hub_full], ["Fight panel", fight, fight_full]]:
		if String(screen[1]) != expected or not bool(screen[2]):
			return _fail("%s life bar should read \"%s\" with a full track after a death, got \"%s\"." % [screen[0], expected, screen[1]])
	if monster != "1/1" or monster_hint != "":
		return _fail("The monster life bar should stay \"1/1\" without a hint, got \"%s\" / \"%s\"." % [monster, monster_hint])
	return true

## Entering a sanctuary ("fully restored") with a penalty fills the life bar to the reduced maximum.
func _check_sanctuary_fills_bar() -> bool:
	var main: Control = await _main_with_penalty(_grid(3, {"2,1": DungeonGenerator.LOCATION_SANCTUARY}), PENALTY, 4)
	main.move_player("right")
	await process_frame
	var value := _life_value(main.exploration_stats_container)
	var full := _life_bar_full(main.exploration_stats_container)
	_free_main(main)
	var expected := "%d/%d" % [RAW_MAX_LIFE - PENALTY, RAW_MAX_LIFE - PENALTY]
	if value != expected or not full:
		return _fail("A sanctuary should fill the life bar (\"%s\"), got \"%s\"." % [expected, value])
	return true

## With maximum life 6 the 30 % threshold is 2 (not the 3 of the raw 10): 3 life gives no warning,
## 2 life does.
func _check_low_life_warning_uses_reduced_maximum() -> bool:
	var main: Control = await _main_with_penalty(_grid(5), PENALTY, 3)
	main.move_player("right")
	var title_at_three := _open_warning_title(main)
	main._hide_game_result()
	main.player_state["current_life"] = 2
	main.move_player("right")
	var title_at_two := _open_warning_title(main)
	_free_main(main)
	if title_at_three != "":
		return _fail("3 of 6 maximum life (50 %%) should not warn, got \"%s\"." % title_at_three)
	if title_at_two != "Low life":
		return _fail("2 of 6 maximum life (33 %%, at the threshold of 2) should warn, got \"%s\"." % title_at_two)
	return true

## The hint follows the life row on every player screen only while a penalty is active.
func _check_hint_only_with_penalty() -> bool:
	var main: Control = await _main_with_penalty(_grid(3), 0, RAW_MAX_LIFE)
	var no_penalty_hints := _hint_text(main.exploration_stats_container) + _hint_text(main.stats_column)
	var no_penalty_value := _life_value(main.exploration_stats_container)
	main.player_state["life_sequel_active"] = true
	main.player_state["life_sequel_penalty"] = PENALTY
	main.player_state["current_life"] = RAW_MAX_LIFE - PENALTY
	main._apply_player_stats()
	var exploration_hint := _hint_text(main.exploration_stats_container)
	var hub_hint := _hint_text(main.stats_column)
	var hint_after_life_row: bool = main.exploration_stats_container.get_node("LifePenaltyHint").get_index() == _life_row(main.exploration_stats_container).get_index() + 1
	_free_main(main)
	if no_penalty_hints != "" or no_penalty_value != "10/10":
		return _fail("Without a penalty the life bar should read \"10/10\" with no hint, got \"%s\" / \"%s\"." % [no_penalty_value, no_penalty_hints])
	var expected := "(max −%d until level up)" % PENALTY
	if exploration_hint != expected or hub_hint != expected:
		return _fail("The penalty hint should read \"%s\", got \"%s\" / \"%s\"." % [expected, exploration_hint, hub_hint])
	if not hint_after_life_row:
		return _fail("The penalty hint should sit right under the life row.")
	return true

## Spanish (Argentine voseo locale) wording of the hint.
func _check_hint_spanish() -> bool:
	_reset_files("es")
	var main: Control = await _main_with_penalty(_grid(3), PENALTY, RAW_MAX_LIFE - PENALTY)
	var hint := _hint_text(main.exploration_stats_container)
	_free_main(main)
	_reset_files("en")
	TranslationServer.set_locale("en")
	var expected := "(máx. −%d hasta subir de nivel)" % PENALTY
	if hint != expected:
		return _fail("The Spanish penalty hint should read \"%s\", got \"%s\"." % [expected, hint])
	return true

## A level up clears the penalty: the hint disappears, the bar shows the raw maximum again and
## current life rises by the life regained (DNG-53 g), so a healed hero reads "10/10".
func _check_hint_gone_after_level_up() -> bool:
	var main: Control = await _main_with_penalty(_grid(3), PENALTY, RAW_MAX_LIFE - PENALTY)
	var hint_before := _hint_text(main.stats_column)
	main.player_state["current_experience"] = CombatRules.get_experience_threshold(1)
	CombatRules.convert_available_level_ups(main.player_state)
	main._apply_player_stats()
	var hint_after := _hint_text(main.stats_column) + _hint_text(main.exploration_stats_container)
	var value_after := _life_value(main.stats_column)
	_free_main(main)
	if hint_before == "":
		return _fail("The hint should be shown before the level up.")
	if hint_after != "":
		return _fail("The hint should disappear after a level up, got \"%s\"." % hint_after)
	var expected := "%d/%d" % [RAW_MAX_LIFE, RAW_MAX_LIFE]
	if value_after != expected:
		return _fail("After a level up the life bar should use the raw maximum and refill the regained life (\"%s\"), got \"%s\"." % [expected, value_after])
	return true
