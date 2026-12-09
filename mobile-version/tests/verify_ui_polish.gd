extends SceneTree
## Verifies the ui-polish-user-test-2 change (DNG-34, DNG-36), found in user test 2:
##
## - DNG-34: the exploration HUD shows "Monsters left: N", counted like the completion rule
##   (every monster minus the defeated ones). It drops after a kill, is right after loading a
##   saved run, adds no height to the HUD (the map cells keep their size), and a tap on it opens
##   the help that explains how a dungeon is completed. The tutorial's first page mentions it.
## - DNG-36a: the fight log has a fixed height. With 0 to 4 of the longest Spanish entries, the
##   encounter layout (monster name, portraits, Fight and Flee) does not move by a pixel. Since
##   DNG-49 long entries wrap to a second line instead of ending in an ellipsis: every shown entry
##   is complete, the newest one is always shown, and the shown rows fit in the fixed height.
## - DNG-36b: the hub hides the Coming Soon actions (Challenge Dungeon, Shop).
## - DNG-36c: the Rest reason is a caption inside the disabled Rest button, under its label; it
##   fits there, the button and the map keep their size, the Retreat caption keeps its full row,
##   and the reason is no longer in the feedback line.
##
## Layout checks run on 1080x2220 and 1440x3088 phones. Tests that send real taps wait for
## main.is_input_cooldown_active() to be false first.
## Run: godot --headless --path . -s res://tests/verify_ui_polish.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const CombatFeedback := preload("res://scripts/combat_feedback.gd")
const LocalizedNames := preload("res://scripts/localized_names.gd")
const FightLog := preload("res://scripts/fight_log.gd")
const StatHelp := preload("res://scripts/stat_help.gd")
const TEST_SAVE_PATH := "user://verify_ui_polish.json"
const TEST_SETTINGS_PATH := "user://verify_ui_polish.cfg"
const MONSTERS_JSON := "res://data/monsters.json"
## Phone screens (physical pixels) the layout checks run on.
const SCREEN_SIZES := [Vector2i(1080, 2220), Vector2i(1440, 3088)]
## Player attack rolls [attack roll, monster dodge roll] that always land a critical hit.
const ROLLS_CRITICAL := [20.0, 1.0]
## Monster positions ([column, row]) of the test dungeon built by _main_in_dungeon().
const TEST_MONSTERS := [[2, 1], [4, 2], [5, 7]]
## A large damage number, so the log sentences are as long as they can get.
const LONG_DAMAGE := 99

