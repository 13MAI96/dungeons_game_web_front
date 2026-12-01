extends SceneTree
## Verifies the map interaction polish (DNG-20): a real tap on a map cell next to the player
## moves there exactly like the D-pad (same energy, location and save), taps on any other cell
## do nothing, the input cooldown still swallows taps, the entrance ring and the entrance arrow
## do not swallow taps, small cells keep a usable tap target, the Rest, Sanctuary and treasure
## messages clear on the next move, and the D-pad, Rest and Retreat buttons keep their place
## when Collect Treasure appears (1080x2220 and 1440x3088, English and Spanish).
## Run: godot --headless --path . -s res://tests/verify_map_interaction.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")
const TEST_SAVE_PATH := "user://verify_map_interaction.json"
const TEST_SETTINGS_PATH := "user://verify_map_interaction.cfg"
## Phone screens (physical pixels) whose exploration layout must not shift.
const SCREEN_SIZES := [Vector2i(1080, 2220), Vector2i(1440, 3088)]
## A quest roll that always succeeds, so collecting the treasure never hurts the player.
const QUEST_SUCCESS_ROLL := 0.99

func _init() -> void:
	_reset_files("en")
	var checks: Array[Callable] = [
		_check_tap_moves_like_dpad,
		_check_tap_each_neighbour,
		_check_other_cells_do_nothing,
		_check_blocked_neighbour_does_nothing,
		_check_cooldown_swallows_cell_tap,
		_check_markers_do_not_swallow_taps,
		_check_small_cells_have_large_tap_target,
		_check_rest_message_clears_after_tap_move,
		_check_sanctuary_message_clears_on_next_move,
		_check_treasure_message_clears_on_next_move,
		_check_layout_does_not_shift.bind("en"),
		_check_layout_does_not_shift.bind("es"),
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

## Starts a new level-1 game in a `columns` x `rows` grid of empty cells with the entrance at
## column 1, row 1 and the player on `start` ([column, row]). `special` maps "column,row" to a
## location type (BLOCK, SANCTUARY, QUEST...) for the cells that are not empty. Every cell is
## visible. Waits for the layout and for the input cooldown, so the next real tap counts.
func _main_in_dungeon(columns: int, rows: int, start: Array, special: Dictionary = {}) -> Control:
	var main := _new_main()
	await process_frame  # let the scene build its UI before using it
	main._start_new_game()
	CombatRules.begin_dungeon_experience(main.player_state)
	var locations: Array = []
	for row in range(1, rows + 1):
		for column in range(1, columns + 1):
			var type := String(special.get("%d,%d" % [column, row], DungeonGenerator.LOCATION_EMPTY))
			if column == 1 and row == 1:
				type = DungeonGenerator.LOCATION_ENTRANCE
			locations.append({"column": column, "row": row, "type": type, "visible": true, "visited": false, "content": {}})
	main.dungeon = {"number_of_columns": columns, "number_of_rows": rows, "locations": locations}
	main.current_location = DungeonGenerator.get_location(main.dungeon, int(start[0]), int(start[1]))
	main.previous_location = {}
	main.active_monster_location = {}
	main._mark_visible_locations()
	main._render_map()
	main._update_direction_buttons()
	main._update_exploration_actions()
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

## Waits for the cooldown, then taps the centre of `control` and lets the frame run.
func _tap(main: Control, control: Control) -> void:
	await _wait_for_cooldown(main)
	_tap_at(control.get_global_rect().get_center())
	await process_frame

## The rendered map cell of [column, row] (cells are added row by row inside the window).
func _cell(main: Control, column: int, row: int) -> Control:
	var window: Dictionary = main._get_map_window()
	var index := (row - int(window["start_row"])) * int(window["columns"]) + (column - int(window["start_column"]))
	return main.map_cells[index]

## Waits for the cooldown and taps the map cell of [column, row].
func _tap_cell(main: Control, column: int, row: int) -> void:
	await _tap(main, _cell(main, column, row))

## The player's current [column, row].
func _position(main: Control) -> Array:
	return [int(main.current_location["column"]), int(main.current_location["row"])]

## The player's [column, row] stored in the saved run, or [] when no run is saved.
func _saved_position() -> Array:
	var result := SaveGame.load_player(CombatRules.create_default_player(), TEST_SAVE_PATH)
	var run := result.get("run", {}) as Dictionary
	return run.get("current", []) as Array

## Every descendant of `node`.
func _descendants(node: Node) -> Array[Node]:
	var found: Array[Node] = []
	for child: Node in node.get_children():
		found.append(child)
		found.append_array(_descendants(child))
	return found

## The global rects of the buttons whose place must not change when Collect Treasure appears.
func _fixed_button_rects(main: Control) -> Dictionary:
	var rects := {}
	for button: Button in [main.move_left_button, main.move_up_button, main.move_down_button,
			main.move_right_button, main.rest_button, main.retreat_button]:
		rects[String(button.name)] = button.get_global_rect()
	return rects

# --- tapping cells ------------------------------------------------------------------------

## A tap on the cell to the right moves there exactly like the right D-pad button: the same
## location, energy and saved run.
func _check_tap_moves_like_dpad() -> bool:
	var by_tap: Control = await _main_in_dungeon(3, 3, [2, 2])
	var energy_before := int(by_tap.player_state["current_energy"])
	await _tap_cell(by_tap, 3, 2)
	var tap_position := _position(by_tap)
	var tap_energy := int(by_tap.player_state["current_energy"])
	var tap_saved := _saved_position()
	_free_main(by_tap)
	SaveGame.delete_save(TEST_SAVE_PATH)

	var by_dpad: Control = await _main_in_dungeon(3, 3, [2, 2])
	await _tap(by_dpad, by_dpad.move_right_button)
	var dpad_position := _position(by_dpad)
	var dpad_energy := int(by_dpad.player_state["current_energy"])
	var dpad_saved := _saved_position()
	_free_main(by_dpad)

	if tap_position != [3, 2] or tap_energy != energy_before - 1:
		return _fail("Tapping the right cell should move there for 1 energy (at %s, energy %d -> %d)." % [tap_position, energy_before, tap_energy])
	if tap_position != dpad_position or tap_energy != dpad_energy or tap_saved != dpad_saved:
		return _fail("A cell tap should behave like the D-pad (tap %s/%d/%s, D-pad %s/%d/%s)." % [tap_position, tap_energy, tap_saved, dpad_position, dpad_energy, dpad_saved])
	if tap_saved != [3, 2]:
		return _fail("A cell tap should save the run checkpoint, got %s." % [tap_saved])
	return true

## Every orthogonal neighbour can be tapped: up, down, left and right.
func _check_tap_each_neighbour() -> bool:
	var main: Control = await _main_in_dungeon(3, 3, [2, 2])
	# Up, back down to the centre, left, back right to the centre, down.
	for target: Array in [[2, 1], [2, 2], [1, 2], [2, 2], [2, 3]]:
		await _tap_cell(main, int(target[0]), int(target[1]))
		if _position(main) != target:
			var reached := _position(main)
			_free_main(main)
			return _fail("Tapping cell %s should move the player there, got %s." % [target, reached])
	_free_main(main)
	return true

## Taps on the player's own cell, a diagonal cell or a cell two steps away change nothing.
func _check_other_cells_do_nothing() -> bool:
	var main: Control = await _main_in_dungeon(5, 5, [3, 3])
	var energy := int(main.player_state["current_energy"])
	for target: Array in [[3, 3], [4, 4], [2, 2], [5, 3], [3, 1], [1, 1]]:
		await _tap_cell(main, int(target[0]), int(target[1]))
	var position := _position(main)
	var energy_after := int(main.player_state["current_energy"])
	_free_main(main)
	if position != [3, 3] or energy_after != energy:
		return _fail("Taps on non-adjacent cells should do nothing (at %s, energy %d -> %d)." % [position, energy, energy_after])
	return true

## A blocked neighbour, which the D-pad also refuses, cannot be entered by tapping it.
func _check_blocked_neighbour_does_nothing() -> bool:
	var main: Control = await _main_in_dungeon(3, 3, [2, 2], {"3,2": DungeonGenerator.LOCATION_BLOCK})
	var energy := int(main.player_state["current_energy"])
	await _tap_cell(main, 3, 2)
	var position := _position(main)
	var energy_after := int(main.player_state["current_energy"])
	var dpad_disabled := bool(main.move_right_button.disabled)
	_free_main(main)
	if position != [2, 2] or energy_after != energy or not dpad_disabled:
		return _fail("A blocked cell should not be entered by a tap (at %s, energy %d -> %d)." % [position, energy, energy_after])
	return true

## Right after a screen change the 300 ms input cooldown swallows a cell tap; once it has run
## out the same tap moves.
func _check_cooldown_swallows_cell_tap() -> bool:
	var main: Control = await _main_in_dungeon(3, 3, [2, 2])
	main._start_input_cooldown()  # what any screen or modal change does
	_tap_at(_cell(main, 3, 2).get_global_rect().get_center())
	await process_frame
	var during_cooldown := _position(main)
	await _tap_cell(main, 3, 2)
	var after_cooldown := _position(main)
	_free_main(main)
	if during_cooldown != [2, 2]:
		return _fail("A cell tap during the input cooldown should be ignored, moved to %s." % [during_cooldown])
	if after_cooldown != [3, 2]:
		return _fail("After the cooldown a cell tap should move, got %s." % [after_cooldown])
	return true

## Nothing drawn on the map (tiles, icons, the entrance ring, the entrance arrow, the player
## ring) takes taps, and a tap on the ringed entrance cell moves onto it.
func _check_markers_do_not_swallow_taps() -> bool:
	# 8 columns: from column 7 the entrance (column 1) is off the window and gets an arrow.
	var corridor: Control = await _main_in_dungeon(8, 1, [7, 1])
	var arrows := 0
	for node: Node in _descendants(corridor.map_grid):
		if node.name == "EntranceArrow":
			arrows += 1
		if node is Control and (node as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
			var name := String(node.name)
			_free_main(corridor)
			return _fail("Map node %s should ignore the mouse so it never swallows a cell tap." % name)
	await _tap_cell(corridor, 6, 1)
	var corridor_position := _position(corridor)
	_free_main(corridor)
	if arrows != 1 or corridor_position != [6, 1]:
		return _fail("With the entrance arrow shown a cell tap should still move (arrows %d, at %s)." % [arrows, corridor_position])

	var near_entrance: Control = await _main_in_dungeon(3, 1, [2, 1])
	var ring_shown := _cell(near_entrance, 1, 1).get_node_or_null("EntranceMarker") != null
	await _tap_cell(near_entrance, 1, 1)
	var on_entrance := String(near_entrance.current_location.get("type", "")) == DungeonGenerator.LOCATION_ENTRANCE
	var retreat_enabled := not bool(near_entrance.retreat_button.disabled)
	_free_main(near_entrance)
	if not ring_shown or not on_entrance or not retreat_enabled:
		return _fail("Tapping the ringed entrance cell should move onto it and enable Retreat.")
	return true

## Each neighbour reacts in at least UiTheme.TOUCH_MIN around its centre even when the cell is
## drawn smaller: a tap just past the drawn edge, inside that area, still moves.
func _check_small_cells_have_large_tap_target() -> bool:
	var main: Control = await _main_in_dungeon(5, 7, [3, 4])
	var right_cell := _cell(main, 4, 4)
	var cell_rect := right_cell.get_global_rect()
	var target: Rect2 = main._get_map_cell_tap_target(right_cell.get_rect())
	var target_ok := target.size.x >= UiTheme.TOUCH_MIN and target.size.y >= UiTheme.TOUCH_MIN
	# Just above the drawn right neighbour (over the gap or the up-right diagonal cell).
	var margin := minf(3.0, (target.size.y - right_cell.size.y) / 2.0)
	var probe := Vector2(cell_rect.get_center().x, cell_rect.position.y - margin + 0.5)
	var cell_size := right_cell.size  # read now: a move re-renders (frees) the map cells
	await _wait_for_cooldown(main)
	_tap_at(probe)
	await process_frame
	var position := _position(main)
	_free_main(main)
	if not target_ok:
		return _fail("A neighbour cell's tap target should be at least %d px, got %s." % [UiTheme.TOUCH_MIN, target.size])
	if cell_size.y < UiTheme.TOUCH_MIN and position != [4, 4]:
		return _fail("A tap just outside a small (%s) neighbour cell, inside its tap target, should move there; at %s." % [cell_size, position])
	return true

# --- messages clear on the next move (DNG-16, checked for every kind) ---------------------

## The Rest result clears when the player moves away by tapping a cell.
func _check_rest_message_clears_after_tap_move() -> bool:
	var main: Control = await _main_in_dungeon(3, 1, [2, 1])
	main.player_state["current_life"] = 1
	main._rest()
	var rest_message := String(main.explore_message)
	await _tap_cell(main, 3, 1)
	var after := String(main.explore_message)
	var feedback := String(main.explore_feedback.text)
	# Since DNG-36 the Rest reason is shown inside the Rest button, never in the feedback line.
	var rest_caption_ok: bool = String(main.rest_hint_label.text) == main._get_rest_block_hint()
	var expected_feedback := ""
	_free_main(main)
	if not rest_caption_ok:
		return _fail("The Rest reason should be shown inside the Rest button after the move.")
	if rest_message == "":
		return _fail("Resting should show a result message.")
	if after != "" or feedback != expected_feedback:
		return _fail("The Rest result should clear after a tap move (message \"%s\", feedback \"%s\")." % [after, feedback])
	return true

## The Sanctuary message shows on arrival and clears on the next move.
func _check_sanctuary_message_clears_on_next_move() -> bool:
	var main: Control = await _main_in_dungeon(3, 1, [1, 1], {"2,1": DungeonGenerator.LOCATION_SANCTUARY})
	main.move_player("right")
	var on_sanctuary := String(main.explore_message)
	main.move_player("right")
	var after := String(main.explore_message)
	var feedback := String(main.explore_feedback.text)
	# Since DNG-36 the Rest reason is shown inside the Rest button, never in the feedback line.
	var rest_caption_ok: bool = String(main.rest_hint_label.text) == main._get_rest_block_hint()
	var expected_feedback := ""
	_free_main(main)
	if not rest_caption_ok:
		return _fail("The Rest reason should be shown inside the Rest button after the move.")
	if on_sanctuary == "":
		return _fail("Entering a sanctuary should show its message.")
	if after != "" or feedback != expected_feedback:
		return _fail("The Sanctuary message should clear on the next move (message \"%s\", feedback \"%s\")." % [after, feedback])
	return true

## The treasure result shows after collecting and clears on the next move.
func _check_treasure_message_clears_on_next_move() -> bool:
	var main: Control = await _main_in_dungeon(3, 1, [1, 1], {"2,1": DungeonGenerator.LOCATION_QUEST})
	main.move_player("right")
	main.next_quest_roll = QUEST_SUCCESS_ROLL
	main._collect_treasure()
	var treasure_message := String(main.explore_message)
	main.move_player("right")
	var after := String(main.explore_message)
	var feedback := String(main.explore_feedback.text)
	# Since DNG-36 the Rest reason is shown inside the Rest button, never in the feedback line.
	var rest_caption_ok: bool = String(main.rest_hint_label.text) == main._get_rest_block_hint()
	var expected_feedback := ""
	_free_main(main)
	if not rest_caption_ok:
		return _fail("The Rest reason should be shown inside the Rest button after the move.")
	if treasure_message == "":
		return _fail("Collecting a treasure should show its result.")
	if after != "" or feedback != expected_feedback:
		return _fail("The treasure message should clear on the next move (message \"%s\", feedback \"%s\")." % [after, feedback])
	return true

# --- fixed action layout ------------------------------------------------------------------

## On both phones the D-pad, Rest and Retreat keep the same global rects with and without
## Collect Treasure, the map cell size does not change, Collect Treasure shows its whole label
## on screen, and a two-line feedback, the Rest reason and the Retreat reason still fit without
## overlapping (DNG-36: the Rest reason is inside the Rest button, the Retreat reason under the row).
func _check_layout_does_not_shift(locale: String) -> bool:
	_reset_files(locale)
	var original_size := get_root().size
	var failure := ""
	for screen_size: Vector2i in SCREEN_SIZES:
		get_root().size = screen_size
		await process_frame
		# Away from the entrance (Retreat reason shown), next to an unresolved treasure.
		var main: Control = await _main_in_dungeon(5, 7, [2, 4], {"3,4": DungeonGenerator.LOCATION_QUEST})
		main.player_state["current_life"] = 1
		main.player_state["current_mana"] = CombatRules.REST_MANA_COST
		main._rest()  # a Rest result line ...
		main.player_state["current_mana"] = 0
		main._update_exploration_actions()  # ... and the Rest reason inside the Rest button
		await process_frame
		var without_treasure := _fixed_button_rects(main)
		var cell_size_without: int = main._get_map_cell_size()
		var treasure_hidden: bool = not main.collect_treasure_button.is_visible_in_tree()
		main.move_player("right")
		main.player_state["current_life"] = 1
		main.player_state["current_mana"] = CombatRules.REST_MANA_COST
		main._rest()
		var rest_result := String(main.explore_message)
		main.player_state["current_mana"] = 0
		main._update_exploration_actions()
		await process_frame
		await process_frame
		var rest_feedback_ok := String(main.explore_feedback.text) == rest_result
		# Worst case for the feedback line: an action message long enough for both its lines.
		main._show_explore_message("%s\n%s" % [rest_result, rest_result])
		await process_frame
		var with_treasure := _fixed_button_rects(main)
		var cell_size_with: int = main._get_map_cell_size()
		failure = _layout_failure(main, screen_size, locale, without_treasure, with_treasure, treasure_hidden, cell_size_without, cell_size_with)
		if failure == "" and not rest_feedback_ok:
			failure = "On %s (%s) the feedback line should show only the Rest result, not the Rest reason." % [screen_size, locale]
		_free_main(main)
		if failure != "":
			break
	get_root().size = original_size
	await process_frame
	_reset_files("en")
	TranslationServer.set_locale("en")
	if failure != "":
		return _fail(failure)
	return true

## The first layout problem found on `screen_size`, or "" when the layout is stable and fits.
func _layout_failure(main: Control, screen_size: Vector2i, locale: String, without_treasure: Dictionary,
		with_treasure: Dictionary, treasure_hidden: bool, cell_size_without: int, cell_size_with: int) -> String:
	var where := "On %s (%s)" % [screen_size, locale]
	if not treasure_hidden:
		return "%s Collect Treasure should be hidden away from a treasure." % where
	if not main.collect_treasure_button.is_visible_in_tree():
		return "%s Collect Treasure should show on an unresolved treasure." % where
	for button_name: String in without_treasure:
		var before: Rect2 = without_treasure[button_name]
		var after: Rect2 = with_treasure[button_name]
		if not before.is_equal_approx(after):
			return "%s %s moved when Collect Treasure appeared (%s -> %s)." % [where, button_name, before, after]
	if cell_size_without != cell_size_with:
		return "%s the map cell size changed with Collect Treasure (%d -> %d)." % [where, cell_size_without, cell_size_with]
	var viewport_rect := Rect2(Vector2.ZERO, main.get_viewport_rect().size)
	var treasure: Button = main.collect_treasure_button
	var treasure_rect := treasure.get_global_rect()
	if not viewport_rect.encloses(treasure_rect) or treasure_rect.size.y < UiTheme.TOUCH_MIN:
		return "%s Collect Treasure should be on screen and at least %d px tall." % [where, UiTheme.TOUCH_MIN]
	var font := treasure.get_theme_font("font")
	var label_width := font.get_string_size(treasure.text, HORIZONTAL_ALIGNMENT_LEFT, -1, treasure.get_theme_font_size("font_size")).x
	if label_width > treasure_rect.size.x - 16.0:
		return "%s the Collect Treasure label should fit its slot (%.0f > %.0f)." % [where, label_width, treasure_rect.size.x]
	var feedback: Label = main.explore_feedback
	var retreat_hint: Label = main.retreat_hint_label
	if feedback.get_line_count() < 2 or feedback.get_visible_line_count() < 2:
		return "%s the feedback line should show both lines of a two-line message." % where
	# Collect Treasure is drawn on top of the feedback line, which keeps room for it (no extra row).
	if not feedback.get_global_rect().grow(0.5).encloses(treasure_rect):
		return "%s Collect Treasure should sit on the feedback line (%s vs %s)." % [where, treasure_rect, feedback.get_global_rect()]
	if treasure_rect.end.y > (with_treasure["MoveUpButton"] as Rect2).position.y + 0.5:
		return "%s Collect Treasure should end above the D-pad." % where
	var retreat_rect: Rect2 = with_treasure["RetreatButton"]
	var hint_rect := retreat_hint.get_global_rect()
	if String(retreat_hint.text) == "" or hint_rect.position.y < retreat_rect.end.y - 0.5 or not viewport_rect.encloses(hint_rect):
		return "%s the Retreat reason should be shown on screen under Retreat." % where
	var rest_rect: Rect2 = with_treasure["RestButton"]
	var rest_hint: Label = main.rest_hint_label
	if String(rest_hint.text) == "" or not rest_hint.is_visible_in_tree() or not rest_rect.grow(0.5).encloses(rest_hint.get_global_rect()):
		return "%s the Rest reason should be shown inside the Rest button." % where
	return ""
