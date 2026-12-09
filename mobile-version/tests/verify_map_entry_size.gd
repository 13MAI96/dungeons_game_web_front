extends SceneTree
## Verifies DNG-47: with a death penalty active (the "(max −N until level up)" hint under the life
## bar, DNG-46) the dungeon map is drawn at its full size on the first frame after entering a
## dungeon, both with Explore (start_dungeon_exploration()) and when a saved run is loaded
## (_resume_run()). Before the fix the freshly built hint wrapped word by word until it got its
## width, the HUD looked hundreds of pixels tall and the map came out at about half size until
## the first step redrew it.
## The expected size is the one a step gives (a step redraws the map with _render_map()).
## Run: godot --headless --path . -s res://tests/verify_map_entry_size.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const TEST_SAVE_PATH := "user://verify_map_entry_size.json"
const TEST_SETTINGS_PATH := "user://verify_map_entry_size.cfg"
## Galaxy S23 screen (physical pixels), the phone of the bug report.
const SCREEN_SIZE := Vector2i(1440, 3088)
## Death penalty of the checks (maximum life 10 − 4 = 6), as in tests/verify_life_penalty_display.gd.
const PENALTY := 4

func _init() -> void:
	var original_size := get_root().size
	get_root().size = SCREEN_SIZE
	var checks: Array[Callable] = [
		_check_explore_entry_size,
		_check_resumed_run_size,
	]
	var passed := true
	for check: Callable in checks:
		for locale: String in ["en", "es"]:
			passed = await check.call(locale)
			if not passed:
				break
		if not passed:
			break
	get_root().size = original_size
	_reset_files("en")
	TranslationServer.set_locale("en")
	if passed:
		print("verify_map_entry_size: all checks passed")
		quit(0)

# --- helpers ----------------------------------------------------------------------------

## Clears the test save and writes settings for `locale` with the tutorial already seen.
func _reset_files(locale: String) -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale(locale, TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)

## Instantiates the real main scene in `locale` with a level-1 hero carrying the death penalty,
## shown on the hub (the screen Explore is tapped on).
func _main_with_penalty(locale: String) -> Control:
	_reset_files(locale)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	await process_frame  # let the scene build its UI before using it
	main._start_new_game()
	main.player_state["life_sequel_active"] = true
	main.player_state["life_sequel_penalty"] = PENALTY
	main.player_state["current_life"] = int(main.player_state["life"]) - PENALTY
	main._apply_player_stats()
	await process_frame
	return main

## Removes and frees a main scene created by _main_with_penalty().
func _free_main(main: Control) -> void:
	get_root().remove_child(main)
	main.free()

## Side (px) of the map cells as currently drawn.
func _drawn_cell_size(main: Control) -> int:
	return int((main.map_grid.get_child(0) as Control).custom_minimum_size.x)

## Compares the cell size drawn on the first frame with the one a step draws (a step calls
## _render_map()); returns "" when they match, otherwise the failure message.
func _compare_with_step(main: Control, where: String) -> String:
	var hint_shown: bool = main.exploration_stats_container.get_node_or_null("LifePenaltyHint") != null
	var first_frame := _drawn_cell_size(main)
	main._render_map()
	var after_step := _drawn_cell_size(main)
	if not hint_shown:
		return "%s the penalty hint should be shown under the life bar." % where
	if first_frame != after_step:
		return "%s the map should be drawn at its full size on the first frame (cells %d px, after a step %d px)." % [where, first_frame, after_step]
	return ""

## Reports the failure and ends the test with exit code 1.
func _fail(message: String) -> bool:
	push_error(message)
	_reset_files("en")
	TranslationServer.set_locale("en")
	quit(1)
	return false

# --- checks -------------------------------------------------------------------------------

## Tapping Explore with the penalty: the first frame already shows the map at its full size.
func _check_explore_entry_size(locale: String) -> bool:
	var main: Control = await _main_with_penalty(locale)
	main.start_dungeon_exploration()
	await process_frame
	var failure := _compare_with_step(main, "After Explore (%s)" % locale)
	_free_main(main)
	return true if failure == "" else _fail(failure)

## Loading a saved run with the penalty: the first frame already shows the map at its full size.
func _check_resumed_run_size(locale: String) -> bool:
	var main: Control = await _main_with_penalty(locale)
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	var dungeon := DungeonGenerator.create_dungeon(1, rng, 1)
	var entrance := DungeonGenerator.get_entrance(dungeon)
	CombatRules.begin_dungeon_experience(main.player_state)
	var resumed: bool = main._resume_run({"dungeon": dungeon, "current": [int(entrance["column"]), int(entrance["row"])]})
	await process_frame
	var failure := "" if resumed else "The saved run should load."
	if failure == "":
		failure = _compare_with_step(main, "After loading a run (%s)" % locale)
	_free_main(main)
	return true if failure == "" else _fail(failure)