func _init() -> void:
	_reset_files("en")
	var checks: Array[Callable] = [
		_check_counter_counts_like_completion_rule,
		_check_counter_after_kill_and_load,
		_check_counter_in_spanish,
		_check_counter_keeps_map_size,
		_check_counter_tap_explains_completion,
		_check_tutorial_mentions_counter,
		_check_fight_layout_does_not_move,
		_check_hub_hides_coming_soon,
		_check_rest_reason_caption.bind("en"),
		_check_rest_reason_caption.bind("es"),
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

## Lets the layout run a few frames.
func _settle() -> void:
	for i in 3:
		await process_frame

## Waits until the input cooldown of the last screen or modal change has run out, so a real tap
## is not swallowed.
func _wait_for_cooldown(main: Control) -> void:
	while main.is_input_cooldown_active():
		await create_timer(0.05).timeout

## A real tap (left mouse press + release, what a touch emulates) at the centre of `control`,
## sent through the viewport and the GUI once the input cooldown is over.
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

## A monster with `life` points and one attack; it never hurts the player in these tests.
func _create_monster(monster_name: String, life: int) -> Dictionary:
	return {
		"name": monster_name, "level": 1, "experience": 1,
		"life": life, "max_life": life, "current_life": life,
		"armor": 1, "current_armor": 1, "mana": 0, "max_mana": 0, "current_mana": 0,
		"strength": 1, "current_strength": 1, "speed": 1, "current_speed": 1,
		"attacks": [{"name": "Bite", "damage": 0, "critical_threshold": 21, "critical_damage_percent": 100, "mana_cost": 0, "effects": []}],
	}

## Starts a new level-1 game in a 5x7 dungeon of empty cells: the entrance at column 1, row 1,
## a 1-life Rat on every TEST_MONSTERS cell and the player on `start` ([column, row]).
## Every cell is visible. Waits for the layout and the input cooldown.
func _main_in_dungeon(start: Array = [1, 1]) -> Control:
	var main := _new_main()
	await process_frame  # let the scene build its UI before using it
	main._start_new_game()
	CombatRules.begin_dungeon_experience(main.player_state)
	var locations: Array = []
	for row in range(1, 8):
		for column in range(1, 6):
			var type := DungeonGenerator.LOCATION_EMPTY
			var content := {}
			if column == 1 and row == 1:
				type = DungeonGenerator.LOCATION_ENTRANCE
			elif TEST_MONSTERS.has([column, row]):
				type = DungeonGenerator.LOCATION_MONSTER
				content = _create_monster("Rat", 1)
			locations.append({"column": column, "row": row, "type": type, "visible": true, "visited": false, "content": content})
	main.dungeon = {"number_of_columns": 5, "number_of_rows": 7, "locations": locations}
	main.current_location = DungeonGenerator.get_location(main.dungeon, int(start[0]), int(start[1]))
	main.previous_location = {}
	main.active_monster_location = {}
	main._mark_visible_locations()
	main._render_map()
	main._update_direction_buttons()
	main._update_exploration_actions()
	main._apply_player_stats()
	main._show_dungeon_explore_view()
	await _settle()
	await _wait_for_cooldown(main)
	return main

## Walks right into the monster at column 2, row 1 and kills it with one critical hit.
func _kill_first_monster(main: Control) -> void:
	main.move_player("right")
	main.next_attack_roll = ROLLS_CRITICAL[0]
	main.next_dodge_roll = ROLLS_CRITICAL[1]
	main._fight()

## Text width of `label`'s text in its own font and size.
func _text_width(label: Label) -> float:
	return label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x

# --- DNG-34: monsters left ------------------------------------------------------------------

## A generated dungeon starts with every monster left; the counter equals the completion rule's
## count (all monsters minus the defeated ones), including monsters already defeated.
func _check_counter_counts_like_completion_rule() -> bool:
	var main := _new_main()
	await process_frame
	main._start_new_game()
	main.start_dungeon_exploration()
	await process_frame
	var total: int = DungeonGenerator.count_total_monsters(main.dungeon)
	var at_start: int = main.get_monsters_left()
	var text_at_start := String(main.monsters_left_label.text)
	var shown: bool = main.monsters_left_chip.is_visible_in_tree()
	# Defeat one monster by hand, the way the rules leave it (no life left, visited).
	for location: Dictionary in main.dungeon["locations"]:
		if location["type"] == DungeonGenerator.LOCATION_MONSTER:
			(location["content"] as Dictionary)["current_life"] = 0
			location["visited"] = true
			break
	main._render_map()
	var after_one: int = main.get_monsters_left()
	var rule_left: int = total - DungeonGenerator.count_defeated_monsters(main.dungeon)
	var text_after_one := String(main.monsters_left_label.text)
	_free_main(main)
	if total <= 0 or at_start != total or text_at_start != "Monsters left: %d" % total or not shown:
		return _fail("A new dungeon should show \"Monsters left: %d\", got \"%s\" (visible %s)." % [total, text_at_start, shown])
	if after_one != rule_left or after_one != total - 1 or text_after_one != "Monsters left: %d" % (total - 1):
		return _fail("The counter should follow the completion rule (%d left), got %d / \"%s\"." % [rule_left, after_one, text_after_one])
	return true

## The counter drops after a real kill, survives save/load (it is derived from the saved
## dungeon), and the last kill completes the dungeon exactly when the counter would reach 0.
func _check_counter_after_kill_and_load() -> bool:
	var main: Control = await _main_in_dungeon()
	var before := String(main.monsters_left_label.text)
	_kill_first_monster(main)
	var after_kill := String(main.monsters_left_label.text)
	var left_after_kill: int = main.get_monsters_left()
	_free_main(main)
	if before != "Monsters left: 3" or after_kill != "Monsters left: 2" or left_after_kill != 2:
		return _fail("A kill should take the counter from 3 to 2, got \"%s\" -> \"%s\"." % [before, after_kill])

	# The kill saved a run checkpoint: a fresh app loading it shows the same count.
	var loaded := _new_main()
	await process_frame
	loaded._load_game()
	await process_frame
	var after_load := String(loaded.monsters_left_label.text)
	var exploring: bool = loaded.dungeon_explore_view.visible
	var visible_after_load: bool = loaded.monsters_left_chip.is_visible_in_tree()
	# Kill the other two: the second one completes the dungeon and the counter goes away.
	for target: Array in [[4, 2], [5, 7]]:
		if loaded.dungeon.is_empty():
			break
		var location: Dictionary = DungeonGenerator.get_location(loaded.dungeon, int(target[0]), int(target[1]))
		loaded.current_location = location
		loaded._show_monster_encounter(location)
		loaded.next_attack_roll = ROLLS_CRITICAL[0]
		loaded.next_dodge_roll = ROLLS_CRITICAL[1]
		loaded._fight()
	var completed: bool = loaded.dungeon.is_empty() and loaded.game_result_modal.visible
	var hidden_after_completion: bool = not loaded.monsters_left_chip.is_visible_in_tree()
	_free_main(loaded)
	if not exploring or after_load != "Monsters left: 2" or not visible_after_load:
		return _fail("After loading the run the counter should still say 2, got \"%s\"." % after_load)
	if not completed or not hidden_after_completion:
		return _fail("Defeating the last monster should complete the dungeon and hide the counter.")
	return true

## Spanish text of the counter.
func _check_counter_in_spanish() -> bool:
	_reset_files("es")
	var main: Control = await _main_in_dungeon()
	var text := String(main.monsters_left_label.text)
	_free_main(main)
	_reset_files("en")
	TranslationServer.set_locale("en")
	if text != "Monstruos restantes: 3":
		return _fail("The Spanish counter should read \"Monstruos restantes: 3\", got \"%s\"." % text)
	return true

## On both phones the counter adds no height to the HUD: the map cell size is the same with and
## without it. The chip sits on the HUD card's top edge, fully on screen, shows its whole text,
## and does not cover the first stat row.
func _check_counter_keeps_map_size() -> bool:
	_reset_files("es")
	var original_size := get_root().size
	var failure := ""
	for screen_size: Vector2i in SCREEN_SIZES:
		get_root().size = screen_size
		await process_frame
		var main: Control = await _main_in_dungeon([2, 4])
		var layer := main.monsters_left_chip.get_parent() as Control
		var with_counter: int = main._get_map_cell_size()
		var hud_with: float = main.explore_hud.get_combined_minimum_size().y
		layer.visible = false
		await _settle()
		var without_counter: int = main._get_map_cell_size()
		var hud_without: float = main.explore_hud.get_combined_minimum_size().y
		layer.visible = true
		await _settle()
		print("verify_ui_polish: %s map cell %d px with the counter, %d px without" % [screen_size, with_counter, without_counter])
		var chip_rect: Rect2 = main.monsters_left_chip.get_global_rect()
		var card_rect: Rect2 = (main.explore_hud.get_node("Card") as Control).get_global_rect()
		var first_row_rect: Rect2 = (main.exploration_stats_container.get_child(0) as Control).get_global_rect()
		var viewport_rect := Rect2(Vector2.ZERO, main.get_viewport_rect().size)
		var label: Label = main.monsters_left_label
		var where := "On %s" % screen_size
		if with_counter != without_counter or not is_equal_approx(hud_with, hud_without):
			failure = "%s the counter should not change the map cell size (%d vs %d) or the HUD height." % [where, with_counter, without_counter]
		elif not viewport_rect.encloses(chip_rect) or chip_rect.intersects(first_row_rect):
			failure = "%s the counter should be on screen and clear of the first stat row (%s vs %s)." % [where, chip_rect, first_row_rect]
		elif chip_rect.position.y > card_rect.position.y or chip_rect.end.y < card_rect.position.y or chip_rect.end.x > card_rect.end.x:
			failure = "%s the counter should sit on the top edge of the HUD card (%s vs %s)." % [where, chip_rect, card_rect]
		elif _text_width(label) > label.size.x + 0.5:
			failure = "%s the counter text should fit its chip (%.0f > %.0f)." % [where, _text_width(label), label.size.x]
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

## A real tap on the counter opens the shared help popup, which explains the completion rule;
## a second tap closes it.
func _check_counter_tap_explains_completion() -> bool:
	var main: Control = await _main_in_dungeon()
	await _tap(main, main.monsters_left_chip)
	var popup: StatHelp = main.stat_help_popup
	var opened: bool = popup.is_open() and popup.shown_stat_key == main.MONSTERS_LEFT_HELP_TOPIC
	var title := String(popup.name_label.text)
	var description := String(popup.description_label.text)
	await _tap(main, popup)
	var closed := not popup.is_open()
	_free_main(main)
	if not opened:
		return _fail("Tapping the monsters-left counter should open its help (shown '%s')." % popup.shown_stat_key)
	if title != "Monsters left" or not description.contains("complete when every monster"):
		return _fail("The counter help should explain how a dungeon is completed, got \"%s\" / \"%s\"." % [title, description])
	if not closed:
		return _fail("A tap should close the counter help.")
	return true

## The tutorial page about the dungeon goal names the counter, in both languages.
func _check_tutorial_mentions_counter() -> bool:
	TranslationServer.set_locale("en")
	var english := TranslationServer.translate("TUTORIAL_GRID_BODY")
	TranslationServer.set_locale("es")
	var spanish := TranslationServer.translate("TUTORIAL_GRID_BODY")
	TranslationServer.set_locale("en")
	if not english.contains("Defeat every monster") or not english.contains("Monsters left"):
		return _fail("The tutorial goal page should mention the Monsters left counter: \"%s\"." % english)
	if not spanish.contains("Derrotá a todos los monstruos") or not spanish.contains("Monstruos restantes"):
		return _fail("The Spanish tutorial goal page should mention the counter: \"%s\"." % spanish)
	return true

# --- DNG-36a: fixed fight log -------------------------------------------------------------

## English data name of the monster with the longest Spanish display name.
func _longest_spanish_monster() -> Dictionary:
	var monsters: Array = JSON.parse_string(FileAccess.get_file_as_string(MONSTERS_JSON))
	var longest: Dictionary = {}
	for monster: Dictionary in monsters:
		if longest.is_empty() or LocalizedNames.monster(String(monster["name"])).length() > LocalizedNames.monster(String(longest["name"])).length():
			longest = monster
	return longest

## The MAX_ENTRIES longest Spanish fight log entries for `monster`: every outcome of every one of
## its attacks and of the player's attacks, with LONG_DAMAGE.
func _longest_entries(monster: Dictionary) -> Array[Dictionary]:
	var monster_name := LocalizedNames.monster(String(monster["name"]))
	var candidates: Array[Dictionary] = []
	var monster_attacks: Array = (monster.get("attacks", []) as Array).map(func(attack: Dictionary) -> String: return String(attack["name"]))
	for outcome: String in CombatFeedback.MONSTER_ATTACK_TEXT_KEYS:
		for attack_name: String in monster_attacks:
			var text := CombatFeedback._format(CombatFeedback.MONSTER_ATTACK_TEXT_KEYS[outcome], monster_name, LocalizedNames.ability(attack_name), LONG_DAMAGE)
			candidates.append({"outcome": outcome, "target": CombatFeedback.TARGET_PLAYER, "damage": LONG_DAMAGE, "text": text})
	for outcome: String in CombatFeedback.PLAYER_ATTACK_TEXT_KEYS:
		var text := CombatFeedback._format(CombatFeedback.PLAYER_ATTACK_TEXT_KEYS[outcome], monster_name, LocalizedNames.ability("Strike"), LONG_DAMAGE)
		candidates.append({"outcome": outcome, "target": CombatFeedback.TARGET_MONSTER, "damage": LONG_DAMAGE, "text": text})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["text"]).length() > String(b["text"]).length())
	return candidates.slice(0, FightLog.MAX_ENTRIES)

