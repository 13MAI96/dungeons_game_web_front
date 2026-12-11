extends SceneTree
## Verifies DNG-51 (class choice) and the Level Up parts of DNG-50:
## - below the class level there is no class section; at the class level it is the first item
##   of the Level Up list, with one card per class;
## - each card describes the real effect: the Mage unlocks Arcane Spark, every card lists its
##   growth per point and its free bonus every 2 levels, read from the class data;
## - "Choose <class>" opens a confirmation ("Choose Mage?", cannot be changed) and does not choose
##   yet; Cancel keeps the player without a class; Accept chooses it;
## - after choosing, the list shows "Your class: Mage" with the "Class chosen!" feedback, a second
##   choice is refused, and the hub reads "Level 10 · Mage";
## - the same texts in Spanish (voseo);
## - after a death, the Level Up life row reads like the hub ("18/18") with the
##   "(max −2 until level up)" hint.
## Run: godot --headless --path . -s res://tests/verify_class_choice_ui.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const TEST_SAVE_PATH := "user://verify_class_choice_ui.json"
const TEST_SETTINGS_PATH := "user://verify_class_choice_ui.cfg"
const CLASS_IDS := ["mage", "knight", "thief"]

func _init() -> void:
	var checks: Array[Callable] = [
		_check_hidden_below_class_level,
		_check_options_on_top_with_descriptions,
		_check_confirmation_flow,
		_check_spanish_texts,
		_check_level_up_life_matches_hub,
	]
	for check: Callable in checks:
		var passed: bool = await check.call()
		if not passed:
			return
	_reset_files("en")
	TranslationServer.set_locale("en")
	print("verify_class_choice_ui: all checks passed")
	quit(0)

# --- helpers ----------------------------------------------------------------------------

## Clears the test save and writes settings for `locale` with the tutorial already seen.
func _reset_files(locale: String) -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale(locale, TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)

## Real main scene in `locale`, on the hub of a new game, with the player at `level`, three
## points to spend and no class.
func _new_game(level: int, locale: String = "en") -> Control:
	_reset_files(locale)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	await process_frame
	main._start_new_game()
	main.player_state["level"] = level
	main.player_state["reserved_progression_points"] = CombatRules.LEVEL_UP_POINTS
	main.player_state["pending_level_points"] = CombatRules.LEVEL_UP_POINTS
	main.player_state["selected_class"] = ""
	return main

func _free_main(main: Control) -> void:
	get_root().remove_child(main)
	main.free()

## Frees main (if given), reports the failure and ends the run with exit code 1.
func _fail(message: String, main: Control = null) -> bool:
	if main != null:
		_free_main(main)
	push_error(message)
	_reset_files("en")
	quit(1)
	return false

## Description caption of the class card `card_name` in the class section.
func _description(main: Control, card_name: String) -> String:
	return (main.class_choice_container.get_node("%s/Content/ClassDescription" % card_name) as Label).text

## Presses "Choose <class>" like a tap (its handler is deferred, so one frame is awaited).
func _press_choose(main: Control, class_id: String) -> void:
	var button := main.class_choice_container.get_node("%sClassOption/Content/%sClassButton" % [class_id.capitalize(), class_id.capitalize()]) as Button
	button.pressed.emit()
	await process_frame

## Visible life row value ("cur/max") and hint text of the Level Up rows.
func _level_up_life(main: Control) -> Dictionary:
	var result := {"value": "", "hint": ""}
	for row: Node in main.allocation_buttons_container.get_children():
		if row.is_queued_for_deletion() or not (row as Control).visible:
			continue
		var stat_bar := row.get_node_or_null("StatPreview")
		if stat_bar != null and String(stat_bar.get_meta(main.STAT_KEY_META, "")) == "life":
			result["value"] = (stat_bar.get_node("Value") as Label).text
		if row is Label:  # the life penalty hint is the only Label among the rows
			result["hint"] = (row as Label).text
	return result

# --- checks -----------------------------------------------------------------------------

func _check_hidden_below_class_level() -> bool:
	var main: Control = await _new_game(CombatRules.CLASS_CHOICE_LEVEL - 1)
	main._show_level_allocation_view()
	if main.class_choice_container.visible:
		return _fail("The class section should stay hidden below the class level.", main)
	if main.hub_level_label.text.contains("·"):
		return _fail("The hub should not show a class before one is chosen.", main)
	_free_main(main)
	return true

func _check_options_on_top_with_descriptions() -> bool:
	var main: Control = await _new_game(CombatRules.CLASS_CHOICE_LEVEL)
	main._show_level_allocation_view()
	if not main.class_choice_container.visible or main.class_choice_container.get_index() != 0:
		return _fail("At the class level the class section should be the first item of the Level Up list.", main)
	if (main.class_choice_container.get_node("ClassChoiceHeader/ClassChoiceTitle") as Label).text != "Choose Class":
		return _fail("The class section should start with the 'Choose Class' title.", main)
	for class_id: String in CLASS_IDS:
		var card_name := "%sClassOption" % class_id.capitalize()
		if main.class_choice_container.get_node_or_null(card_name) == null:
			return _fail("The class section should have a card for %s." % class_id, main)
		var text := _description(main, card_name)
		for stat_key: String in ["life", "energy", "mana", "armor", "speed", "strength"]:
			var growth := CombatRules.get_stat_growth_for_player({"selected_class": class_id}, stat_key)
			if not text.contains("%s +%d" % [main.StatHelp.get_stat_name(stat_key), growth]):
				return _fail("The %s card should list %s +%d per point (got '%s')." % [class_id, stat_key, growth, text], main)
		if not text.contains("Every 2 levels, free (next at level 12):"):
			return _fail("The %s card should state its free bonus every 2 levels (got '%s')." % [class_id, text], main)
	var mage := _description(main, "MageClassOption")
	if not mage.contains("New attack: Arcane Spark (2 damage, ignores 10 armor, costs 2 mana).") or not mage.contains("Every 2 levels, free (next at level 12): Mana +4"):
		return _fail("The Mage card should describe Arcane Spark and its +4 mana every 2 levels (got '%s')." % mage, main)
	if _description(main, "KnightClassOption").contains("New attack") or not _description(main, "KnightClassOption").contains("Every 2 levels, free (next at level 12): Life +5 · Armor +2"):
		return _fail("The Knight card should list no new attack and +5 life / +2 armor every 2 levels.", main)
	if not _description(main, "ThiefClassOption").contains("Every 2 levels, free (next at level 12): Energy +5 · Speed +1"):
		return _fail("The Thief card should list +5 energy / +1 speed every 2 levels.", main)
	_free_main(main)
	return true

