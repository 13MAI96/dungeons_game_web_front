extends SceneTree
## Verifies tap-to-walk on the map (DNG-33): a real tap on a far or diagonal reachable cell walks
## there step by step, each step a normal move (energy, save); a paced walk shows its steps one
## at a time and any other move cancels it; the walk stops on an event (sanctuary message,
## treasure, run-safety warning) but passes through the green entrance unless the entrance is
## the target (DNG-53 a); a tap on a seen wall or on a cell with no known path
## only shows a short message on the feedback line (English and Spanish); an unseen cell next to
## the known area can still be the target; taps during the input cooldown are ignored; seen
## walls are drawn clearly unlike unexplored cells, and the map keeps its cell size on the S23.
## Run: godot --headless --path . -s res://tests/verify_map_tap_to_walk.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const TEST_SAVE_PATH := "user://verify_map_tap_to_walk.json"
const TEST_SETTINGS_PATH := "user://verify_map_tap_to_walk.cfg"
## Maximum and starting energy of the test player: plenty, so no run-safety warning interrupts
## a walk unless a check asks for one.
const TEST_ENERGY := 100
## Step pause of the paced walk checks: long enough to see a step pending between frames.
const PACED_STEP_SECONDS := 0.05
## Samsung Galaxy S23 Ultra screen (physical pixels), where the map must keep its width.
const S23_SCREEN := Vector2i(1440, 3088)
## Smallest brightness gap (0..1) between a seen wall and an unexplored cell.
const MIN_WALL_BRIGHTNESS_GAP := 0.15
## Name of the brick pattern node main.gd draws over seen walls (main.WALL_PATTERN_NODE_NAME).
const WALL_PATTERN_NODE_NAME := "WallPattern"

## Location types by short name, for readable scenario maps.
const WALL := DungeonGenerator.LOCATION_BLOCK
const SANCTUARY := DungeonGenerator.LOCATION_SANCTUARY
const QUEST := DungeonGenerator.LOCATION_QUEST

func _init() -> void:
	_reset_files("en")
	var checks: Array[Callable] = [
		_check_far_tap_walks_and_arrives,
		_check_diagonal_tap_walks_around,
		_check_paced_walk_shows_each_step,
		_check_dpad_cancels_paced_walk,
		_check_walk_stops_on_sanctuary,
		_check_walk_stops_on_treasure,
		_check_walk_stops_on_warning,
		_check_walk_passes_through_entrance,
		_check_walk_to_entrance_stops_there,
		_check_wall_tap_shows_feedback.bind("en", "That's a wall."),
		_check_wall_tap_shows_feedback.bind("es", "Eso es una pared."),
		_check_unreachable_tap_shows_feedback.bind("en", "Can't reach that room."),
		_check_unreachable_tap_shows_feedback.bind("es", "No podés llegar a esa sala."),
		_check_unseen_cell_next_to_known_area,
		_check_unseen_wall_target_stops_next_to_it,
		_check_cooldown_swallows_far_tap,
		_check_walls_look_unlike_unexplored,
		_check_map_keeps_width_on_s23,
	]
	for check: Callable in checks:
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

## Reports `message`, restores English and the test files, and ends the run with exit code 1.
func _fail(message: String) -> bool:
	push_error(message)
	TranslationServer.set_locale("en")
	_reset_files("en")
	quit(1)
	return false