## Global rects of the encounter parts that must not move while the log fills.
func _encounter_rects(main: Control) -> Dictionary:
	var rects := {}
	for control: Control in [main.monster_name, main.monster_image_asset, main.monster_stat_bars,
			main.encounter_player_title, main.encounter_player_asset, main.fight_log, main.fight_button, main.flee_button]:
		rects[String(control.name)] = control.get_global_rect()
	return rects

## In Spanish, with the longest monster name and the longest log lines, adding 0, 1, 2, 3 and 4
## entries never moves the encounter layout; the log keeps its fixed height, the monster name
## stays fully on screen, and every shown entry is complete (wrapped, never cut, DNG-49) and as
## tall as its lines. Checked on both phones.
func _check_fight_layout_does_not_move() -> bool:
	_reset_files("es")
	var original_size := get_root().size
	var data_monster := _longest_spanish_monster()
	var failure := ""
	var wrapped_somewhere := false
	for screen_size: Vector2i in SCREEN_SIZES:
		get_root().size = screen_size
		await process_frame
		var main: Control = await _main_in_dungeon()
		var monster := _create_monster(String(data_monster["name"]), 999)
		monster["level"] = 10  # A two-digit level makes the name line longer.
		monster["attacks"] = data_monster["attacks"]
		var location := {"column": 2, "row": 2, "type": DungeonGenerator.LOCATION_MONSTER, "visible": true, "visited": false, "content": monster}
		main.current_location = location
		main._show_monster_encounter(location)
		await _settle()
		var empty_rects := _encounter_rects(main)
		var entries := _longest_entries(data_monster)
		var viewport_rect := Rect2(Vector2.ZERO, main.get_viewport_rect().size)
		for count in range(0, FightLog.MAX_ENTRIES + 1):
			if count > 0:
				var one: Array[Dictionary] = [entries[count - 1]]
				main.fight_log.add_entries(one)
			await _settle()
			var where := "On %s with %d log entries" % [screen_size, count]
			var rects := _encounter_rects(main)
			for part: String in empty_rects:
				if not (empty_rects[part] as Rect2).is_equal_approx(rects[part]):
					failure = "%s %s moved (%s -> %s)." % [where, part, empty_rects[part], rects[part]]
					break
			if failure == "" and not is_equal_approx(main.fight_log.size.y, FightLog.LOG_HEIGHT):
				failure = "%s the log should be %d px tall, got %.1f." % [where, FightLog.LOG_HEIGHT, main.fight_log.size.y]
			if failure == "" and not viewport_rect.encloses(main.monster_name.get_global_rect()):
				failure = "%s the monster name should be fully on screen." % where
			if failure == "":
				var fit: Dictionary = _fight_log_rows_problem(main.fight_log, where)
				failure = fit["failure"]
				wrapped_somewhere = wrapped_somewhere or bool(fit["wrapped"])
			if failure != "":
				break
		_free_main(main)
		if failure != "":
			break
	get_root().size = original_size
	await process_frame
	_reset_files("en")
	TranslationServer.set_locale("en")
	if failure != "":
		return _fail(failure)
	if not wrapped_somewhere:
		return _fail("The test entries should include one longer than its line, so wrapping is exercised.")
	return true

