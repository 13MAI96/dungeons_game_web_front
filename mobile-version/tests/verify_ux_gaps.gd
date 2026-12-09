extends SceneTree
## Verifies the small UX gaps of DNG-53:
##   b) Explore with unspent level points asks "Spend them first?": Spend opens Progression,
##      Explore anyway starts the run, back only closes the dialog; no points, no dialog.
##   c) After fleeing, the feedback line says how to fight again and a tap on the player's own
##      cell starts that fight again.
##   d) The tutorial has Previous (not on the first page), and its card height and the Next /
##      Done button stay the same on every page (English and Spanish).
##   e) The hub shows the last-life warning when the next death would delete the save.
##   f) A wide XP value ("5000/5328") keeps the hub layout: same portrait and button rects.
##   g) A level up that clears the death penalty raises current life by the life regained.
## (a, tap-to-walk through the entrance, is in tests/verify_map_tap_to_walk.gd.)
## Run: godot --headless --path . -s res://tests/verify_ux_gaps.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const Tutorial := preload("res://scripts/tutorial.gd")
const AdSlotConfig := preload("res://scripts/ad_slot_config.gd")
const TEST_SAVE_PATH := "user://verify_ux_gaps.json"
const TEST_SETTINGS_PATH := "user://verify_ux_gaps.cfg"
## Samsung Galaxy S23 portrait screen (physical pixels), the target phone.
const S23_SCREEN := Vector2i(1080, 2340)
## Layout tolerance in logical px.
const EPSILON := 0.5
## A flee roll that always succeeds (natural 20).
const SURE_FLEE_ROLL := 20.0

func _init() -> void:
	get_root().size = S23_SCREEN
	var checks: Array[Callable] = [
		_check_unspent_points_dialog,
		_check_no_points_explores_directly,
		_check_flee_message_and_reengage,
		_check_tutorial_previous_and_fixed_height.bind("en"),
		_check_tutorial_previous_and_fixed_height.bind("es"),
		_check_hub_last_life_warning,
		_check_wide_xp_keeps_hub_layout,
		_check_level_up_refills_restored_life,
	]
	for check: Callable in checks:
		_reset_files("en")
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

## Reports `message`, frees `main` when given, and ends the run with exit code 1.
func _fail(message: String, main: Control = null) -> bool:
	push_error(message)
	if main != null:
		_free_main(main)
	TranslationServer.set_locale("en")
	_reset_files("en")
	quit(1)
	return false

## A new game on the hub, with the layout settled.
func _main_on_hub() -> Control:
	var main := _new_main()
	await process_frame  # let the scene build its UI before using it
	main._start_new_game()
	await process_frame
	await process_frame
	return main

## Spends every reserved level point on life, so Explore has nothing left to ask about.
func _spend_all_points(main: Control) -> void:
	var points := int(main.player_state.get("reserved_progression_points", 0))
	CombatRules.confirm_level_allocation(main.player_state, {"life": points})

# --- checks -----------------------------------------------------------------------------

## b) A new hero has the starting points unspent: Explore asks first. Back closes the dialog on
## the hub, Spend opens Progression, Explore anyway enters the dungeon.
func _check_unspent_points_dialog() -> bool:
	var main: Control = await _main_on_hub()
	var points: int = CombatRules.INITIAL_PROGRESSION_POINTS
	main.explore_dungeon_button.pressed.emit()
	var expected_message: String = main.tr("CONFIRM_UNSPENT_POINTS_MESSAGE").format({"points": points})
	if not main.action_confirmation.visible or main.confirmation_message.text != expected_message:
		return _fail("Explore with %d unspent points should ask first (got '%s')." % [points, main.confirmation_message.text], main)
	if main.confirmation_accept_button.text != "Spend" or main.confirmation_cancel_button.text != "Explore anyway":
		return _fail("The unspent points dialog should offer Spend / Explore anyway.", main)
	main.handle_back()
	if main.action_confirmation.visible or not main.new_game_view.visible or not main.dungeon.is_empty():
		return _fail("Back on the unspent points dialog should only close it.", main)
	main.explore_dungeon_button.pressed.emit()
	main.confirmation_accept_button.pressed.emit()
	if main.current_screen != AdSlotConfig.SCREEN_LEVEL_UP:
		return _fail("Spend should open Progression (screen %s)." % main.current_screen, main)
	main._show_new_game_view()
	main.explore_dungeon_button.pressed.emit()
	main.confirmation_cancel_button.pressed.emit()
	var exploring: bool = main.dungeon_explore_view.visible and not main.dungeon.is_empty()
	_free_main(main)
	if not exploring:
		return _fail("Explore anyway should start the expedition.")
	return true

