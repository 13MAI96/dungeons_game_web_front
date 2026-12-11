extends SceneTree
## Verifies the UI polish leftovers of the 2026-12-09 QA retest (DNG-55), in English and Spanish:
## 1. Punctuation rule: message lines (map messages and every line of a dialog body) end with a
##    full stop: treasure and trap results, the sanctuary message, the wall / unreachable taps,
##    the fight victory lines and the dungeon-complete reward lines. The Rest result is a bare
##    list of amounts (a stat-like label) and keeps no full stop.
## 2. The "Low life" warning shown after loading a saved run with 1 life and taking one step
##    appears over the dimmed map: the exploration view is visible and the warning uses the same
##    backdrop as the confirmation dialogs. Run results keep their almost opaque backdrop.
## 3. On the Level Up screen the life penalty hint ends at the same right edge as the rows and
##    leaves a gap before the vertical scrollbar.
## 4. Fight log sentences and the map message never leave one orphan word alone on their second
##    line ("…dodged / it", "…restaurados al / máximo."): they break before the last two words.
## (The abandon dialog total is checked in verify_abandon_as_death, the map size in
## verify_map_entry_size.)
## Run: godot --headless --path . -s res://tests/verify_ui_polish_leftovers.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const FightLog := preload("res://scripts/fight_log.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")
const TEST_SAVE_PATH := "user://verify_ui_polish_leftovers.json"
const TEST_SETTINGS_PATH := "user://verify_ui_polish_leftovers.cfg"
## Galaxy S23 screen (physical pixels), the phone of the QA retest.
const SCREEN_SIZE := Vector2i(1440, 3088)
const LOCALES := ["en", "es"]
## Expected message lines by locale (DNG-55 punctuation rule).
const EXPECTED := {
	"en": {
		"treasure": "Treasure! +12 run XP, +3 energy.",
		"trap": "It was a trap: −2 life.",
		"sanctuary": "Sanctuary: life, energy and mana fully restored.",
		"wall": "That's a wall.",
		"unreachable": "Can't reach that room.",
		"victory": "Enemy defeated: Rat.\n+4 run XP.",
		"completion": "Dungeon complete: +41 level XP, +5 reputation.\nLevel XP: 36 run XP + 5 completion bonus (1 per monster).",
		"rest": "+3 life, +2 energy, −5 mana",
	},
	"es": {
		"treasure": "¡Tesoro! +12 de XP de expedición, +3 de energía.",
		"trap": "Era una trampa: −2 de vida.",
		"sanctuary": "Santuario: vida, energía y maná restaurados al máximo.",
		"wall": "Eso es una pared.",
		"unreachable": "No podés llegar a esa sala.",
		"victory": "Enemigo vencido: Rata.\n+4 de XP de expedición.",
		"completion": "Mazmorra completa: +41 de XP de nivel, +5 de reputación.\nXP de nivel: 36 de XP de expedición + 5 de bonificación por completarla (1 por monstruo).",
		"rest": "+3 de vida, +2 de energía, −5 de maná",
	},
}
## Death penalty of the Level Up check (maximum life 10 − 4 = 6), so the hint is shown.
const PENALTY := 4
## Retest save of the HUD bug (run_pen_low.json): life 20 with a 4 point penalty (maximum 16),
## 1 life left, 12 run XP. A death would add 10 % of 16 rounded up = 2, 6 in total.
const RETEST_LIFE := 20
const RETEST_RUN_XP := 12
## Low-life warning sentence with the resulting penalty total for that hero, by locale.
const LOW_LIFE_WITH_TOTAL := {
	"en": "If it reaches 0, the expedition ends, you lose all your run XP (now 12) and 2 more maximum life (−6 in total) until you level up.",
	"es": "Si llega a 0, la expedición termina, perdés toda tu XP de expedición (ahora 12) y 2 de vida máxima más (en total −6) hasta que subas de nivel.",
}
## English fight-log lines of the S23 retest that wrapped one orphan word, with their outcome tag.
const RETEST_LOG_LINES := [
	{"text": "Your Aimed Strike: bounced off Rat's armor", "outcome": "blocked", "target": "monster", "source": "player"},
	{"text": "Giant Scorpion's Strike: bounced off your armor", "outcome": "blocked", "target": "player", "source": "monster"},
	{"text": "Your Strike: bounced off Giant Scorpion's armor", "outcome": "blocked", "target": "monster", "source": "player"},
	{"text": "Your Aimed Strike: Giant Scorpion dodged it", "outcome": "dodged", "target": "monster", "source": "player"},
	{"text": "Your Strike: Rat dodged it", "outcome": "dodged", "target": "monster", "source": "player"},
]