## Checks the rows of `fight_log` (DNG-49): the newest entry is shown; every shown entry shows all
## of its text (no ellipsis, every wrapped line visible, at most MAX_LINES_PER_ENTRY lines) and its
## row is as tall as its lines; the shown rows fit in LOG_HEIGHT. Returns {"failure": "" or why,
## "wrapped": true when some shown entry took more than one line}.
func _fight_log_rows_problem(fight_log: Control, where: String) -> Dictionary:
	var rows := fight_log.get_children()
	var used_height := 0.0
	var wrapped := false
	if not rows.is_empty() and not (rows[-1] as Control).visible:
		return {"failure": "%s the newest log entry should always be shown." % where, "wrapped": false}
	for row: Control in rows:
		if not row.visible:
			continue
		var sentence := row.get_node("Text") as Label
		var lines := sentence.get_line_count()
		if sentence.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING or sentence.get_visible_line_count() < lines:
			return {"failure": "%s the entry \"%s\" should be shown in full, not cut." % [where, sentence.text], "wrapped": wrapped}
		if lines > FightLog.MAX_LINES_PER_ENTRY or not is_equal_approx(row.size.y, FightLog.ROW_HEIGHT * lines):
			return {"failure": "%s the entry \"%s\" should be %d line(s) of %d px, got %.1f px." % [where, sentence.text, lines, FightLog.ROW_HEIGHT, row.size.y], "wrapped": wrapped}
		wrapped = wrapped or lines > 1
		used_height += row.size.y
	if used_height > FightLog.LOG_HEIGHT + 0.5:
		return {"failure": "%s the shown entries (%.1f px) should fit in the log (%d px)." % [where, used_height, FightLog.LOG_HEIGHT], "wrapped": wrapped}
	return {"failure": "", "wrapped": wrapped}

