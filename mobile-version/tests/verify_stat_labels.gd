extends SceneTree
## Verifies the stat-labels-and-xp-wording change (DNG-23):
##
## 1. The reputation bar, the level XP bar and the run XP bar carry a text label on every
##    screen that shows them (hub, exploration HUD, fight panel), in English and Spanish, and
##    the label is the same stat name the stat help popup shows. Other stats stay icon-only.
## 2. Every label fits the compact label column without being trimmed, in both languages.
## 3. The stat help explains what reputation is for, that run XP is lost when energy or life
##    runs out and is added to level XP on Retreat or completion, and that level XP fills the
##    level bar.
## 4. Results, the tutorial, the low-energy warning and the victory screen use the same two XP
##    terms, and no translation still uses the retired "Dungeon XP" / "Total XP" wording.
## 5. A real tap on the reputation label opens the reputation help.
## Run: godot --headless --path . -s res://tests/verify_stat_labels.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const StatHelp := preload("res://scripts/stat_help.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")
const TEST_SAVE_PATH := "user://verify_stat_labels.json"
const TEST_SETTINGS_PATH := "user://verify_stat_labels.cfg"
## Translation files checked for retired wording and duplicate keys, by locale.
const PO_FILES := {"en": "res://localization/menu.en.po", "es": "res://localization/menu.es.po"}
## Expected bar label of each labelled stat, by locale. These are the agreed DNG-23 terms.
const EXPECTED_LABELS := {
	"en": {"reputation": "Reputation", "experience": "Level XP", "dungeon_experience": "Run XP"},
	"es": {"reputation": "Reputación", "experience": "XP nivel", "dungeon_experience": "XP expedición"},
}
## How running text refers to each XP kind, by locale (labels are the short form of these).
const XP_TERMS := {
	"en": {"level": "level xp", "run": "run xp"},
	"es": {"level": "xp de nivel", "run": "xp de expedición"},
}
## Words each stat help must contain, by locale, so it explains the rule the ticket asks for.
const HELP_MUST_MENTION := {
	"en": {
		"reputation": ["dungeon", "reputation level"],
		"experience": ["level bar", "run xp", "retreat"],
		"dungeon_experience": ["level xp", "retreat", "energy", "lost"],
	},
	"es": {
		"reputation": ["mazmorra", "nivel de reputación"],
		"experience": ["barra de nivel", "xp de expedición", "retirada"],
		"dungeon_experience": ["xp de nivel", "retirada", "energía", "pierde"],
	},
}
## Texts outside the stat bars that talk about run XP: retreat summary, abandon dialog (the
## abandon result now reads as a death, DNG-54, and the lost run XP line follows it), depletion
## results, low-energy, low-life and turn-back warnings (DNG-29 to DNG-31), victory screen and
## tutorial pages.
const RUN_XP_TEXT_KEYS := [
	"RESULT_RETREATED_KEPT",
	"CONFIRM_ABANDON_MESSAGE",
	"DUNGEON_EXPERIENCE_LOST",
	"LOW_ENERGY_MESSAGE",
	"LOW_ENERGY_MESSAGE_NO_EXPERIENCE",
	"LOW_LIFE_MESSAGE",
	"LOW_LIFE_MESSAGE_NO_EXPERIENCE",
	"TURN_BACK_MESSAGE",
	"TURN_BACK_MESSAGE_NO_EXPERIENCE",
	"FIGHT_VICTORY_EXPERIENCE",
	"FIGHT_VICTORY_RUN_TOTAL",
	"TUTORIAL_EXPERIENCE_TITLE",
	"TUTORIAL_EXPERIENCE_BODY",
	"TUTORIAL_RETREAT_BODY",
	"STAT_LIFE_HELP",
	"STAT_ENERGY_HELP",
]
## Texts outside the stat bars that talk about level XP: retreat progress lines, the dungeon
## completion reward and the tutorial.
const LEVEL_XP_TEXT_KEYS := [
	"RESULT_RETREATED_PROGRESS",
	"RESULT_RETREATED_LEVEL_READY",
	"DUNGEON_COMPLETED_REWARDS",
	"FIGHT_VICTORY_RUN_TOTAL",
	"LOW_ENERGY_MESSAGE",
	"TUTORIAL_EXPERIENCE_BODY",
	"TUTORIAL_RETREAT_BODY",
]
## Wording replaced by DNG-23; no translation may use it any more (compared in lower case).
const RETIRED_PHRASES := {
	"en": ["dungeon xp", "dungeon experience", "total xp", "total experience"],
	"es": ["xp mazmorra", "xp de mazmorra", "experiencia de mazmorra", "xp total", "experiencia total"],
}
## Layout tolerance in logical px.
const EPSILON := 0.5

var main: Control

