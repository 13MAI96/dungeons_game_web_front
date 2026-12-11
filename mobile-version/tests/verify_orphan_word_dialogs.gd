extends SceneTree
## Verifies the orphan-word-dialogs change (DNG-57), in English and Spanish at the Galaxy S23
## width: dialog bodies (confirmations, run-safety warnings, run results, the fight victory),
## the tutorial pages, the stat help popup and the class cards never leave a single word alone
## on the last line of a paragraph; text that fits on one line is left as it is; the fix never
## adds a line; the label lays its text out again after a window resize and a language change.
## The real labels are checked with Label.get_character_bounds(), so the check follows the
## label's own line breaking, not the TextWrap model. A plain probe label with the original text
## proves that some of the checked texts really would leave an orphan word without the fix.
## Run: godot --headless --path . -s res://tests/verify_orphan_word_dialogs.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const StatHelp := preload("res://scripts/stat_help.gd")
const TextWrap := preload("res://scripts/text_wrap.gd")
const TEST_SAVE_PATH := "user://verify_orphan_word_dialogs.json"
const TEST_SETTINGS_PATH := "user://verify_orphan_word_dialogs.cfg"
## Galaxy S23 screen (physical pixels), the phone of the QA retests.
const SCREEN_SIZE := Vector2i(1440, 3088)
## A narrower phone used to check the re-layout after a resize.
const NARROW_SCREEN_SIZE := Vector2i(1080, 2220)
const LOCALES := ["en", "es"]
const CLASS_IDS := ["mage", "knight", "thief"]

## Labels whose original text would have left an orphan word, per locale (test setup check).
var orphan_texts_fixed: Dictionary = {}

func _init() -> void:
	# The window size only sticks once the first frame has run.
	await process_frame
	var original_size := get_root().size
	get_root().size = SCREEN_SIZE
	await process_frame
	var checks: Array[Callable] = [_check_paragraph_helper]
	for locale: String in LOCALES:
		orphan_texts_fixed[locale] = 0
		checks.append(_check_confirmations.bind(locale))
		checks.append(_check_run_warnings_and_results.bind(locale))
		checks.append(_check_tutorial_pages.bind(locale))
		checks.append(_check_stat_help.bind(locale))
		checks.append(_check_class_cards.bind(locale))
		checks.append(_check_some_text_needed_the_fix.bind(locale))
	checks.append(_check_resize_and_language_change)
	for check: Callable in checks:
		var passed: bool = await check.call()
		if not passed:
			get_root().size = original_size
			return
	get_root().size = original_size
	_reset_files("en")
	TranslationServer.set_locale("en")
	print("verify_orphan_word_dialogs: all checks passed ", orphan_texts_fixed)
	quit(0)

# --- helpers ----------------------------------------------------------------------------

## Clears the test save and writes settings for `locale` with the tutorial already seen.
func _reset_files(locale: String) -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale(locale, TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)

## Instantiates the real main scene in `locale` with test-only save and settings paths.
func _new_main(locale: String) -> Control:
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

## Waits a few frames so containers finish their layout (and labels their re-layout).
func _settle() -> void:
	for frame in 4:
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

## Puts `main` in a new game inside a one-row corridor run, standing on its far end (away from
## the entrance, so the turn-back warning can apply) with 6 run XP.
func _enter_corridor(main: Control) -> void:
	main._start_new_game()
	CombatRules.begin_dungeon_experience(main.player_state)
	main.player_state["dungeon_experience"] = 6
	var locations: Array = [{"column": 1, "row": 1, "type": DungeonGenerator.LOCATION_ENTRANCE, "visible": true, "visited": true, "content": {}}]
	for column in range(2, 5):
		locations.append({"column": column, "row": 1, "type": DungeonGenerator.LOCATION_EMPTY, "visible": true, "visited": true, "content": {}})
	main.dungeon = {"number_of_columns": 4, "number_of_rows": 1, "locations": locations}
	main.current_location = main.dungeon["locations"][3]
	main._show_dungeon_explore_view()