# --- DNG-36b: hub without Coming Soon actions ---------------------------------------------

## The hub shows Explore Dungeon, Progression and Exit, and hides Challenge Dungeon and Shop.
## The hidden buttons keep their Coming Soon text and stay disabled, ready for the flag.
func _check_hub_hides_coming_soon() -> bool:
	var main := _new_main()
	await process_frame
	main._start_new_game()
	await _settle()
	var visible_names: Array[String] = []
	for button: Node in main.explore_dungeon_button.get_parent().get_children():
		if button is Button and (button as Button).is_visible_in_tree():
			visible_names.append(String(button.name))
	var kept_ready: bool = main.challenge_dungeon_button.disabled and main.shop_button.disabled \
		and main.shop_button.text.contains(tr("COMING_SOON"))
	var flag: bool = main.SHOW_COMING_SOON_ACTIONS
	_free_main(main)
	if flag or visible_names != ["ExploreDungeonButton", "ManageEquipmentButton", "ExitButton"]:
		return _fail("The hub should show only Explore Dungeon, Progression and Exit, got %s." % [visible_names])
	if not kept_ready:
		return _fail("The hidden Coming Soon actions should stay disabled and labelled.")
	return true

# --- DNG-36c: Rest reason inside the Rest button -----------------------------------------

