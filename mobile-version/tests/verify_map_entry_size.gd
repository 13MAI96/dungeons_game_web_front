extends SceneTree
## Verifies DNG-47: with a death penalty active (the "(max −N until level up)" hint under the life
## bar, DNG-46) the dungeon map is drawn at its full size on the first frame after entering a
## dungeon, both with Explore (start_dungeon_exploration()) and when a saved run is loaded
## (_resume_run()). Before the fix the freshly built hint wrapped word by word until it got its
## width, the HUD looked hundreds of pixels tall and the map came out at about half size until
## the first step redrew it.
## The expected size is the one a step gives (a step redraws the map with _render_map()).
## DNG-55: the map uses the space it has. A 5x5 map and a level-25 map (5x7 visible window) get
## the largest cell that fits the space between the HUD and the actions, limited by the width or
## the height (or by MAP_CELL_MAX, which this phone never reaches), never smaller; and a map drawn
## while the action area measured a stale, taller size grows back once that area settles.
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
## Visible map window of a large dungeon (main.gd MAP_VIEW_COLUMNS x MAP_VIEW_ROWS).
const MAP_VIEW_COLUMNS := 5
const MAP_VIEW_ROWS := 7
## Height forced on the action area to simulate a stale, too tall measurement (DNG-55 refit check).
const STALE_ACTIONS_HEIGHT := 500.0

func _init() -> void:
	var original_size := get_root().size
	get_root().size = SCREEN_SIZE
	var checks: Array[Callable] = [
		_check_explore_entry_size,
		_check_resumed_run_size,
		_check_map_fills_area.bind(1, 5, 5),
		_check_map_fills_area.bind(25, MAP_VIEW_COLUMNS, MAP_VIEW_ROWS),
		_check_refit_after_actions_settle,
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

## Lets the layout settle: container sorts and the deferred map refit run over a few frames.
func _settle() -> void:
	for frame in 4:
		await process_frame

## A dungeon generated for `level` whose visible window is `columns` x `rows` (searching seeds;
## below level 10 maps are 5 columns by 5 to 7 rows, from level 10 they exceed the 5x7 window).
func _dungeon_with_window(level: int, columns: int, rows: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	for seed in range(1, 500):
		rng.seed = seed
		var dungeon := DungeonGenerator.create_dungeon(1, rng, level)
		if mini(int(dungeon["number_of_columns"]), MAP_VIEW_COLUMNS) == columns and mini(int(dungeon["number_of_rows"]), MAP_VIEW_ROWS) == rows:
			return dungeon
	return {}

## Largest cell (px) that fits the space the map really has: the exploration view minus the HUD
## and the action area as laid out, minus the map margins, frame padding and cell separations.
## Measured from the laid-out controls, independently of main._get_map_cell_size().
## Returns {"cell", "by_width", "by_height"} (the two limits before the MAP_CELL_* clamp).
func _cell_that_fits(main: Control, columns: int, rows: int) -> Dictionary:
	var view := main.dungeon_explore_view as Control
	var area := main.get_node("DungeonExploreView/MapArea") as MarginContainer
	var actions := main.get_node("DungeonExploreView/ExploreActions") as Control
	var separation: float = float(main.map_grid.get_theme_constant("h_separation"))
	var frame: float = float(main.MAP_FRAME_PADDING * 2)
	var width: float = view.size.x - area.get_theme_constant("margin_left") - area.get_theme_constant("margin_right") - frame - separation * (columns - 1)
	var height: float = view.size.y - main.explore_hud.size.y - actions.size.y - area.get_theme_constant("margin_top") - area.get_theme_constant("margin_bottom") - frame - separation * (rows - 1)
	var by_width := floori(width / columns)
	var by_height := floori(height / rows)
	return {"cell": clampi(mini(by_width, by_height), main.MAP_CELL_MIN, main.MAP_CELL_MAX), "by_width": by_width, "by_height": by_height}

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

## DNG-55: a `level` dungeon with a `columns` x `rows` visible window, entered from the hub with the
## penalty hint, is drawn with the largest cell that fits (limited by width or height, or by
## MAP_CELL_MAX), so it leaves no empty space it could have used.
func _check_map_fills_area(locale: String, level: int, columns: int, rows: int) -> bool:
	var main: Control = await _main_with_penalty(locale)
	main.player_state["level"] = level
	main.start_dungeon_exploration()
	main.dungeon = _dungeon_with_window(level, columns, rows)
	if main.dungeon.is_empty():
		_free_main(main)
		return _fail("Test setup: no level-%d dungeon with a %dx%d window." % [level, columns, rows])
	main.current_location = DungeonGenerator.get_entrance(main.dungeon)
	main._mark_visible_locations()
	main._render_map()
	await _settle()
	var fit := _cell_that_fits(main, columns, rows)
	var drawn := _drawn_cell_size(main)
	_free_main(main)
	if drawn != int(fit["cell"]):
		return _fail("A level-%d %dx%d map (%s) should use the space it has: cells %d px, %d px fit (width allows %d, height %d)." % [level, columns, rows, locale, drawn, fit["cell"], fit["by_width"], fit["by_height"]])
	return true

## DNG-55: a map drawn while the action area measured a stale, taller size (so the cells came out
## small) is redrawn at the size that fits once the action area settles, even though the HUD did
## not change size (before, only a HUD resize triggered the refit).
func _check_refit_after_actions_settle(locale: String) -> bool:
	var main: Control = await _main_with_penalty(locale)
	main.start_dungeon_exploration()
	await _settle()
	var actions := main.get_node("DungeonExploreView/ExploreActions") as Control
	actions.custom_minimum_size.y = STALE_ACTIONS_HEIGHT
	main._render_map()
	var stale := _drawn_cell_size(main)
	actions.custom_minimum_size.y = 0.0
	await _settle()
	var columns := mini(int(main.dungeon["number_of_columns"]), MAP_VIEW_COLUMNS)
	var rows := mini(int(main.dungeon["number_of_rows"]), MAP_VIEW_ROWS)
	var fit := _cell_that_fits(main, columns, rows)
	var drawn := _drawn_cell_size(main)
	_free_main(main)
	if drawn == stale or drawn != int(fit["cell"]):
		return _fail("(%s) Once the action area settles the map should refit: cells %d px (stale %d px), %d px fit." % [locale, drawn, stale, fit["cell"]])
	return true