func _check_confirmation_flow() -> bool:
	var main: Control = await _new_game(CombatRules.CLASS_CHOICE_LEVEL)
	main._show_level_allocation_view()
	await _press_choose(main, "mage")
	if not main.action_confirmation.visible or main.confirmation_title.text != "Choose Mage?":
		return _fail("'Choose Mage' should open the 'Choose Mage?' confirmation (title '%s')." % main.confirmation_title.text, main)
	if not main.confirmation_message.text.contains("can't be changed") or main.confirmation_accept_button.text != "Choose":
		return _fail("The class confirmation should say the class can't be changed and accept with 'Choose'.", main)
	if main._has_selected_class():
		return _fail("The class should not be chosen before confirming.", main)
	main._cancel_pending_action()
	if main._has_selected_class() or main.class_choice_container.get_node_or_null("MageClassOption") == null:
		return _fail("Cancelling should keep the player without a class and the choices shown.", main)
	await _press_choose(main, "mage")
	main._confirm_pending_action()
	if String(main.player_state.get("selected_class", "")) != "mage":
		return _fail("Accepting the confirmation should choose the Mage.", main)
	var card: Node = main.class_choice_container.get_node_or_null("ChosenClassCard")
	if card == null or (card.get_node("Content/ChosenClassTitle") as Label).text != "Your class: Mage":
		return _fail("After choosing, the class section should show 'Your class: Mage'.", main)
	var feedback := card.get_node_or_null("Content/ClassChosenFeedback") as Label
	if feedback == null or not feedback.text.begins_with("Class chosen!"):
		return _fail("Right after choosing, the 'Class chosen!' feedback should be shown.", main)
	if not (card.get_node("Content/ClassDescription") as Label).text.contains("Arcane Spark"):
		return _fail("The chosen class card should keep the class description.", main)
	if bool(CombatRules.select_player_class(main.player_state, "knight").get("selected", false)):
		return _fail("A second class choice should be refused (the confirmation says it is final).", main)
	main._show_new_game_view()
	if main.hub_level_label.text != "Level %d · Mage" % CombatRules.CLASS_CHOICE_LEVEL:
		return _fail("The hub should read 'Level 10 · Mage' (got '%s')." % main.hub_level_label.text, main)
	main._show_level_allocation_view()
	var reopened: Node = main.class_choice_container.get_node_or_null("ChosenClassCard")
	if reopened == null or reopened.get_node_or_null("Content/ClassChosenFeedback") != null:
		return _fail("Reopening Level Up should show the chosen class without the one-time feedback.", main)
	_free_main(main)
	return true

func _check_spanish_texts() -> bool:
	var main: Control = await _new_game(CombatRules.CLASS_CHOICE_LEVEL, "es")
	main._show_level_allocation_view()
	var mage := _description(main, "MageClassOption")
	if not mage.contains("Ataque nuevo: Chispa arcana") or not mage.contains("Por punto: Vida +3"):
		return _fail("The Spanish Mage card should describe Chispa arcana and the growth per point (got '%s')." % mage, main)
	await _press_choose(main, "knight")
	if main.confirmation_title.text != "¿Elegir Caballero?" or not main.confirmation_message.text.contains("no se puede cambiar"):
		return _fail("The Spanish confirmation should read '¿Elegir Caballero?' and say it can't be changed.", main)
	main._confirm_pending_action()
	main._show_new_game_view()
	if main.hub_level_label.text != "Nivel %d · Caballero" % CombatRules.CLASS_CHOICE_LEVEL:
		return _fail("The Spanish hub should read 'Nivel 10 · Caballero' (got '%s')." % main.hub_level_label.text, main)
	_free_main(main)
	TranslationServer.set_locale("en")
	return true

## DNG-50: Level Up shows life like the hub after a death ("18/18" plus the penalty hint), and
## a staged life point raises both numbers.
func _check_level_up_life_matches_hub() -> bool:
	var main: Control = await _new_game(3)
	main.player_state["life"] = 20
	main.player_state["life_sequel_penalty"] = 2
	main.player_state["current_life"] = 18
	main._show_level_allocation_view()
	var life := _level_up_life(main)
	if life["value"] != "18/18" or life["hint"] != "(max −2 until level up)":
		return _fail("Level Up should show life as '18/18' with '(max −2 until level up)' (got '%s', '%s')." % [life["value"], life["hint"]], main)
	main._stage_level_point("life")
	var growth := CombatRules.get_stat_growth_for_player(main.player_state, "life")
	life = _level_up_life(main)
	if life["value"] != "%d/%d" % [18 + growth, 18 + growth]:
		return _fail("A staged life point should raise the shown life to %d/%d (got '%s')." % [18 + growth, 18 + growth, life["value"]], main)
	_free_main(main)
	return true
