extends SceneTree
## Verifies the run-safety-warnings change (DNG-29, DNG-30, DNG-31):
## - the shortest known walkable path to the entrance and its energy cost (scripts/dungeon_paths.gd);
## - the return cost in the Retreat caption, its warning colour, and that it fits both phones in
##   English and Spanish without changing the map cell size;
## - the one-time "turn back now" and low-life warnings, their flags in the saved run, saves
##   without those flags, and their priority against the low-energy warning and run results;
## - the "you lose all your run XP (now N)" wording.
## Run: godot --headless --path . -s res://tests/verify_run_safety.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const DungeonPaths := preload("res://scripts/dungeon_paths.gd")
const TEST_SAVE_PATH := "user://verify_run_safety.json"
const TEST_SETTINGS_PATH := "user://verify_run_safety.cfg"
## Phone screens (physical pixels) the return cost caption must fit on.
const SCREEN_SIZES := [Vector2i(1080, 2220), Vector2i(1440, 3088)]
## A rat that dies to the first forced hit (same as tests/verify_fight_victory.gd).
const RAT := {"name": "Rat", "level": 1, "life": 1, "current_life": 1, "max_life": 1, "armor": 0, "speed": 1, "strength": 1, "mana": 0, "experience": 4, "attacks": []}

func _init() -> void:
	_reset_files("en")
	var checks: Array[Callable] = [
		_check_path_cost_around_wall,
		_check_path_uses_only_known_walkable_cells,
		_check_return_cost_caption,
		_check_return_cost_warning_colour,
		_check_return_cost_fits_phones.bind("en"),
		_check_return_cost_fits_phones.bind("es"),
		_check_turn_back_warning_once,
		_check_no_turn_back_with_spare_energy,
		_check_turn_back_after_real_tap,
		_check_low_life_warning_once,
		_check_low_life_advice_without_rest,
		_check_low_life_waits_for_damage_overlay,
		_check_old_save_without_flags,
		_check_one_warning_per_action,
		_check_victory_result_comes_first,
		_check_no_warning_after_run_ends,
		_check_wording,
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

## Reports the failure, cleans up and ends the test with exit code 1.
func _fail(message: String) -> bool:
	push_error(message)
	_reset_files("en")
	TranslationServer.set_locale("en")
	quit(1)
	return false

## A `columns` x `rows` dungeon of visible empty cells with the entrance at (1, 1). `special`
## maps "column,row" to a location type, or to a full location dictionary for monsters.
func _grid(columns: int, rows: int, special: Dictionary = {}) -> Dictionary:
	var locations: Array = []
	for row in range(1, rows + 1):
		for column in range(1, columns + 1):
			var cell := {"column": column, "row": row, "type": DungeonGenerator.LOCATION_EMPTY, "visible": true, "visited": false, "content": {}}
			var override: Variant = special.get("%d,%d" % [column, row])
			if override is String:
				cell["type"] = override
			elif override is Dictionary:
				cell.merge(override, true)
			if column == 1 and row == 1:
				cell["type"] = DungeonGenerator.LOCATION_ENTRANCE
			locations.append(cell)
	return {"number_of_columns": columns, "number_of_rows": rows, "locations": locations}

## Starts a new level-1 game (10 life, 25 energy, 12 mana) inside `dungeon`, on [column, row],
## and shows the exploration view. Waits for the layout and the input cooldown.
func _main_in(dungeon: Dictionary, start: Array) -> Control:
	var main := _new_main()
	await process_frame  # let the scene build its UI before using it
	main._start_new_game()
	CombatRules.begin_dungeon_experience(main.player_state)
	main.dungeon = dungeon
	main.current_location = DungeonGenerator.get_location(dungeon, int(start[0]), int(start[1]))
	main.previous_location = {}
	main.active_monster_location = {}
	main._mark_visible_locations()
	main._render_map()
	main._update_direction_buttons()
	main._update_exploration_actions()
	main._show_dungeon_explore_view()
	await process_frame
	await process_frame
	await _wait_for_cooldown(main)
	return main

## Waits until the input cooldown of the last screen change has run out, so a real tap counts.
func _wait_for_cooldown(main: Control) -> void:
	while main.is_input_cooldown_active():
		await create_timer(0.05).timeout

## A real tap (left mouse press + release, what a touch emulates) on the centre of `control`,
## sent once the input cooldown is over.
func _tap(main: Control, control: Control) -> void:
	await _wait_for_cooldown(main)
	var position := control.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = position
		event.global_position = position
		get_root().push_input(event, true)
	await process_frame

## Title of the open result modal, or "" when it is closed.
func _open_warning_title(main: Control) -> String:
	return String(main.game_result_title.text) if main.game_result_modal.visible else ""

## Energy at which the low-energy warning fires for a level-1 player (25 energy -> 7).
func _low_energy_threshold(main: Control) -> int:
	return maxi(1, ceili(int(main.player_state["energy"]) * main.LOW_ENERGY_WARNING_PERCENT / 100.0))

# --- path cost ----------------------------------------------------------------------------

## 4x3 grid with a wall in column 3, rows 1-2:   E . # P
##                                                . . # .
##                                                . . . .
## From P (4,1) the way back goes around the wall: 7 steps (not the 3 of a straight line),
## and getting out costs 7 moves + Retreat = 8 energy.
func _check_path_cost_around_wall() -> bool:
	var wall := DungeonGenerator.LOCATION_BLOCK
	var dungeon := _grid(4, 3, {"3,1": wall, "3,2": wall})
	var player := DungeonGenerator.get_location(dungeon, 4, 1)
	var steps := DungeonPaths.steps_to_entrance(dungeon, player)
	if steps != 7:
		return _fail("The path around the wall should take 7 steps, got %d." % steps)
	var expected_cost := 7 * CombatRules.ENERGY_MOVE_COST + CombatRules.ENERGY_RETREAT_COST
	if DungeonPaths.return_energy_cost(steps) != expected_cost:
		return _fail("Getting out from 7 steps should cost %d energy, got %d." % [expected_cost, DungeonPaths.return_energy_cost(steps)])
	var on_entrance := DungeonPaths.steps_to_entrance(dungeon, DungeonGenerator.get_entrance(dungeon))
	if on_entrance != 0:
		return _fail("On the entrance the path should be 0 steps, got %d." % on_entrance)
	return true

## Unseen cells and cells with a living monster are not on the way back; a defeated monster's
## cell is. The player's own cell counts even when it holds the monster being fought.
func _check_path_uses_only_known_walkable_cells() -> bool:
	var wall := DungeonGenerator.LOCATION_BLOCK
	var unseen := _grid(4, 3, {"3,1": wall, "3,2": wall, "3,3": {"visible": false}})
	if DungeonPaths.steps_to_entrance(unseen, DungeonGenerator.get_location(unseen, 4, 1)) != DungeonPaths.NO_PATH:
		return _fail("A path through an unseen cell should not count.")
	var living_monster := {"type": DungeonGenerator.LOCATION_MONSTER, "content": RAT.duplicate()}
	var guarded := _grid(4, 3, {"3,1": wall, "3,2": wall, "3,3": living_monster})
	if DungeonPaths.steps_to_entrance(guarded, DungeonGenerator.get_location(guarded, 4, 1)) != DungeonPaths.NO_PATH:
		return _fail("A path through a living monster should not count.")
	var defeated_monster := {"type": DungeonGenerator.LOCATION_MONSTER, "visited": true, "content": RAT.duplicate()}
	var cleared := _grid(4, 3, {"3,1": wall, "3,2": wall, "3,3": defeated_monster})
	if DungeonPaths.steps_to_entrance(cleared, DungeonGenerator.get_location(cleared, 4, 1)) != 7:
		return _fail("A defeated monster's cell should be walkable on the way back.")
	var fighting := _grid(3, 1, {"2,1": living_monster.duplicate(true)})
	if DungeonPaths.steps_to_entrance(fighting, DungeonGenerator.get_location(fighting, 2, 1)) != 1:
		return _fail("The player's own cell should count even while fighting the monster on it.")
	return true

# --- return cost on the exploration screen -----------------------------------------------

## Away from the entrance the Retreat caption gives the way back in steps and energy (one step
## uses the singular), in English and Spanish; on the entrance it is empty.
func _check_return_cost_caption() -> bool:
	var main: Control = await _main_in(_grid(5, 1), [1, 1])
	var on_entrance := String(main.retreat_hint_label.text)
	main.move_player("right")
	var one_step := String(main.retreat_hint_label.text)
	main.move_player("right")
	main.move_player("right")
	var three_steps := String(main.retreat_hint_label.text)
	main._select_locale("es")
	var spanish := String(main.retreat_hint_label.text)
	main._select_locale("en")
	_free_main(main)
	if on_entrance != "":
		return _fail("On the entrance the Retreat caption should be empty, got \"%s\"." % on_entrance)
	if one_step != "Retreat at the green entrance: 1 step · 2 energy":
		return _fail("One step away the caption should use the singular, got \"%s\"." % one_step)
	if three_steps != "Retreat at the green entrance: 3 steps · 4 energy":
		return _fail("Three steps away the caption should give 3 steps and 4 energy, got \"%s\"." % three_steps)
	if spanish != "Retirate en la entrada verde: 3 pasos · 4 energía":
		return _fail("The Spanish caption should give the way back, got \"%s\"." % spanish)
	return true

## The caption turns to the warning colour once the energy left is at most the energy needed to
## get out plus RETURN_COST_MARGIN_STEPS steps, and goes back to normal after a Rest.
func _check_return_cost_warning_colour() -> bool:
	var main: Control = await _main_in(_grid(5, 1), [4, 1])  # 3 steps: 4 energy to get out
	var hint: Label = main.retreat_hint_label
	var margin: int = main.RETURN_COST_MARGIN_STEPS * CombatRules.ENERGY_MOVE_COST
	main.player_state["current_energy"] = 4 + margin + 1
	main._update_exploration_actions()
	var normal_with_spare: bool = not hint.has_theme_color_override("font_color")
	main.player_state["current_energy"] = 4 + margin
	main._update_exploration_actions()
	var warned_at_margin: bool = hint.has_theme_color_override("font_color") and hint.get_theme_color("font_color") == main.RETURN_COST_WARNING_COLOR
	main.player_state["current_life"] = 1  # so Rest is allowed
	main._rest()
	var normal_after_rest: bool = not hint.has_theme_color_override("font_color")
	_free_main(main)
	if not normal_with_spare:
		return _fail("With spare energy the return cost should use the normal caption colour.")
	if not warned_at_margin:
		return _fail("Within the margin of the return cost the caption should use the warning colour.")
	if not normal_after_rest:
		return _fail("After a Rest restores energy the caption should go back to the normal colour.")
	return true

## On both phones, with a two-digit return cost, the caption fits its line on screen, and the map
## cell size is the same on the entrance (empty caption) and far from it (caption shown).
func _check_return_cost_fits_phones(locale: String) -> bool:
	_reset_files(locale)
	var original_size := get_root().size
	var failure := ""
	for screen_size: Vector2i in SCREEN_SIZES:
		get_root().size = screen_size
		await process_frame
		var main: Control = await _main_in(_grid(5, 7), [1, 1])
		var cell_on_entrance: int = main._get_map_cell_size()
		main.current_location = DungeonGenerator.get_location(main.dungeon, 5, 7)  # 10 steps away
		main._mark_visible_locations()
		main._render_map()
		main._update_exploration_actions()
		main.player_state["current_energy"] = 12  # tight: the caption also gets the warning colour
		main._update_exploration_actions()
		await process_frame
		await process_frame
		var cell_away: int = main._get_map_cell_size()
		var hint: Label = main.retreat_hint_label
		var font := hint.get_theme_font("font")
		var text_width := font.get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x
		var hint_rect := hint.get_global_rect()
		var viewport_rect := Rect2(Vector2.ZERO, main.get_viewport_rect().size)
		print("verify_run_safety: %s %s map cell %d px (entrance) / %d px (away), caption %.0f of %.0f px" % [locale, screen_size, cell_on_entrance, cell_away, text_width, hint_rect.size.x])
		var where := "On %s (%s)" % [screen_size, locale]
		if not String(hint.text).contains("10"):
			failure = "%s the caption should give the 10-step way back, got \"%s\"." % [where, hint.text]
		elif text_width > hint_rect.size.x:
			failure = "%s the return cost caption should fit its line (%.0f > %.0f)." % [where, text_width, hint_rect.size.x]
		elif not viewport_rect.encloses(hint_rect):
			failure = "%s the return cost caption should be on screen." % where
		elif cell_on_entrance != cell_away:
			failure = "%s the map cell size changed with the return cost (%d -> %d)." % [where, cell_on_entrance, cell_away]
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

# --- "turn back now" (DNG-29) -------------------------------------------------------------

## In an 8x1 corridor, the step to column 5 leaves 7 energy for a 5-energy way out (4 steps +
## Retreat): within the 2-step margin, so "turn back now" appears once with the cost, the energy
## and the run XP at risk. It also counts as the low-energy warning (7 is the 25 % threshold), so
## neither appears again, and both flags are stored in the saved run.
func _check_turn_back_warning_once() -> bool:
	var main: Control = await _main_in(_grid(8, 1), [4, 1])
	main.player_state["dungeon_experience"] = 12
	main.player_state["current_energy"] = 8
	main.move_player("right")
	var title := _open_warning_title(main)
	var message := String(main.game_result_message.text)
	var snapshot: Dictionary = main._build_run_snapshot()
	main._hide_game_result()
	main.move_player("right")
	var title_again := _open_warning_title(main)
	_free_main(main)
	if title != "Turn back now":
		return _fail("Energy just enough to get out should show \"Turn back now\", got \"%s\"." % title)
	var expected := "Walking back to the green entrance and retreating needs 5 energy and you have 7. If your energy reaches 0, the expedition ends and you lose all your run XP (now 12). Head back now and use Retreat to keep it."
	if message != expected:
		return _fail("The turn-back message should be \"%s\", got \"%s\"." % [expected, message])
	var saved: Dictionary = snapshot.get("dungeon", {})
	if not bool(saved.get("turn_back_warned", false)) or not bool(saved.get("low_energy_warned", false)):
		return _fail("The turn-back and low-energy flags should be stored in the saved run.")
	if title_again != "":
		return _fail("No further warning should follow on the next step, got \"%s\"." % title_again)
	return true

## With plenty of energy for the way back no warning is shown, even far from the entrance.
func _check_no_turn_back_with_spare_energy() -> bool:
	var main: Control = await _main_in(_grid(8, 1), [4, 1])
	main.player_state["current_energy"] = 20
	main.move_player("right")
	var title := _open_warning_title(main)
	_free_main(main)
	if title != "":
		return _fail("With spare energy no warning should appear, got \"%s\"." % title)
	return true

## A real tap on the D-pad (after the input cooldown) that leaves the energy tight shows the
## turn-back warning.
func _check_turn_back_after_real_tap() -> bool:
	var main: Control = await _main_in(_grid(8, 1), [4, 1])
	main.player_state["current_energy"] = 8
	await _tap(main, main.move_right_button)
	var moved: bool = int(main.current_location["column"]) == 5
	var title := _open_warning_title(main)
	var no_experience_message: bool = String(main.game_result_message.text).contains("you lose all the run XP you earn")
	_free_main(main)
	if not moved:
		return _fail("The real tap on the right D-pad button should move the player.")
	if title != "Turn back now" or not no_experience_message:
		return _fail("The tap should show the turn-back warning (no run XP variant), got \"%s\"." % title)
	return true

# --- low life (DNG-31) ---------------------------------------------------------------------

## At 3 of 10 life (30 %) the low-life warning appears once, with the life left, the run XP at
## risk and Rest among the options (12 mana is enough); its flag is stored in the saved run.
func _check_low_life_warning_once() -> bool:
	var main: Control = await _main_in(_grid(5, 1), [1, 1])
	main.player_state["dungeon_experience"] = 9
	main.player_state["current_life"] = 3
	main.move_player("right")
	var title := _open_warning_title(main)
	var message := String(main.game_result_message.text)
	var snapshot: Dictionary = main._build_run_snapshot()
	main._hide_game_result()
	main.player_state["current_life"] = 2
	main.move_player("right")
	var title_again := _open_warning_title(main)
	# The death cost in the message comes from the rule (DNG-35): 10 % of 10 maximum life is 1.
	var death_penalty: int = CombatRules.get_death_life_penalty(main.player_state)
	_free_main(main)
	if title != "Low life":
		return _fail("Life at 30 %% should show the low-life warning, got \"%s\"." % title)
	var expected := "You have 3 life left. If it reaches 0, the expedition ends, you lose all your run XP (now 9) and %d maximum life until you level up.\nRest, find a sanctuary (blue room) or go back to the green entrance and use Retreat." % death_penalty
	if message != expected:
		return _fail("The low-life message should be \"%s\", got \"%s\"." % [expected, message])
	if not bool((snapshot.get("dungeon", {}) as Dictionary).get("low_life_warned", false)):
		return _fail("The low-life flag should be stored in the saved run.")
	if title_again != "":
		return _fail("The low-life warning should appear only once per run.")
	return true

## Above 30 % there is no warning; without mana for Rest the advice leaves Rest out.
func _check_low_life_advice_without_rest() -> bool:
	var main: Control = await _main_in(_grid(5, 1), [1, 1])
	main.player_state["current_life"] = 4
	main.move_player("right")
	var title_above := _open_warning_title(main)
	main.player_state["current_life"] = 3
	main.player_state["current_mana"] = 0
	main.move_player("right")
	var message := String(main.game_result_message.text)
	_free_main(main)
	if title_above != "":
		return _fail("Life above 30 %% should not show a warning, got \"%s\"." % title_above)
	if not message.ends_with("\nFind a sanctuary (blue room) or go back to the green entrance and use Retreat.") or message.contains("Rest,"):
		return _fail("Without mana the low-life advice should not suggest Rest, got \"%s\"." % message)
	return true

## A trap that drops life to the threshold shows its damage overlay first; the low-life warning
## follows once the overlay has closed.
func _check_low_life_waits_for_damage_overlay() -> bool:
	var main: Control = await _main_in(_grid(3, 1, {"2,1": DungeonGenerator.LOCATION_QUEST}), [1, 1])
	main.player_state["current_life"] = 3 + CombatRules.QUEST_FAILURE_DAMAGE
	main.move_player("right")
	main.next_quest_roll = 1.0  # a d20 roll of 1: the trap fires
	main._collect_treasure()
	var overlay_first: bool = main.damage_overlay.visible and _open_warning_title(main) == ""
	await create_timer(main.LOW_ENERGY_WARNING_DELAY_SECONDS + 0.2).timeout
	var title_after := _open_warning_title(main)
	_free_main(main)
	if not overlay_first:
		return _fail("The trap's damage overlay should show first, without the low-life warning on top.")
	if title_after != "Low life":
		return _fail("The low-life warning should follow the damage overlay, got \"%s\"." % title_after)
	return true

# --- saved runs, priority and run results ---------------------------------------------------

## A run saved before these warnings existed (no turn_back_warned / low_life_warned flags) still
## resumes, and its warnings can still fire.
func _check_old_save_without_flags() -> bool:
	var main: Control = await _main_in(_grid(5, 1), [2, 1])
	var snapshot: Dictionary = main._build_run_snapshot().duplicate(true)
	var old_dungeon: Dictionary = snapshot["dungeon"]
	for flag: String in ["turn_back_warned", "low_life_warned", "low_energy_warned"]:
		old_dungeon.erase(flag)
	var resumed: bool = main._resume_run(JSON.parse_string(JSON.stringify(snapshot)))
	main.player_state["current_life"] = 3
	main.move_player("right")
	var title := _open_warning_title(main)
	_free_main(main)
	if not resumed:
		return _fail("A saved run without the warning flags should still resume.")
	if title != "Low life":
		return _fail("A resumed old run should still warn about low life, got \"%s\"." % title)
	return true

## When one action meets two warnings (low life and low energy here) only the higher-priority
## one appears; the other appears after the next action that still meets its condition.
func _check_one_warning_per_action() -> bool:
	var main: Control = await _main_in(_grid(5, 1), [1, 1])
	main.player_state["current_life"] = 3
	main.player_state["current_energy"] = _low_energy_threshold(main) + 1
	main.move_player("right")
	var first := _open_warning_title(main)
	var energy_flag_after_first := bool(main.dungeon.get("low_energy_warned", false))
	main._hide_game_result()
	main.move_player("left")
	var second := _open_warning_title(main)
	_free_main(main)
	if first != "Low life" or energy_flag_after_first:
		return _fail("Low life should win over low energy in the same action, got \"%s\"." % first)
	if second != "Low energy":
		return _fail("The low-energy warning should follow on the next action, got \"%s\"." % second)
	return true

## A kill that leaves the player at low life shows the fight victory result first; the low-life
## warning follows its Continue, so the two never stack.
func _check_victory_result_comes_first() -> bool:
	# Two rats: killing the last monster would complete the dungeon instead of showing a victory.
	var rats := {
		"2,1": {"type": DungeonGenerator.LOCATION_MONSTER, "content": RAT.duplicate()},
		"3,1": {"type": DungeonGenerator.LOCATION_MONSTER, "content": RAT.duplicate()},
	}
	var main: Control = await _main_in(_grid(3, 1, rats), [1, 1])
	main.move_player("right")  # the encounter with the rat starts
	main.player_state["current_life"] = 3
	main.next_attack_roll = 20.0
	main.next_dodge_roll = 1.0
	main._fight()
	var victory_alone: bool = main.fight_victory_modal.visible and not main.game_result_modal.visible
	main._hide_fight_victory()
	var title_after := _open_warning_title(main)
	_free_main(main)
	if not victory_alone:
		return _fail("The victory result should show alone, without the low-life warning on top.")
	if title_after != "Low life":
		return _fail("The low-life warning should follow the victory result's Continue, got \"%s\"." % title_after)
	return true

## Once the run is ending (life depleted) no warning is shown or marked, even a delayed one.
func _check_no_warning_after_run_ends() -> bool:
	var main: Control = await _main_in(_grid(5, 1), [2, 1])
	main.player_state["current_life"] = 0
	main._exit_dungeon_if_player_depleted()
	main._warn_about_run_safety()
	main._show_run_warning("Low life", "late warning")
	var warned := bool(main.dungeon.get("low_life_warned", false))
	var shown: bool = main.game_result_modal.visible
	_free_main(main)
	if warned or shown:
		return _fail("No run-safety warning should be shown once the run is ending.")
	return true

# --- wording (DNG-30) ------------------------------------------------------------------------

## The low-energy warning says that all the run XP is lost and gives its current amount, in both
## languages; every new key has a Spanish translation.
func _check_wording() -> bool:
	TranslationServer.set_locale("en")
	var english := TranslationServer.translate("LOW_ENERGY_MESSAGE") % "20"
	TranslationServer.set_locale("es")
	var spanish := TranslationServer.translate("LOW_ENERGY_MESSAGE") % "20"
	var missing: Array[String] = []
	for key: String in ["LOW_LIFE_TITLE", "LOW_LIFE_LEFT", "LOW_LIFE_LEFT_ONE", "LOW_LIFE_MESSAGE", "LOW_LIFE_MESSAGE_NO_EXPERIENCE", "LOW_LIFE_ADVICE_REST", "LOW_LIFE_ADVICE_NO_REST", "TURN_BACK_TITLE", "TURN_BACK_MESSAGE", "TURN_BACK_MESSAGE_NO_EXPERIENCE", "EXPLORE_RETURN_COST", "EXPLORE_RETURN_COST_ONE_STEP"]:
		if TranslationServer.translate(key) == key:
			missing.append(key)
	TranslationServer.set_locale("en")
	if not english.contains("you lose all your run XP (now 20)"):
		return _fail("The low-energy warning should say all run XP is lost, got \"%s\"." % english)
	if not spanish.contains("perdés toda tu XP de expedición (ahora 20)"):
		return _fail("The Spanish low-energy warning should say all run XP is lost, got \"%s\"." % spanish)
	if not missing.is_empty():
		return _fail("Missing Spanish translations: %s" % ", ".join(missing))
	return true