## Start offsets (in `text`) of the words of the paragraph that starts at `start` and ends
## before `end`.
func _word_starts(text: String, start: int, end: int) -> Array[int]:
	var starts: Array[int] = []
	for index in range(start, end):
		if text[index] != " " and (index == start or text[index - 1] == " "):
			starts.append(index)
	return starts

## Top of the line that holds character `index` of `label`, as the label laid it out.
func _line_top(label: Label, index: int) -> float:
	return roundf(label.get_character_bounds(index).position.y)

## Paragraphs of `label` (text between "\n") whose last word sits alone on its own line, as
## laid out by the label itself.
func _orphan_paragraphs(label: Label) -> Array[String]:
	var orphans: Array[String] = []
	var text := label.text
	var start := 0
	for paragraph: String in text.split("\n"):
		var end := start + paragraph.length()
		var words := _word_starts(text, start, end)
		if words.size() >= 2 and _line_top(label, words[words.size() - 1]) != _line_top(label, words[words.size() - 2]):
			orphans.append(paragraph)
		start = end + 1
	return orphans

## Plain wrapping label laid over `label` (same theme variation, font size and width) showing
## `text` without the fix: how the text would look before DNG-57.
func _make_probe(label: Label, text: String) -> Label:
	var probe := Label.new()
	probe.theme_type_variation = label.theme_type_variation
	if label.has_theme_font_size_override("font_size"):
		probe.add_theme_font_size_override("font_size", label.get_theme_font_size("font_size"))
	probe.autowrap_mode = label.autowrap_mode
	probe.horizontal_alignment = label.horizontal_alignment
	probe.text = text
	label.add_child(probe)
	probe.size = Vector2(label.size.x, 0.0)
	return probe