## b) With every point spent Explore starts the run at once.
func _check_no_points_explores_directly() -> bool:
	var main: Control = await _main_on_hub()
	_spend_all_points(main)
	main.explore_dungeon_button.pressed.emit()
	var asked: bool = main.action_confirmation.visible
	var exploring: bool = main.dungeon_explore_view.visible and not main.dungeon.is_empty()
	_free_main(main)
	if asked or not exploring:
		return _fail("Explore with no unspent points should start at once (dialog %s, exploring %s)." % [asked, exploring])
	return true

## c) After a successful flee the feedback line explains how to fight again, and a tap on the
## player's own cell (the monster's) starts that fight again.
func _check_flee_message_and_reengage() -> bool:
	var main: Control = await _main_on_hub()
	_spend_all_points(main)
	main.start_dungeon_exploration()
	var monster_cell: Dictionary = {}
	for location: Dictionary in main.dungeon["locations"]:
		if DungeonGenerator.is_monster_alive(location):
			monster_cell = location
			break
	if monster_cell.is_empty():
		return _fail("Test setup: the dungeon should have a monster.", main)
	main.current_location = monster_cell
	main._show_monster_encounter(monster_cell)
	main.next_flee_roll = SURE_FLEE_ROLL
	main._flee_encounter()
	if not main.dungeon_explore_view.visible or main.explore_feedback.text != main.tr("EXPLORE_FLED_MESSAGE"):
		return _fail("After fleeing the map should say how to fight again (got '%s')." % main.explore_feedback.text, main)
	main._on_map_cell_tapped(Vector2i(int(monster_cell["column"]), int(monster_cell["row"])))
	var fighting: bool = main.monster_encounter_view.visible and main.active_monster_location == monster_cell
	_free_main(main)
	if not fighting:
		return _fail("A tap on the own cell after fleeing should start the fight again.")
	return true

## d) Previous is hidden on the first page and shown after it; it goes back one page. The card
## keeps one height and Next / Done one rect on every page in `locale`.
func _check_tutorial_previous_and_fixed_height(locale: String) -> bool:
	_reset_files(locale)
	var main: Control = await _main_on_hub()
	main._show_settings_view()
	main._open_tutorial()
	var tutorial: Tutorial = main.tutorial_overlay
	await process_frame
	await process_frame
	if tutorial.previous_button.visible:
		return _fail("%s: Previous should not show on the first page." % locale, main)
	var card_height: float = tutorial.card.size.y
	var forward_rect: Rect2 = tutorial.next_button.get_global_rect()
	for page in range(1, tutorial.page_count()):
		tutorial.next_button.pressed.emit()
		await process_frame
		await process_frame
		var forward: Button = tutorial.done_button if tutorial.done_button.visible else tutorial.next_button
		if not tutorial.previous_button.visible:
			return _fail("%s: Previous should show on page %d." % [locale, page + 1], main)
		if absf(tutorial.card.size.y - card_height) > EPSILON:
			return _fail("%s: the card height should not change (page %d: %.1f, first page %.1f)." % [locale, page + 1, tutorial.card.size.y, card_height], main)
		if not forward.get_global_rect().is_equal_approx(forward_rect):
			return _fail("%s: Next/Done should stay in place (page %d: %s, first page %s)." % [locale, page + 1, forward.get_global_rect(), forward_rect], main)
	tutorial.previous_button.pressed.emit()
	var went_back: bool = tutorial.page_index == tutorial.page_count() - 2 and tutorial.next_button.visible
	_free_main(main)
	if not went_back:
		return _fail("%s: Previous should go back one page." % locale)
	return true