func _init() -> void:
	# The window size only sticks once the first frame has run.
	await process_frame
	var original_size := get_root().size
	get_root().size = SCREEN_SIZE
	await process_frame
	var checks: Array[Callable] = []
	for locale: String in LOCALES:
		checks.append(_check_message_punctuation.bind(locale))
		checks.append(_check_low_life_warning_dims_map_after_load.bind(locale))
		checks.append(_check_level_up_hint_keeps_scrollbar_gap.bind(locale))
		checks.append(_check_penalty_low_life_warning_keeps_screen.bind(locale))
	checks.append(_check_fight_log_has_no_orphan_word)
	checks.append(_check_map_message_has_no_orphan_word)
	for check: Callable in checks:
		var passed: bool = await check.call()
		if not passed:
			get_root().size = original_size
			return
	get_root().size = original_size
	_reset_files("en")
	TranslationServer.set_locale("en")
	print("verify_ui_polish_leftovers: all checks passed")
	quit(0)

# --- helpers ----------------------------------------------------------------------------

## Clears the test save and writes settings for `locale` with the tutorial already seen.
func _reset_files(locale: String) -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale(locale, TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)

## Instantiates the real main scene with test-only save and settings paths. `reset` clears the
## save first; pass false to keep a save written by a previous instance (Load game).
func _new_main(locale: String, reset: bool = true) -> Control:
	if reset:
		_reset_files(locale)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	await process_frame  # let the scene build its UI before using it
	return main

## Removes and frees a main scene created by _new_main().
func _free_main(main: Control) -> void:
	get_root().remove_child(main)
	main.free()

## Waits a few frames so containers finish their layout.
func _settle() -> void:
	for frame in 3:
		await process_frame

## Reports `message`, frees `main` when given, and ends the run with exit code 1.
func _fail(message: String, main: Control = null) -> bool:
	push_error(message)
	if main != null:
		_free_main(main)
	_reset_files("en")
	TranslationServer.set_locale("en")
	quit(1)
	return false

## Puts `main` in a new game inside a one-row corridor run (entrance and two empty cells),
## standing on the entrance with plenty of energy.
func _enter_corridor(main: Control) -> void:
	main._start_new_game()
	CombatRules.begin_dungeon_experience(main.player_state)
	main.player_state["energy"] = 20
	main.player_state["current_energy"] = 20
	var locations: Array = [{"column": 1, "row": 1, "type": DungeonGenerator.LOCATION_ENTRANCE, "visible": true, "visited": true, "content": {}}]
	for column in range(2, 4):
		locations.append({"column": column, "row": 1, "type": DungeonGenerator.LOCATION_EMPTY, "visible": true, "visited": false, "content": {}})
	main.dungeon = {"number_of_columns": 3, "number_of_rows": 1, "locations": locations}
	main.current_location = main.dungeon["locations"][0]
	main._show_dungeon_explore_view()

# --- checks -------------------------------------------------------------------------------