## Starts a new level-1 game with TEST_ENERGY energy in a `columns` x `rows` grid with the
## entrance at column 1, row 1 and the player on `start` ([column, row]). `special` maps
## "column,row" to a location type for the cells that are not empty; the cells listed in
## `unseen` ("column,row") start unexplored, every other cell is seen. Walks take no time
## (map_walk_step_seconds = 0) unless a check changes it. Waits for the layout and for the
## input cooldown, so the next real tap counts.
func _main_in_dungeon(columns: int, rows: int, start: Array, special: Dictionary = {}, unseen: Array = []) -> Control:
	var main := _new_main()
	await process_frame  # let the scene build its UI before using it
	main._start_new_game()
	CombatRules.begin_dungeon_experience(main.player_state)
	main.player_state["energy"] = TEST_ENERGY
	main.player_state["current_energy"] = TEST_ENERGY
	main.map_walk_step_seconds = 0.0
	var locations: Array = []
	for row in range(1, rows + 1):
		for column in range(1, columns + 1):
			var key := "%d,%d" % [column, row]
			var type := String(special.get(key, DungeonGenerator.LOCATION_EMPTY))
			if column == 1 and row == 1:
				type = DungeonGenerator.LOCATION_ENTRANCE
			locations.append({"column": column, "row": row, "type": type, "visible": not unseen.has(key), "visited": false, "content": {}})
	main.dungeon = {"number_of_columns": columns, "number_of_rows": rows, "locations": locations}
	main.current_location = DungeonGenerator.get_location(main.dungeon, int(start[0]), int(start[1]))
	main.previous_location = {}
	main.active_monster_location = {}
	main._mark_visible_locations()
	main._render_map()
	main._update_direction_buttons()
	main._update_exploration_actions()
	main._apply_player_stats()
	main._show_dungeon_explore_view()
	await _settle(main)
	return main

## Lets the layout run and the input cooldown of the last screen change run out.
func _settle(main: Control) -> void:
	await process_frame
	await process_frame
	await _wait_for_cooldown(main)

## Waits until the input cooldown started by the last screen or modal change has run out, so a
## real tap is not swallowed.
func _wait_for_cooldown(main: Control) -> void:
	while main.is_input_cooldown_active():
		await create_timer(0.05).timeout

