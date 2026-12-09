extends SceneTree
## Verifies DNG-48: the fight screen fits a phone in its worst case, i.e. the death penalty hint
## under the player's life bar (DNG-46), all four attacks (level-10 Mage: Golpe, Golpe certero,
## Ataque pesado, Chispa arcana) and a long Spanish monster name with a two-digit level
## ("Murciélago Nv. 25").
## On every phone size:
## - the monster name, every attack button and Flee are fully inside the viewport and do not
##   overlap each other;
## - the monster name is one line and "Nv. 25" is joined by a non-breaking space, so it can never
##   be split from its number;
## - no attack button text is cut: the name and the cost line (Chispa arcana's "−10 armadura")
##   fit inside their button.
## Run: godot --headless --path . -s res://tests/verify_fight_layout_fits.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const AttackButtons := preload("res://scripts/attack_buttons.gd")
const TEST_SAVE_PATH := "user://verify_fight_layout_fits.json"
const TEST_SETTINGS_PATH := "user://verify_fight_layout_fits.cfg"
## Phone screens (physical pixels): Galaxy S23 of the bug report, Pixel 3a and a 16:9 phone.
const SCREEN_SIZES := [Vector2i(1440, 3088), Vector2i(1080, 2220), Vector2i(1080, 1920)]
## Death penalty shown by the hint (maximum life 10 − 4 = 6).
const PENALTY := 4
## The four attacks of a level-10 Mage, in button order.
const ATTACK_IDS := ["basic_attack", "aimed_strike", "heavy_attack", "arcane_spark"]
## Monster level of the ticket: two digits make the name line longer.
const MONSTER_LEVEL := 25
## Expected header: "Nv." and the level joined by a non-breaking space (U+00A0).
const EXPECTED_NAME := "Murciélago Nv. 25"

func _init() -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale("es", TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	await process_frame  # let the scene build its UI before using it
	_start_worst_case_encounter(main)
	var original_size := get_root().size
	var failure := ""
	for screen_size: Vector2i in SCREEN_SIZES:
		get_root().size = screen_size
		await process_frame
		await process_frame
		failure = _check_layout(main, "On %s" % screen_size)
		if failure != "":
			break
	get_root().size = original_size
	get_root().remove_child(main)
	main.free()
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	TranslationServer.set_locale("en")
	if failure != "":
		push_error(failure)
		quit(1)
		return
	print("verify_fight_layout_fits: all checks passed")
	quit(0)

## Opens an encounter with a level-25 Bat for a level-10 Mage (four attacks) who carries the
## death penalty, so the fight panel shows the penalty hint.
func _start_worst_case_encounter(main: Control) -> void:
	main._start_new_game()
	var player := CombatRules.create_default_player()
	player["level"] = 10
	player["selected_class"] = "mage"
	player["life_sequel_active"] = true
	player["life_sequel_penalty"] = PENALTY
	player["current_life"] = int(player["life"]) - PENALTY
	player["current_energy"] = 99
	player["current_mana"] = 99
	main.player_state = player
	CombatRules.begin_dungeon_experience(main.player_state)
	var monster := {
		"name": "Bat", "level": MONSTER_LEVEL, "image": "Bat", "experience": 1,
		"life": 60, "max_life": 60, "current_life": 60,
		"armor": 8, "current_armor": 8, "mana": 10, "max_mana": 10, "current_mana": 10,
		"strength": 9, "current_strength": 9, "speed": 9, "current_speed": 9,
		"attacks": [{"name": "Bite", "damage": 4, "critical_threshold": 20, "critical_damage_percent": 100, "mana_cost": 0, "effects": []}],
	}
	var location := {"column": 2, "row": 1, "type": "MONSTER", "visible": true, "visited": false, "content": monster}
	main.dungeon = {"number_of_columns": 2, "number_of_rows": 1, "q_locations": 2, "locations": [
		{"column": 1, "row": 1, "type": "ENTRANCE", "visible": true, "visited": true, "content": {}},
		location,
	]}
	main.current_location = location
	main._show_monster_encounter(location)

## Every layout check of the ticket on the current screen size; "" when all pass, otherwise the
## failure message prefixed with `where`.
func _check_layout(main: Control, where: String) -> String:
	if main.encounter_player_stat_bars.get_node_or_null("LifePenaltyHint") == null:
		return "%s the fight panel should show the penalty hint (worst case)." % where
	var attack_ids: Array = main.attack_buttons.attack_ids
	if attack_ids != ATTACK_IDS:
		return "%s the four attacks should be shown, got %s." % [where, attack_ids]
	if main.monster_name.text != EXPECTED_NAME:
		return "%s the monster name should read \"%s\" with a non-breaking space, got \"%s\"." % [where, EXPECTED_NAME, main.monster_name.text]
	if main.monster_name.get_line_count() != 1:
		return "%s the monster name should fit on one line, got %d lines." % [where, main.monster_name.get_line_count()]
	var viewport := Rect2(Vector2.ZERO, main.get_viewport_rect().size)
	var parts := {"monster name": main.monster_name.get_global_rect(), "Flee": main.flee_button.get_global_rect()}
	for index in main.attack_buttons.buttons.size():
		parts[String(ATTACK_IDS[index])] = (main.attack_buttons.buttons[index] as Button).get_global_rect()
	for part: String in parts:
		if not viewport.encloses(parts[part]):
			return "%s the %s should be fully on screen (%s in %s)." % [where, part, parts[part], viewport]
	var names := parts.keys()
	for first in names.size():
		for second in range(first + 1, names.size()):
			if (parts[names[first]] as Rect2).intersects(parts[names[second]]):
				return "%s the %s and the %s should not overlap." % [where, names[first], names[second]]
	for index in main.attack_buttons.buttons.size():
		var clipped := _clipped_button_text(main.attack_buttons.buttons[index])
		if clipped != "":
			return "%s the %s button text \"%s\" should not be cut." % [where, ATTACK_IDS[index], clipped]
	return ""

## The first text of attack `button` that does not fit inside it ("" when every text fits): its
## name, then the parts of the cost line, which must all fit in the button minus its margins.
func _clipped_button_text(button: Button) -> String:
	var name_label := button.get_node("Content/NameLabel") as Label
	if _text_width(name_label) > name_label.size.x:
		return name_label.text
	var details := button.get_node("Content/Details") as HBoxContainer
	var available_width := button.size.x - AttackButtons.CONTENT_MARGIN * 2
	var texts: Array[String] = []
	var width := 0.0
	var visible_parts := 0
	for child: Node in details.get_children():
		if not (child as Control).visible:
			continue
		var label := child as Label if child is Label else child.get_node("Value") as Label
		texts.append(label.text)
		width += _text_width(label) + (0.0 if child is Label else AttackButtons.ICON_SIZE + 2.0)
		visible_parts += 1
	width += details.get_theme_constant("separation") * maxi(0, visible_parts - 1)
	if width > available_width:
		return " ".join(texts)
	return ""

## Width of the text of `label` drawn with its current font and font size.
func _text_width(label: Label) -> float:
	var font := label.get_theme_font("font")
	return ceilf(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x)