func _init() -> void:
	if not _check_po_wording():
		return
	for locale: String in EXPECTED_LABELS:
		_reset_files(locale)
		main = _new_main()
		await process_frame
		var checks: Array[Callable] = [
			_check_hub_labels,
			_check_exploration_and_fight_labels,
			_check_labels_fit_compact_column,
			_check_help_explains_progression,
			_check_tap_on_reputation_label,
		]
		for check: Callable in checks:
			var passed: bool = await check.call(locale)
			if not passed:
				return
		_free_main()
	_reset_files("en")
	TranslationServer.set_locale("en")
	quit(0)

# --- helpers ----------------------------------------------------------------------------

## Clears the test save and writes settings for `locale` with the tutorial already seen.
func _reset_files(locale: String) -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale(locale, TEST_SETTINGS_PATH)
	# The first-run tutorial has its own test; mark it seen so it does not cover the bars.
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)

## Instantiates the real main scene with test-only save and settings paths.
func _new_main() -> Control:
	var instance := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	instance.save_path = TEST_SAVE_PATH
	instance.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(instance)
	return instance

## Removes the main scene started by `_new_main()`, if any.
func _free_main() -> void:
	if is_instance_valid(main):
		get_root().remove_child(main)
		main.free()

## Reports `message` with the current locale, cleans up and stops the test with code 1.
func _fail(message: String) -> bool:
	push_error("[%s] %s" % [TranslationServer.get_locale(), message])
	_free_main()
	_reset_files("en")
	quit(1)
	return false

## Lets containers lay out after a screen change so global rects are final.
func _settle_layout() -> void:
	for i in 3:
		await process_frame

## Sends a real tap (press and release) at `position`, after the screen-change input
## cooldown (DNG-9) runs out, as a player's deliberate tap would.
func _tap(position: Vector2) -> void:
	while main.is_input_cooldown_active():
		await process_frame
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = position
		event.global_position = position
		get_root().push_input(event, true)
	await process_frame

## Reads a gettext .po file into {msgid: msgstr}; a repeated msgid is stored under
## "__duplicates__" so the caller can report it. Only single-line entries are used here.
func _read_po(path: String) -> Dictionary:
	var entries: Dictionary = {"__duplicates__": []}
	var file := FileAccess.open(path, FileAccess.READ)
	var current_id := ""
	while not file.eof_reached():
		var line := file.get_line()
		if line.begins_with("msgid \""):
			current_id = line.trim_prefix("msgid \"").trim_suffix("\"")
		elif line.begins_with("msgstr \"") and current_id != "":
			if entries.has(current_id):
				(entries["__duplicates__"] as Array).append(current_id)
			entries[current_id] = line.trim_prefix("msgstr \"").trim_suffix("\"").c_unescape()
			current_id = ""
	return entries

## Row of `stat_key` inside `container`, named as `_create_stat_bar()` names it.
func _find_row(container: Node, stat_key: String) -> Control:
	return container.get_node_or_null("%sStatBar" % stat_key.capitalize().replace(" ", "")) as Control

## Checks the rows of `container` on `screen_name`: each labelled stat of `labelled_keys`
## shows its expected label (equal to the stat help name), and every other row has no label.
func _check_row_labels(container: Node, labelled_keys: Array, locale: String, screen_name: String) -> bool:
	for row_variant: Variant in container.get_children():
		var row := row_variant as Control
		var stat_key := String(row.get_meta(main.STAT_KEY_META, ""))
		var label := row.get_node_or_null("Label") as Label
		if not labelled_keys.has(stat_key):
			if label != null:
				return _fail("%s: the %s bar should stay icon-only (found label '%s')." % [screen_name, stat_key, label.text])
			continue
		var expected := String(EXPECTED_LABELS[locale][stat_key])
		if label == null or label.text != expected:
			return _fail("%s: the %s bar should be labelled '%s' (got '%s')." % [screen_name, stat_key, expected, label.text if label != null else "<none>"])
		if label.text != StatHelp.get_stat_name(stat_key):
			return _fail("%s: the %s label should match its stat help name '%s'." % [screen_name, stat_key, StatHelp.get_stat_name(stat_key)])
	for stat_key: String in labelled_keys:
		if _find_row(container, stat_key) == null:
			return _fail("%s should show the %s bar." % [screen_name, stat_key])
	return true

# --- checks -----------------------------------------------------------------------------

## Both .po files: no duplicate msgid, no retired XP wording anywhere, and the texts that talk
## about run XP or level XP use the same terms as the bar labels.
func _check_po_wording() -> bool:
	for locale: String in PO_FILES:
		var entries := _read_po(String(PO_FILES[locale]))
		var duplicates: Array = entries["__duplicates__"]
		if not duplicates.is_empty():
			return _fail("%s has duplicate msgids: %s" % [PO_FILES[locale], duplicates])
		for key: String in entries:
			if key == "__duplicates__":
				continue
			var text := String(entries[key]).to_lower()
			for phrase: String in RETIRED_PHRASES[locale]:
				if text.contains(phrase):
					return _fail("%s %s still uses the retired wording '%s': %s" % [locale, key, phrase, entries[key]])
		for key: String in RUN_XP_TEXT_KEYS:
			if not String(entries.get(key, "")).to_lower().contains(String(XP_TERMS[locale]["run"])):
				return _fail("%s %s should call run XP '%s': %s" % [locale, key, XP_TERMS[locale]["run"], entries.get(key, "<missing>")])
		for key: String in LEVEL_XP_TEXT_KEYS:
			if not String(entries.get(key, "")).to_lower().contains(String(XP_TERMS[locale]["level"])):
				return _fail("%s %s should call level XP '%s': %s" % [locale, key, XP_TERMS[locale]["level"], entries.get(key, "<missing>")])
	return true