## A real tap (left mouse press + release, which is what a touch emulates) at `position` in
## viewport coordinates, through the viewport and the GUI.
func _tap_at(position: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = position
		event.global_position = position
		get_root().push_input(event, true)

## The rendered map cell of [column, row] (cells are added row by row inside the window).
func _cell(main: Control, column: int, row: int) -> Control:
	var window: Dictionary = main._get_map_window()
	var index := (row - int(window["start_row"])) * int(window["columns"]) + (column - int(window["start_column"]))
	return main.map_cells[index]

## Waits for the cooldown, taps the centre of the map cell of [column, row] and lets the frame run.
func _tap_cell(main: Control, column: int, row: int) -> void:
	await _wait_for_cooldown(main)
	_tap_at(_cell(main, column, row).get_global_rect().get_center())
	await process_frame

## The player's current [column, row].
func _position(main: Control) -> Array:
	return [int(main.current_location["column"]), int(main.current_location["row"])]

## The player's current energy.
func _energy(main: Control) -> int:
	return int(main.player_state["current_energy"])

## The player's [column, row] stored in the saved run, or [] when no run is saved.
func _saved_position() -> Array:
	var result := SaveGame.load_player(CombatRules.create_default_player(), TEST_SAVE_PATH)
	var run := result.get("run", {}) as Dictionary
	return run.get("current", []) as Array

## Perceived brightness (0..1) of `color`.
func _brightness(color: Color) -> float:
	return 0.299 * color.r + 0.587 * color.g + 0.114 * color.b

## The background colour drawn on the map cell of [column, row] (its first child, a ColorRect).
func _cell_color(main: Control, column: int, row: int) -> Color:
	return (_cell(main, column, row).get_child(0) as ColorRect).color

# --- walking ------------------------------------------------------------------------------

## A tap on a cell five steps away walks there: five moves, five energy, the run saved on the
## destination, no message and no walk left running.
func _check_far_tap_walks_and_arrives() -> bool:
	var main: Control = await _main_in_dungeon(5, 5, [2, 3])
	await _tap_cell(main, 5, 5)
	var position := _position(main)
	var energy := _energy(main)
	var saved := _saved_position()
	var message := String(main.explore_message)
	var still_walking: bool = main.is_map_walk_active()
	_free_main(main)
	if position != [5, 5] or energy != TEST_ENERGY - 5 * CombatRules.ENERGY_MOVE_COST:
		return _fail("A tap 5 steps away should walk there for 5 energy (at %s, energy %d)." % [position, energy])
	if saved != [5, 5]:
		return _fail("Each step should save the run like a D-pad move; saved at %s." % [saved])
	if message != "" or still_walking:
		return _fail("A finished walk should leave no message and no walk running (\"%s\", %s)." % [message, still_walking])
	return true

## A tap on a diagonal cell walks there along the shortest known path, around a wall.
func _check_diagonal_tap_walks_around() -> bool:
	var main: Control = await _main_in_dungeon(3, 3, [2, 2], {"3,2": WALL})
	await _tap_cell(main, 3, 3)
	var position := _position(main)
	var energy := _energy(main)
	_free_main(main)
	if position != [3, 3] or energy != TEST_ENERGY - 2 * CombatRules.ENERGY_MOVE_COST:
		return _fail("A diagonal tap should walk there in 2 steps around the wall (at %s, energy %d)." % [position, energy])
	return true

## With a step pause the first step is taken at once, the rest one per pause, and the walk
## arrives in the end.
func _check_paced_walk_shows_each_step() -> bool:
	var main: Control = await _main_in_dungeon(5, 1, [1, 1])
	main.map_walk_step_seconds = PACED_STEP_SECONDS
	await _tap_cell(main, 5, 1)
	var first_step := _position(main)
	var walking: bool = main.is_map_walk_active()
	var waited := 0.0
	while main.is_map_walk_active() and waited < 2.0:
		await create_timer(PACED_STEP_SECONDS).timeout
		waited += PACED_STEP_SECONDS
	var arrived := _position(main)
	_free_main(main)
	if first_step != [2, 1] or not walking:
		return _fail("A paced walk should take one step at once and keep walking (at %s, walking %s)." % [first_step, walking])
	if arrived != [5, 1]:
		return _fail("A paced walk should arrive in the end, stopped at %s." % [arrived])
	return true

## A D-pad move during a paced walk cancels the rest of the walk.
func _check_dpad_cancels_paced_walk() -> bool:
	var main: Control = await _main_in_dungeon(5, 2, [1, 1])
	main.map_walk_step_seconds = PACED_STEP_SECONDS
	await _tap_cell(main, 5, 1)
	main.move_player("down")
	var walking: bool = main.is_map_walk_active()
	await create_timer(PACED_STEP_SECONDS * 4.0).timeout
	var position := _position(main)
	_free_main(main)
	if walking or position != [2, 2]:
		return _fail("A D-pad move should cancel the walk (walking %s, at %s)." % [walking, position])
	return true

## The walk stops on a fresh sanctuary, which shows its message.
func _check_walk_stops_on_sanctuary() -> bool:
	var main: Control = await _main_in_dungeon(5, 1, [2, 1], {"4,1": SANCTUARY})
	await _tap_cell(main, 5, 1)
	var position := _position(main)
	var message := String(main.explore_message)
	_free_main(main)
	if position != [4, 1] or message == "":
		return _fail("The walk should stop on the sanctuary with its message (at %s, \"%s\")." % [position, message])
	return true

## The walk stops on an unresolved treasure, with Collect Treasure shown.
func _check_walk_stops_on_treasure() -> bool:
	var main: Control = await _main_in_dungeon(5, 1, [2, 1], {"4,1": QUEST})
	await _tap_cell(main, 5, 1)
	var position := _position(main)
	var treasure_shown: bool = main.collect_treasure_button.visible
	_free_main(main)
	if position != [4, 1] or not treasure_shown:
		return _fail("The walk should stop on the treasure (at %s, Collect Treasure %s)." % [position, treasure_shown])
	return true

## The walk stops on the step that opens a run-safety warning (low energy here).
func _check_walk_stops_on_warning() -> bool:
	var main: Control = await _main_in_dungeon(5, 1, [2, 1])
	# One step brings energy to the low-energy threshold (25% of 100).
	main.player_state["current_energy"] = 26
	await _tap_cell(main, 5, 1)
	var position := _position(main)
	var warning_shown: bool = main.is_run_warning_visible()
	var walking: bool = main.is_map_walk_active()
	_free_main(main)
	if position != [3, 1] or not warning_shown or walking:
		return _fail("The walk should stop on the step that warns (at %s, warning %s, walking %s)." % [position, warning_shown, walking])
	return true

## A walk whose target lies beyond the entrance passes over it without stopping (DNG-53 a):
## before, it stopped silently on the green entrance.
func _check_walk_passes_through_entrance() -> bool:
	# 2x2: from the bottom-left the only way to the top-right passes over the entrance (1,1).
	var main: Control = await _main_in_dungeon(2, 2, [1, 2], {"2,2": WALL})
	await _tap_cell(main, 2, 1)
	var position := _position(main)
	var walking: bool = main.is_map_walk_active()
	_free_main(main)
	if position != [2, 1] or walking:
		return _fail("The walk should pass through the entrance to the target (at %s, walking %s)." % [position, walking])
	return true

## A walk whose target is the entrance ends there, where Retreat is possible.
func _check_walk_to_entrance_stops_there() -> bool:
	var main: Control = await _main_in_dungeon(3, 1, [3, 1])
	await _tap_cell(main, 1, 1)
	var position := _position(main)
	var retreat_enabled: bool = not main.retreat_button.disabled
	_free_main(main)
	if position != [1, 1] or not retreat_enabled:
		return _fail("A walk to the entrance should end on it (at %s, Retreat enabled %s)." % [position, retreat_enabled])
	return true

# --- taps that cannot walk ----------------------------------------------------------------

## A tap on a far seen wall and on a neighbouring wall shows "That's a wall" in `locale` on the
## feedback line and neither moves nor spends energy.
func _check_wall_tap_shows_feedback(locale: String, expected: String) -> bool:
	_reset_files(locale)
	var main: Control = await _main_in_dungeon(5, 5, [2, 2], {"5,5": WALL, "3,2": WALL})
	var failure := ""
	for wall: Array in [[5, 5], [3, 2]]:
		main.explore_message = ""
		await _tap_cell(main, int(wall[0]), int(wall[1]))
		var feedback := String(main.explore_feedback.text)
		if _position(main) != [2, 2] or _energy(main) != TEST_ENERGY or feedback != expected:
			failure = "A tap on the wall %s (%s) should only show \"%s\" (at %s, energy %d, feedback \"%s\")." % [
				wall, locale, expected, _position(main), _energy(main), feedback]
			break
	_free_main(main)
	_reset_files("en")
	TranslationServer.set_locale("en")
	if failure != "":
		return _fail(failure)
	return true

## A tap on a seen floor cell walled in on every side, and on an unseen cell far from the known
## area, shows "Can't reach that room" in `locale` and neither moves nor spends energy.
func _check_unreachable_tap_shows_feedback(locale: String, expected: String) -> bool:
	_reset_files(locale)
	# (4,4) is seen floor enclosed by walls; (1,5) is unseen and next to unseen cells only.
	var special := {"4,3": WALL, "3,4": WALL, "5,4": WALL, "4,5": WALL}
	var unseen := ["1,4", "1,5", "2,5"]
	var main: Control = await _main_in_dungeon(5, 5, [2, 2], special, unseen)
	var failure := ""
	for target: Array in [[4, 4], [1, 5]]:
		main.explore_message = ""
		await _tap_cell(main, int(target[0]), int(target[1]))
		var feedback := String(main.explore_feedback.text)
		if _position(main) != [2, 2] or _energy(main) != TEST_ENERGY or feedback != expected:
			failure = "A tap on the unreachable cell %s (%s) should only show \"%s\" (at %s, energy %d, feedback \"%s\")." % [
				target, locale, expected, _position(main), _energy(main), feedback]
			break
	_free_main(main)
	_reset_files("en")
	TranslationServer.set_locale("en")
	if failure != "":
		return _fail(failure)
	return true

## An unseen cell next to the known area can be tapped: the walk goes through seen cells and
## takes its last step into the unknown.
func _check_unseen_cell_next_to_known_area() -> bool:
	var main: Control = await _main_in_dungeon(5, 1, [1, 1], {}, ["4,1", "5,1"])
	await _tap_cell(main, 4, 1)
	var position := _position(main)
	var revealed := bool(DungeonGenerator.get_location(main.dungeon, 5, 1).get("visible", false))
	_free_main(main)
	if position != [4, 1] or not revealed:
		return _fail("A tap on an unseen cell next to the known area should walk into it (at %s, next cell revealed %s)." % [position, revealed])
	return true

## When the unseen target turns out to be a wall, the walk stops next to it with the wall message.
func _check_unseen_wall_target_stops_next_to_it() -> bool:
	var main: Control = await _main_in_dungeon(5, 1, [1, 1], {"4,1": WALL}, ["4,1", "5,1"])
	await _tap_cell(main, 4, 1)
	var position := _position(main)
	var feedback := String(main.explore_feedback.text)
	_free_main(main)
	if position != [3, 1] or feedback != TranslationServer.translate("MAP_TAP_WALL"):
		return _fail("A walk to an unseen wall should stop next to it with the wall message (at %s, \"%s\")." % [position, feedback])
	return true

## Right after a screen change the input cooldown swallows a far tap too.
func _check_cooldown_swallows_far_tap() -> bool:
	var main: Control = await _main_in_dungeon(5, 5, [2, 2])
	main._start_input_cooldown()  # what any screen or modal change does
	_tap_at(_cell(main, 5, 5).get_global_rect().get_center())
	await process_frame
	var during_cooldown := _position(main)
	await _tap_cell(main, 5, 5)
	var after_cooldown := _position(main)
	_free_main(main)
	if during_cooldown != [2, 2]:
		return _fail("A far tap during the input cooldown should be ignored, moved to %s." % [during_cooldown])
	if after_cooldown != [5, 5]:
		return _fail("After the cooldown a far tap should walk, got %s." % [after_cooldown])
	return true

# --- wall look and map size ---------------------------------------------------------------

## A seen wall carries the brick pattern and a background clearly brighter than an unexplored
## cell; unexplored cells and floor cells carry no pattern.
func _check_walls_look_unlike_unexplored() -> bool:
	var main: Control = await _main_in_dungeon(5, 5, [2, 2], {"3,2": WALL, "5,5": WALL}, ["5,5", "4,5"])
	var seen_wall := _cell(main, 3, 2)
	var unseen_wall := _cell(main, 5, 5)
	var floor_cell := _cell(main, 2, 3)
	var wall_brightness := _brightness(_cell_color(main, 3, 2))
	var unseen_brightness := _brightness(_cell_color(main, 4, 5))
	var unseen_wall_brightness := _brightness(_cell_color(main, 5, 5))
	var seen_has_pattern := seen_wall.get_node_or_null(WALL_PATTERN_NODE_NAME) != null
	var unseen_has_pattern := unseen_wall.get_node_or_null(WALL_PATTERN_NODE_NAME) != null
	var floor_has_pattern := floor_cell.get_node_or_null(WALL_PATTERN_NODE_NAME) != null
	_free_main(main)
	if not seen_has_pattern or unseen_has_pattern or floor_has_pattern:
		return _fail("Only seen walls should carry the brick pattern (seen %s, unseen %s, floor %s)." % [seen_has_pattern, unseen_has_pattern, floor_has_pattern])
	if wall_brightness - unseen_brightness < MIN_WALL_BRIGHTNESS_GAP:
		return _fail("A seen wall should be clearly brighter than an unexplored cell (%.2f vs %.2f)." % [wall_brightness, unseen_brightness])
	if not is_equal_approx(unseen_wall_brightness, unseen_brightness):
		return _fail("An unseen wall should look like any other unexplored cell.")
	return true

## On the S23 the map keeps the cell size it has without any message, also while the wall or
## unreachable feedback is shown.
func _check_map_keeps_width_on_s23() -> bool:
	var original_size := get_root().size
	get_root().size = S23_SCREEN
	await process_frame
	var main: Control = await _main_in_dungeon(5, 7, [2, 4], {"5,7": WALL})
	var cell_size_before: int = main._get_map_cell_size()
	var grid_width_before: float = main.map_grid.size.x
	await _tap_cell(main, 5, 7)
	await process_frame
	var cell_size_after: int = main._get_map_cell_size()
	var grid_width_after: float = main.map_grid.size.x
	var feedback := String(main.explore_feedback.text)
	_free_main(main)
	get_root().size = original_size
	await process_frame
	if feedback == "":
		return _fail("The wall feedback should be shown on the S23.")
	if cell_size_before != cell_size_after or not is_equal_approx(grid_width_before, grid_width_after):
		return _fail("The map should keep its size on the S23 with the feedback (cell %d -> %d, width %.0f -> %.0f)." % [
			cell_size_before, cell_size_after, grid_width_before, grid_width_after])
	return true