## On both phones, in `locale`: with no mana the Rest reason is drawn inside the disabled Rest
## button, under its label, with its whole text; the button keeps its place and size, the
## Retreat caption keeps the full row width under the buttons, the feedback line stays empty,
## and the map cell size does not change. The "life and energy full" reason fits too.
func _check_rest_reason_caption(locale: String) -> bool:
	_reset_files(locale)
	var original_size := get_root().size
	var failure := ""
	for screen_size: Vector2i in SCREEN_SIZES:
		get_root().size = screen_size
		await process_frame
		var main: Control = await _main_in_dungeon()
		main.player_state["current_life"] = 1
		main._update_exploration_actions()
		await _settle()
		var where := "On %s (%s)" % [screen_size, locale]
		var rest_rect_enabled: Rect2 = main.rest_button.get_global_rect()
		var cell_size_enabled: int = main._get_map_cell_size()
		if main.rest_hint_label.is_visible_in_tree() or main.rest_button.disabled:
			failure = "%s an usable Rest button should show no reason." % where
		main.move_player("down")
		main.player_state["current_mana"] = 0
		main._update_exploration_actions()
		await _settle()
		if failure == "":
			failure = _caption_failure(main, where, rest_rect_enabled)
		if failure == "" and main._get_map_cell_size() != cell_size_enabled:
			failure = "%s the Rest reason should not change the map cell size." % where
		if failure == "":
			# Full life and energy (with mana): the other Rest reason must fit too.
			main.player_state["current_mana"] = CombatRules.REST_MANA_COST
			main.player_state["current_life"] = int(main.player_state["life"])
			main.player_state["current_energy"] = int(main.player_state["energy"])
			main._update_exploration_actions()
			await _settle()
			failure = _caption_failure(main, where, rest_rect_enabled)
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