## Message lines end with a full stop, the Rest amount list does not (DNG-55 punctuation rule).
func _check_message_punctuation(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._start_new_game()
	main.player_state["dungeon_experience"] = 0
	var actual := {
		"treasure": main.format_treasure_result({"success": true, "experience_gained": 12, "energy_restored": 3}),
		"trap": main.format_treasure_result({"success": false, "life_lost": 2}),
		"sanctuary": main.tr("COMBAT_SANCTUARY"),
		"wall": main.tr(main.MAP_TAP_WALL_KEY),
		"unreachable": main.tr(main.MAP_TAP_UNREACHABLE_KEY),
		"victory": main._format_victory_lines({"name": "Rat"}, 4, false),
		"completion": main._format_completion_rewards(41, 36, 5, 5),
		"rest": main._format_rest_result({"life_restored": 3, "energy_restored": 2, "mana_spent": 5}),
	}
	_free_main(main)
	for line_id: String in actual:
		if String(actual[line_id]) != String(EXPECTED[locale][line_id]):
			return _fail("(%s) The %s line should be \"%s\", got \"%s\"." % [locale, line_id, EXPECTED[locale][line_id], actual[line_id]])
	return true

## Load game with a saved run at 1 life, one step: the "Low life" warning opens over the visible,
## dimmed map (same backdrop as the confirmation dialogs), not over an almost black screen.
func _check_low_life_warning_dims_map_after_load(locale: String) -> bool:
	var first: Control = await _new_main(locale)
	_enter_corridor(first)
	first.player_state["life"] = 10
	first.player_state["current_life"] = 1
	first._persist_player_state()
	_free_main(first)

	var main: Control = await _new_main(locale, false)
	main._load_game()
	await _settle()
	if not main.dungeon_explore_view.visible:
		return _fail("(%s) Loading the saved run should show the dungeon map." % locale, main)
	main.move_player("right")
	await _settle()
	var warning_open: bool = main.game_result_modal.visible and main.game_result_title.text == main.tr(main.LOW_LIFE_TITLE_KEY)
	var map_visible: bool = main.dungeon_explore_view.visible
	var warning_backdrop: Color = main.game_result_modal.color
	var dialog_backdrop: Color = main.action_confirmation.color
	main._hide_game_result()
	main._show_game_result("Result", "Message")
	var result_backdrop: Color = main.game_result_modal.color
	_free_main(main)
	if not warning_open:
		return _fail("(%s) One step at 1 life after loading should open the low-life warning." % locale)
	if not map_visible:
		return _fail("(%s) The dungeon map should stay visible behind the low-life warning." % locale)
	if warning_backdrop != dialog_backdrop:
		return _fail("(%s) The low-life warning should dim the map like other dialogs: backdrop %s, dialogs %s." % [locale, warning_backdrop, dialog_backdrop])
	if result_backdrop.a <= dialog_backdrop.a:
		return _fail("(%s) Run results should keep their almost opaque backdrop (alpha %.2f)." % [locale, result_backdrop.a])
	return true

## Level Up with a death penalty: the penalty hint under the life row ends at the rows' right
## edge, and both leave ALLOCATION_SCROLLBAR_GAP before the vertical scrollbar.
func _check_level_up_hint_keeps_scrollbar_gap(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._start_new_game()
	main.player_state["life_sequel_active"] = true
	main.player_state["life_sequel_penalty"] = PENALTY
	main.player_state["current_life"] = int(main.player_state["life"]) - PENALTY
	main.player_state["reserved_progression_points"] = 3
	main._show_level_allocation_view()
	await _settle()
	var bar: VScrollBar = main.allocation_scroll.get_v_scroll_bar()
	var hint := main.allocation_buttons_container.get_node_or_null("LifePenaltyHint") as Control
	var life_row := main.allocation_buttons_container.get_node_or_null("LifeAllocationRow") as Control
	if hint == null or life_row == null or not bar.visible:
		return _fail("(%s) Level Up should show the life row, the penalty hint and a scrollbar." % locale, main)
	var hint_right := hint.get_global_rect().end.x
	var row_right := life_row.get_global_rect().end.x
	var bar_left := bar.get_global_rect().position.x
	var gap: int = main.ALLOCATION_SCROLLBAR_GAP
	_free_main(main)
	if not is_equal_approx(hint_right, row_right):
		return _fail("(%s) The penalty hint should end at the rows' right edge (%.0f, rows %.0f)." % [locale, hint_right, row_right])
	if bar_left - hint_right < gap:
		return _fail("(%s) The penalty hint should keep %d px from the scrollbar (hint ends %.0f, bar starts %.0f)." % [locale, gap, hint_right, bar_left])
	return true

## Width (px) of `text` on one line with `font` at `font_size`.
func _line_width(text: String, font: Font, font_size: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x

## True when `text` laid out `width` px wide would put only its last word on the second line:
## it does not fit on one line, but everything except its last word does.
func _orphans_last_word(text: String, font: Font, font_size: int, width: float) -> bool:
	var words := text.split(" ", false)
	var without_last := " ".join(words.slice(0, words.size() - 1))
	return _line_width(text, font, font_size) > width and _line_width(without_last, font, font_size) <= width

## "" when the shown `text` has no orphan word at `width`: it fits on one line, or it holds an
## explicit line break whose lines both fit and whose second line has at least two words.
## Measures single lines only, so the result does not depend on the text server's break rules
## (the exported game has none, DNG-55). Otherwise the reason.
func _orphan_problem(text: String, font: Font, font_size: int, width: float) -> String:
	if not text.contains("\n"):
		return "" if _line_width(text, font, font_size) <= width else "wraps without a break before its last two words"
	var lines := text.split("\n")
	if lines.size() != 2 or lines[1].split(" ", false).size() < 2:
		return "breaks into %s" % [lines]
	for line: String in lines:
		if _line_width(line, font, font_size) > width:
			return "has a line wider than the log: \"%s\"" % line
	return ""

## The English log sentences of the S23 retest, at the real fight-log width on the S23: each is
## shown on one line, or broken before its last two words; at least one of them would really
## leave its last word alone. Entry texts (get_entry_texts()) stay as written.
func _check_fight_log_has_no_orphan_word() -> bool:
	var main: Control = await _new_main("en")
	_enter_corridor(main)
	main._show_monster_encounter(main.dungeon["locations"][1])
	await _settle()
	var entries: Array[Dictionary] = []
	var orphan_lines := 0  # Retest lines whose plain layout would leave the last word alone.
	for line: Dictionary in RETEST_LOG_LINES:
		entries.assign([{"outcome": line["outcome"], "target": line["target"], "source": line["source"], "damage": 0, "text": line["text"]}])
		main.fight_log.clear_entries()
		main.fight_log.add_entries(entries)
		await _settle()
		var row: Control = main.fight_log.get_child(main.fight_log.get_child_count() - 1)
		var tag := row.get_node("Outcome") as Label
		var label := row.get_node("Text") as Label
		var font := label.get_theme_font("font")
		var width: float = label.size.x
		var shown := label.text
		var stored: Array[String] = main.fight_log.get_entry_texts()
		if stored != [String(line["text"])]:
			return _fail("The log entry text should stay as written: %s" % [stored], main)
		if _orphans_last_word(String(line["text"]), font, FightLog.FONT_SIZE, width):
			orphan_lines += 1
		var problem := _orphan_problem(shown, font, FightLog.FONT_SIZE, width)
		if problem != "":
			return _fail("Fight log \"%s\" (tag %s, text width %.0f) %s." % [line["text"], tag.text, width, problem], main)
	_free_main(main)
	if orphan_lines == 0:
		return _fail("Test setup: none of the retest lines leaves an orphan word at the S23 log width.")
	return true

## The Spanish sanctuary message on the map, at the S23 width, does not leave "máximo." alone on
## its second line (DNG-55); the same rule as the fight log.
func _check_map_message_has_no_orphan_word() -> bool:
	var main: Control = await _new_main("es")
	_enter_corridor(main)
	await _settle()
	main._show_explore_message(main.tr("COMBAT_SANCTUARY"))
	await _settle()
	var label: Label = main.explore_feedback
	var width: float = label.size.x - label.get_theme_stylebox("normal").get_minimum_size().x
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var was_orphan := _orphans_last_word(main.tr("COMBAT_SANCTUARY"), font, font_size, width)
	var problem := _orphan_problem(label.text, font, font_size, width)
	var shown := label.text
	_free_main(main)
	if not was_orphan:
		return _fail("Test setup: the Spanish sanctuary message should leave its last word alone at %.0f px." % width)
	if problem != "":
		return _fail("The sanctuary message \"%s\" %s." % [shown, problem])
	return true

## Names of the exploration controls that must be on screen whenever the map is shown.
func _explore_controls(main: Control) -> Dictionary:
	return {
		"HUD": main.explore_hud,
		"map": main.map_grid,
		"left arrow": main.move_left_button,
		"right arrow": main.move_right_button,
		"Rest": main.rest_button,
		"Retreat": main.retreat_button,
	}

## "" when every exploration control is visible and fully inside the window, otherwise which
## one is not and where it is.
func _controls_off_screen(main: Control) -> String:
	var screen := Rect2(Vector2.ZERO, main.get_viewport().get_visible_rect().size)
	var controls := _explore_controls(main)
	for control_name: String in controls:
		var control := controls[control_name] as Control
		var rect := control.get_global_rect()
		if not control.is_visible_in_tree() or not screen.grow(0.5).encloses(rect):
			return "%s at %s (window %s)" % [control_name, rect, screen.size]
	return ""

## The S23 retest bug (DNG-55, already at 718b0d8): Load game with a death penalty and 1 life,
## one step. The fresh "(max −4 until level up)" hint made the HUD look 500 px taller for a frame,
## the exploration screen grew past the window, and the warning applied the layout at that moment:
## the screen kept the grown rect, so the HUD sat above the window and the arrows, Rest and
## Retreat below it, also after Continue. Now the warning opens over the whole screen, states the
## penalty total, and after Continue every control is on screen and a step still works.
func _check_penalty_low_life_warning_keeps_screen(locale: String) -> bool:
	var first: Control = await _new_main(locale)
	_enter_corridor(first)
	first.player_state["life"] = RETEST_LIFE
	first.player_state["life_sequel_active"] = true
	first.player_state["life_sequel_penalty"] = PENALTY
	first.player_state["current_life"] = 1
	first.player_state["dungeon_experience"] = RETEST_RUN_XP
	first._persist_player_state()
	_free_main(first)

	var main: Control = await _new_main(locale, false)
	main._load_game()
	await _settle()
	main.move_player("right")
	await _settle()
	var warning_open: bool = main.game_result_modal.visible and main.game_result_title.text == main.tr(main.LOW_LIFE_TITLE_KEY)
	var warning_text: String = main.game_result_message.text
	var during_warning := _controls_off_screen(main)
	main._hide_game_result()
	await _settle()
	var after_continue := _controls_off_screen(main)
	var column_before := int(main.current_location["column"])
	main.move_player("right")
	await _settle()
	var stepped: bool = int(main.current_location["column"]) == column_before + 1
	var after_step := _controls_off_screen(main)
	_free_main(main)
	if not warning_open:
		return _fail("(%s) One step at 1 life with a penalty should open the low-life warning." % locale)
	if not warning_text.contains(String(LOW_LIFE_WITH_TOTAL[locale])):
		return _fail("(%s) The low-life warning should state the penalty total: \"%s\"." % [locale, warning_text])
	if during_warning != "":
		return _fail("(%s) Behind the low-life warning the map screen should be in place: %s." % [locale, during_warning])
	if after_continue != "":
		return _fail("(%s) After Continue every map control should be on screen: %s." % [locale, after_continue])
	if not stepped or after_step != "":
		return _fail("(%s) After Continue the arrows should still move the hero and keep the screen in place (%s)." % [locale, after_step])
	return true