## e) On the last life the hub shows the warning line before Explore; otherwise it is hidden.
func _check_hub_last_life_warning() -> bool:
	var main: Control = await _main_on_hub()
	if main.hub_last_life_warning_label.visible:
		return _fail("A healthy hero should not see the last-life warning.", main)
	main.player_state["life_sequel_active"] = true
	main.player_state["life_sequel_penalty"] = int(main.player_state["life"]) - 1  # 1 maximum life left
	main.player_state["current_life"] = 1
	main._show_new_game_view()
	var shown: bool = main.hub_last_life_warning_label.visible
	var text: String = main.hub_last_life_warning_label.text
	_free_main(main)
	if not shown or text != TranslationServer.translate("HUB_LAST_LIFE_WARNING"):
		return _fail("On the last life the hub should warn before Explore (shown %s, '%s')." % [shown, text])
	return true

## f) A wide level XP value does not change the hub layout: the portrait, the Explore button
## and the XP value column keep their rects, and the number is not clipped.
func _check_wide_xp_keeps_hub_layout() -> bool:
	var main: Control = await _main_on_hub()
	var narrow := _hub_rects(main)
	main.player_state["current_experience"] = 5000
	main.player_state["experience_next_level"] = 5328
	main._apply_player_stats()
	await process_frame
	await process_frame
	var wide := _hub_rects(main)
	var value := main.stats_column.get_node("ExperienceStatBar/Value") as Label
	var clipped := value.size.x < value.get_minimum_size().x - EPSILON
	var text: String = value.text
	_free_main(main)
	if text != "5000/5328" or clipped:
		return _fail("The XP value should read 5000/5328 unclipped (got '%s', clipped %s)." % [text, clipped])
	for key: String in narrow:
		if not (narrow[key] as Rect2).is_equal_approx(wide[key]):
			return _fail("A wide XP value should not move the hub %s (%s -> %s)." % [key, narrow[key], wide[key]])
	return true

## Hub rects that must not move when a stat value gets wider.
func _hub_rects(main: Control) -> Dictionary:
	return {
		"portrait": main.character_portrait.get_global_rect(),
		"explore button": main.explore_dungeon_button.get_global_rect(),
		"stats column": main.stats_column.get_global_rect(),
	}

## g) The level up that clears a 2 point death penalty raises current life by 2 (18/18 -> 20/20),
## and never past the restored maximum.
func _check_level_up_refills_restored_life() -> bool:
	var player := CombatRules.create_default_player()
	player["life"] = 20
	player["life_sequel_active"] = true
	player["life_sequel_penalty"] = 2
	player["current_life"] = 18
	player["current_experience"] = CombatRules.get_experience_threshold(int(player["level"]))
	CombatRules.convert_available_level_ups(player)
	var max_life := CombatRules.get_effective_max_life(player)
	if CombatRules.get_life_penalty(player) != 0 or int(player["current_life"]) != max_life:
		return _fail("A level up clearing the penalty should refill the regained life (life %d/%d)." % [player["current_life"], max_life])
	var hurt := CombatRules.create_default_player()
	hurt["life"] = 20
	hurt["life_sequel_active"] = true
	hurt["life_sequel_penalty"] = 2
	hurt["current_life"] = 10
	hurt["current_experience"] = CombatRules.get_experience_threshold(int(hurt["level"]))
	var life_before_class_growth := int(hurt["current_life"])
	CombatRules.convert_available_level_ups(hurt)
	# Class growth may add life on the same level up; only the penalty part is checked here.
	var expected := mini(life_before_class_growth + 2 + int(hurt["life"]) - 20, CombatRules.get_effective_max_life(hurt))
	if int(hurt["current_life"]) != expected:
		return _fail("A hurt hero should gain exactly the regained life (got %d, expected %d)." % [hurt["current_life"], expected])
	return true