## Hub: reputation and level XP are labelled; the other hub stats stay icon-only.
func _check_hub_labels(locale: String) -> bool:
	main._start_new_game()
	await _settle_layout()
	return _check_row_labels(main.stats_column, ["reputation", "experience"], locale, "Hub")

## Exploration HUD (level and run XP) and the fight panel's player side (reputation, level
## and run XP) carry the same labels; the monster side has none.
func _check_exploration_and_fight_labels(locale: String) -> bool:
	main._start_new_game()
	CombatRules.begin_dungeon_experience(main.player_state)
	main.dungeon = {"number_of_columns": 2, "number_of_rows": 1, "locations": [
		{"column": 1, "row": 1, "type": DungeonGenerator.LOCATION_ENTRANCE, "visible": true, "visited": true, "content": {}},
		{"column": 2, "row": 1, "type": DungeonGenerator.LOCATION_MONSTER, "visible": true, "visited": false,
			"content": {"name": "Rat", "level": 1, "life": 5, "current_life": 5, "max_life": 5, "armor": 1, "speed": 1, "strength": 1, "mana": 0, "experience": 2, "attacks": []}},
	]}
	main.current_location = main.dungeon["locations"][0]
	main.previous_location = {}
	main.active_monster_location = {}
	main._mark_visible_locations()
	main._render_map()
	main._update_direction_buttons()
	main._update_exploration_actions()
	main._apply_player_stats()
	main._show_dungeon_explore_view()
	await _settle_layout()
	if not _check_row_labels(main.exploration_stats_container, ["experience", "dungeon_experience"], locale, "Exploration"):
		return false
	main._show_monster_encounter(main.dungeon["locations"][1])
	await _settle_layout()
	if not _check_row_labels(main.encounter_player_stat_bars, ["reputation", "experience", "dungeon_experience"], locale, "Fight panel (player)"):
		return false
	if not _check_row_labels(main.monster_stat_bars, [], locale, "Fight panel (monster)"):
		return false
	main.active_monster_location = {}
	main.dungeon = {}
	main._show_new_game_view()
	await _settle_layout()
	return true

## Every bar label fits the compact column (the narrowest one) at the stat font, so none is
## trimmed with an ellipsis on any screen.
func _check_labels_fit_compact_column(locale: String) -> bool:
	var label := (_find_row(main.stats_column, "reputation").get_node("Label")) as Label
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	if font_size != UiTheme.FONT_STAT:
		return _fail("Stat labels should use the stat font size %d (got %d)." % [UiTheme.FONT_STAT, font_size])
	for stat_key: String in main.STAT_BAR_LABEL_KEYS:
		var text := tr(String(main.STAT_BAR_LABEL_KEYS[stat_key]))
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		if width > main.STAT_LABEL_WIDTH_COMPACT + EPSILON:
			return _fail("The %s label '%s' needs %.1f px, more than the %d px compact column." % [stat_key, text, width, main.STAT_LABEL_WIDTH_COMPACT])
	return true

## The stat help explains each progression stat: what reputation is for and how it grows,
## that level XP fills the level bar and receives run XP, and that run XP is lost when energy
## or life runs out and added to level XP on Retreat or completion.
func _check_help_explains_progression(locale: String) -> bool:
	var must_mention: Dictionary = HELP_MUST_MENTION[locale]
	for stat_key: String in must_mention:
		var description := StatHelp.get_stat_description(stat_key).to_lower()
		for word: String in must_mention[stat_key]:
			if not description.contains(word):
				return _fail("The %s help should mention '%s': %s" % [stat_key, word, description])
	return true

## A real tap on the reputation label opens the reputation help, titled like the label.
func _check_tap_on_reputation_label(locale: String) -> bool:
	main._show_new_game_view()
	await _settle_layout()
	var label := _find_row(main.stats_column, "reputation").get_node("Label") as Control
	await _tap(label.get_global_rect().get_center())
	if not main.stat_help_popup.is_open() or main.stat_help_popup.shown_stat_key != "reputation":
		return _fail("Tapping the reputation label should open the reputation help.")
	if main.stat_help_popup.name_label.text != String(EXPECTED_LABELS[locale]["reputation"]):
		return _fail("The reputation help should be titled like its bar label.")
	await _tap(Vector2(4, 4))
	if main.stat_help_popup.is_open():
		return _fail("A tap anywhere should close the stat help.")
	return true