## The first problem with the Rest reason as shown now, or "" when it is inside the Rest button
## under the label, fully readable, with the button unmoved (`rest_rect_enabled`), the Retreat
## caption across the full row and the feedback line empty.
func _caption_failure(main: Control, where: String, rest_rect_enabled: Rect2) -> String:
	var rest_rect: Rect2 = main.rest_button.get_global_rect()
	var rest_hint: Label = main.rest_hint_label
	var rest_hint_rect := rest_hint.get_global_rect()
	if not rest_hint.is_visible_in_tree() or String(rest_hint.text) == "" or String(rest_hint.text) != main._get_rest_block_hint():
		return "%s the Rest reason should be shown in the Rest button, got \"%s\"." % [where, rest_hint.text]
	if String(main.explore_feedback.text) != "":
		return "%s the feedback line should not repeat the Rest reason: \"%s\"." % [where, main.explore_feedback.text]
	if not rest_rect.is_equal_approx(rest_rect_enabled):
		return "%s the Rest button should keep its place and size (%s -> %s)." % [where, rest_rect_enabled, rest_rect]
	if not rest_rect.encloses(rest_hint_rect):
		return "%s the Rest reason should be inside the Rest button (%s vs %s)." % [where, rest_hint_rect, rest_rect]
	# The disabled style moves the button label up, above the reason.
	var style: StyleBox = main.rest_button.get_theme_stylebox("disabled")
	var font: Font = main.rest_button.get_theme_font("font")
	var font_size: int = main.rest_button.get_theme_font_size("font_size")
	var label_bottom: float = rest_rect.position.y + style.get_margin(SIDE_TOP) + (rest_rect.size.y - style.get_minimum_size().y + font.get_height(font_size)) / 2.0
	if label_bottom > rest_hint_rect.position.y + 0.5:
		return "%s the Rest label (bottom %.1f) should end above the reason (top %.1f)." % [where, label_bottom, rest_hint_rect.position.y]
	if font.get_string_size(main.rest_button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > rest_rect.size.x - style.get_minimum_size().x:
		return "%s the Rest label should still fit its button." % where
	if _text_width(rest_hint) > rest_hint.size.x + 0.5 or rest_hint.size.y < rest_hint.get_theme_font("font").get_height(rest_hint.get_theme_font_size("font_size")) - 0.5:
		return "%s \"%s\" should fit inside the Rest button (%.0f > %.0f)." % [where, rest_hint.text, _text_width(rest_hint), rest_hint.size.x]
	var retreat_hint_rect: Rect2 = main.retreat_hint_label.get_global_rect()
	var row_rect: Rect2 = (main.rest_button.get_parent() as Control).get_global_rect()
	if not is_equal_approx(retreat_hint_rect.size.x, row_rect.size.x) or retreat_hint_rect.position.y < row_rect.end.y:
		return "%s the Retreat caption should keep the full row width under the buttons." % where
	return ""