## "" when the laid-out `label` is fine, otherwise the problem: a paragraph ends on a single word,
## the fix added a line, or it changed a paragraph that fits on one line. Also counts, for
## `locale`, the labels whose original text would have left an orphan word.
func _label_problem(label: Label, locale: String, what: String) -> String:
	if label.size.x <= 0.0 or label.text == "":
		return "%s: the label has no width or no text" % what
	var orphans := _orphan_paragraphs(label)
	if not orphans.is_empty():
		return "%s leaves a single last word in %s (%s)" % [what, orphans, label.text]
	var source := TextWrap.source_text(label)
	var probe := _make_probe(label, source)
	var probe_orphans := _orphan_paragraphs(probe)
	var probe_lines := probe.get_line_count()
	probe.free()
	if not probe_orphans.is_empty():
		orphan_texts_fixed[locale] = int(orphan_texts_fixed[locale]) + 1
	if label.get_line_count() > probe_lines:
		return "%s takes %d lines, %d without the fix (%s)" % [what, label.get_line_count(), probe_lines, label.text]
	var shown_lines := label.text.split("\n")
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var width := label.size.x - label.get_theme_stylebox("normal").get_minimum_size().x
	for paragraph: String in source.split("\n"):
		var fits := font.get_string_size(paragraph, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= width
		if fits and not shown_lines.has(paragraph):
			return "%s broke the paragraph \"%s\" that fits on one line (%s)" % [what, paragraph, label.text]
	return ""

# --- checks -------------------------------------------------------------------------------

## The paragraph helper: a fitting text is unchanged, an orphan on line 2 or 3 is fixed, every
## paragraph of a multi-line text is handled on its own, and a too-narrow width changes nothing.
func _check_paragraph_helper() -> bool:
	var font := ThemeDB.fallback_font
	var size := 16
	# Narrowest width (whole px) whose wrapped lines hold exactly three "word"s, as the label wraps.
	var width := 1.0
	while TextWrap.wrapped_lines("word word word word", font, size, width) != PackedStringArray(["word word word", "word"]):
		width += 1.0
		if width > 1000.0:
			return _fail("Test setup: no width wraps three words per line.")
	var cases := [
		["word word word", "word word word"],  # Fits on one line: unchanged.
		["word word word word", "word word\nword word"],  # Orphan on line 2.
		["word word word word word word word", "word word word word word\nword word"],  # Orphan on line 3.
		["word word word word word", "word word word word word"],  # Two words already on line 2.
		["word word word word\nword word word word", "word word\nword word\nword word\nword word"],  # Per paragraph.
	]
	for case: Array in cases:
		var shown := TextWrap.avoid_orphan_words(String(case[0]), font, size, width)
		if shown != String(case[1]):
			return _fail("avoid_orphan_words(\"%s\") should give \"%s\", got \"%s\"." % [case[0], case[1], shown])
	if TextWrap.avoid_orphan_words("word word word word", font, size, 10.0) != "word word word word":
		return _fail("A word wider than the label should leave the text unchanged.")
	return true

## Confirmation dialog bodies: new game, back to menu, abandon (plain, with a penalty total and on
## the last life) and the class choice. Each case opens its dialog with the real request.
func _check_confirmations(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	_enter_corridor(main)
	var cases: Array[Dictionary] = [
		{"name": "new game", "penalty": 0, "open": func() -> void:
			main._show_confirmation(main.CONFIRM_NEW_GAME_TITLE_KEY, main.CONFIRM_NEW_GAME_MESSAGE_KEY, Callable())},
		{"name": "back to menu", "penalty": 0, "open": main._request_exit_to_menu},
		{"name": "abandon", "penalty": 0, "open": main._request_abandon_expedition},
		{"name": "abandon with total", "penalty": 4, "open": main._request_abandon_expedition},
		{"name": "abandon on the last life", "penalty": 9, "open": main._request_abandon_expedition},
		{"name": "choose class", "penalty": 0, "open": main._request_player_class.bind("knight")},
	]
	for case: Dictionary in cases:
		main._close_confirmation()
		main.player_state["life_sequel_penalty"] = int(case["penalty"])
		main.player_state["current_life"] = CombatRules.get_effective_max_life(main.player_state)
		(case["open"] as Callable).call()
		await _settle()
		if not main.action_confirmation.visible:
			return _fail("(%s) The %s confirmation should be open." % [locale, case["name"]], main)
		var problem := _label_problem(main.confirmation_message, locale, "(%s) The %s confirmation" % [locale, case["name"]])
		if problem != "":
			return _fail(problem + ".", main)
	_free_main(main)
	return true

## Run-safety warnings (low life, low energy, turn back), the retreat result and the fight victory.
func _check_run_warnings_and_results(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	_enter_corridor(main)
	await _settle()
	var cases: Array[Dictionary] = []
	main.player_state["current_life"] = 1
	cases.append({"name": "low life", "warning": main._build_low_life_warning()})
	main.player_state["life_sequel_penalty"] = 4
	cases.append({"name": "low life with total", "warning": main._build_low_life_warning()})
	main.player_state["life_sequel_penalty"] = 0
	main.player_state["current_energy"] = 1
	cases.append({"name": "low energy", "warning": main._build_low_energy_warning()})
	main.player_state["current_energy"] = 4
	cases.append({"name": "turn back", "warning": main._build_turn_back_warning()})
	for case: Dictionary in cases:
		var warning: Dictionary = case["warning"]
		if warning.is_empty():
			return _fail("(%s) Test setup: the %s warning should apply." % [locale, case["name"]], main)
		main._show_run_warning(String(warning["title"]), String(warning["message"]))
		await _settle()
		var problem := _label_problem(main.game_result_message, locale, "(%s) The %s warning" % [locale, case["name"]])
		if problem != "":
			return _fail(problem + ".", main)
		main._hide_game_result()
	main._show_game_result(main.tr(main.RESULT_RETREATED_TITLE_KEY), main._format_retreat_summary(6))
	await _settle()
	var result_problem := _label_problem(main.game_result_message, locale, "(%s) The retreat result" % locale)
	if result_problem != "":
		return _fail(result_problem + ".", main)
	main._hide_game_result()
	main._show_fight_victory({"name": "Giant Scorpion"}, 12)
	await _settle()
	var victory_problem := _label_problem(main.fight_victory_message, locale, "(%s) The fight victory" % locale)
	if victory_problem != "":
		return _fail(victory_problem + ".", main)
	_free_main(main)
	return true

## Every tutorial page body.
func _check_tutorial_pages(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._show_settings_view()
	main._open_tutorial()
	var tutorial = main.tutorial_overlay
	for page in tutorial.page_count():
		await _settle()
		var problem := _label_problem(tutorial.body_label, locale, "(%s) Tutorial page %d" % [locale, page + 1])
		if problem != "":
			return _fail(problem + ".", main)
		tutorial.next_page()
	_free_main(main)
	return true

## The stat help popup of every stat and help topic.
func _check_stat_help(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._start_new_game()
	var popup: StatHelp = main.stat_help_popup
	var keys: Array = StatHelp.STAT_TEXT_KEYS.keys() + StatHelp.TOPIC_TEXT_KEYS.keys()
	for stat_key: String in keys:
		popup.show_stat(stat_key)
		await _settle()
		var problem := _label_problem(popup.description_label, locale, "(%s) The %s help" % [locale, stat_key])
		if problem != "":
			return _fail(problem + ".", main)
		popup.close()
	_free_main(main)
	return true

## The class cards of the Level Up class choice (description and choice hint).
func _check_class_cards(locale: String) -> bool:
	var main: Control = await _new_main(locale)
	main._start_new_game()
	main.player_state["level"] = CombatRules.CLASS_CHOICE_LEVEL
	main.player_state["selected_class"] = ""
	main._show_level_allocation_view()
	await _settle()
	var labels: Dictionary = {"class choice hint": main.class_choice_container.get_node("ClassChoiceHeader/ClassChoiceHint")}
	for class_id: String in CLASS_IDS:
		labels["%s card" % class_id] = main.class_choice_container.get_node("%sClassOption/Content/ClassDescription" % class_id.capitalize())
	for what: String in labels:
		var problem := _label_problem(labels[what] as Label, locale, "(%s) The %s" % [locale, what])
		if problem != "":
			return _fail(problem + ".", main)
	_free_main(main)
	return true

## Test setup: at least one of the texts checked in `locale` would really have left an orphan
## word without the fix, so the checks above exercise it.
func _check_some_text_needed_the_fix(locale: String) -> bool:
	if int(orphan_texts_fixed[locale]) == 0:
		return _fail("(%s) Test setup: none of the checked texts would leave an orphan word at the S23 width." % locale)
	return true

## The open low-life warning is laid out again when the window gets narrower and after a
## language change (re-translated texts), with no orphan word each time.
func _check_resize_and_language_change() -> bool:
	var main: Control = await _new_main("en")
	_enter_corridor(main)
	main.player_state["current_life"] = 1
	var warning: Dictionary = main._build_low_life_warning()
	main._show_run_warning(String(warning["title"]), String(warning["message"]))
	await _settle()
	var wide_width: float = main.game_result_message.size.x
	get_root().size = NARROW_SCREEN_SIZE
	await _settle()
	var problem := _label_problem(main.game_result_message, "en", "(en) The low-life warning after a resize")
	get_root().size = SCREEN_SIZE
	if problem != "":
		return _fail(problem + ".", main)
	await _settle()
	if not is_equal_approx(wide_width, main.game_result_message.size.x):
		return _fail("Test setup: the warning should get its S23 width back (%.0f, now %.0f)." % [wide_width, main.game_result_message.size.x], main)
	if TextWrap.source_text(main.game_result_message) != String(warning["message"]):
		return _fail("The warning should keep its original text as the source after a resize.", main)
	# A language change re-translates the open confirmation through _apply_menu_text().
	main._hide_game_result()
	main._request_abandon_expedition()
	await _settle()
	main._select_locale("es")
	await _settle()
	var spanish := TextWrap.source_text(main.confirmation_message)
	if not spanish.begins_with(TranslationServer.translate("CONFIRM_ABANDON_MESSAGE").get_slice("{", 0)):
		return _fail("The abandon confirmation should be re-translated to Spanish (got \"%s\")." % spanish, main)
	problem = _label_problem(main.confirmation_message, "es", "(es) The abandon confirmation after a language change")
	if problem != "":
		return _fail(problem + ".", main)
	main._select_locale("en")
	_free_main(main)
	return true
