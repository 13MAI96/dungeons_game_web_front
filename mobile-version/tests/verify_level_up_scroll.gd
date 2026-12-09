extends SceneTree
## Verifies DNG-50 (scroll): a touch drag anywhere on the Level Up (Progression) list scrolls it,
## not only the thin scrollbar.
## - a drag that starts on a − / + button, on the stat guide card or on a class card scrolls the
##   list (those controls used to stop the drag with MOUSE_FILTER_STOP);
## - the drag does not stage a point, and a plain tap on + still stages one;
## - the list opens scrolled to the top, where the class section is.
## Godot's ScrollContainer only drag-scrolls on a touchscreen: the test turns on
## Input.emulate_touch_from_mouse (headless has no touchscreen) and sends the mouse press /
## motion / release events that a phone produces from a touch (emulate_mouse_from_touch).
## Run: godot --headless --path . -s res://tests/verify_level_up_scroll.gd

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const TEST_SAVE_PATH := "user://verify_level_up_scroll.json"
const TEST_SETTINGS_PATH := "user://verify_level_up_scroll.cfg"
## Logical pixels moved by each motion event of a drag, and the number of motion events.
const DRAG_STEP := 20.0
const DRAG_STEPS := 10

var main: Control

func _init() -> void:
	Input.emulate_touch_from_mouse = true
	_reset_files()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	await process_frame
	main._start_new_game()
	# Class level without a class: the list holds the class cards, the rows and the stat guide.
	main.player_state["level"] = CombatRules.CLASS_CHOICE_LEVEL
	main.player_state["reserved_progression_points"] = CombatRules.LEVEL_UP_POINTS
	main.player_state["pending_level_points"] = CombatRules.LEVEL_UP_POINTS
	main.player_state["selected_class"] = ""
	var checks: Array[Callable] = [
		_check_opens_at_top,
		_check_drag_on_plus_button_scrolls,
		_check_drag_on_guide_card_scrolls,
		_check_drag_on_class_card_scrolls,
		_check_tap_still_stages_point,
	]
	for check: Callable in checks:
		main._show_level_allocation_view()
		await _settle_layout()
		var passed: bool = await check.call()
		if not passed:
			return
	_finish()
	print("verify_level_up_scroll: all checks passed")
	quit(0)

# --- helpers ----------------------------------------------------------------------------

## Clears the test save and writes English settings with the tutorial already seen.
func _reset_files() -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale("en", TEST_SETTINGS_PATH)
	SettingsStore.save_tutorial_seen(true, TEST_SETTINGS_PATH)

## Frees the scene, deletes the test files and restores the input emulation flag.
func _finish() -> void:
	if is_instance_valid(main):
		get_root().remove_child(main)
		main.free()
	_reset_files()
	Input.emulate_touch_from_mouse = false

## Reports the failure and ends the run with exit code 1.
func _fail(message: String) -> bool:
	push_error(message)
	_finish()
	quit(1)
	return false

## Two frames, so containers finish their layout.
func _settle_layout() -> void:
	await process_frame
	await process_frame

## Waits for the screen-change input cooldown (DNG-9) so the gesture is not swallowed.
func _wait_input_cooldown() -> void:
	while main.is_input_cooldown_active():
		await process_frame

## Sends a left-button mouse event at `position` (viewport logical coordinates).
func _push_button(position: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = position
	event.global_position = position
	get_root().push_input(event, true)

## Drags from `start` by `step` per motion (press, DRAG_STEPS motions, release), one frame per
## motion. A negative y pushes the list up (scrolls down), a positive y pulls it down.
func _drag(start: Vector2, step: Vector2) -> void:
	await _wait_input_cooldown()
	_push_button(start, true)
	var position := start
	for index: int in DRAG_STEPS:
		position += step
		var motion := InputEventMouseMotion.new()
		motion.position = position
		motion.global_position = position
		motion.relative = step
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_root().push_input(motion, true)
		await process_frame
	_push_button(position, false)
	await _settle_layout()

## Centre of `control` in viewport coordinates.
func _center(control: Control) -> Vector2:
	return control.get_global_rect().get_center()

## The Life row's + button on the Level Up screen. A rebuilt row added while the old one still
## waits to be freed gets an automatic name, so rows are matched by their stat bar's stat key
## (the STAT_KEY_META meta) among the visible ones.
func _life_plus_button() -> Button:
	for row: Node in main.allocation_buttons_container.get_children():
		if not row is HBoxContainer or not (row as Control).visible:
			continue
		var stat_bar := row.get_node_or_null("StatPreview")
		if stat_bar != null and String(stat_bar.get_meta(main.STAT_KEY_META, "")) == "life":
			return row.get_node("PlusButton") as Button
	return null

## Scrolls the list so `control` starts at its top edge (or as close as the list allows).
func _scroll_to(control: Control) -> void:
	var panel := main.allocation_scroll.get_child(0) as Control
	main.allocation_scroll.scroll_vertical = int(control.get_global_rect().position.y - panel.get_global_rect().position.y)
	await _settle_layout()

## Scrolls `control` to the top of the list, drags starting inside it and fails unless the
## list scrolled (down, or up when it already sits at the end) and no point was staged.
## `what` names the control in the messages.
func _expect_drag_scrolls(control: Control, what: String) -> bool:
	var scroll: ScrollContainer = main.allocation_scroll
	await _scroll_to(control)
	var rect := control.get_global_rect()
	var start := Vector2(rect.get_center().x, rect.position.y + minf(rect.size.y / 2.0, 30.0))
	if not scroll.get_global_rect().has_point(start):
		return _fail("%s should be visible in the list before the drag." % what)
	var bar := scroll.get_v_scroll_bar()
	var at_end := scroll.scroll_vertical >= int(bar.max_value - bar.page) - 1
	var before := scroll.scroll_vertical
	await _drag(start, Vector2(0, DRAG_STEP if at_end else -DRAG_STEP))
	if scroll.scroll_vertical == before:
		return _fail("A drag starting on %s should scroll the Level Up list (scroll_vertical stayed %d)." % [what, before])
	if main._get_staged_points() != 0:
		return _fail("A drag starting on %s should not stage a point." % what)
	return true

# --- checks -----------------------------------------------------------------------------

## The list is taller than the screen and opens at the top (class section first).
func _check_opens_at_top() -> bool:
	var scroll: ScrollContainer = main.allocation_scroll
	var bar := scroll.get_v_scroll_bar()
	if bar.max_value <= bar.page:
		return _fail("The Level Up list should be taller than the screen in this test (max %s, page %s)." % [bar.max_value, bar.page])
	if scroll.scroll_vertical != 0:
		return _fail("The Level Up list should open scrolled to the top.")
	if main.class_choice_container.get_index() != 0:
		return _fail("The class section should be the first item of the Level Up list.")
	return true

func _check_drag_on_plus_button_scrolls() -> bool:
	return await _expect_drag_scrolls(_life_plus_button(), "the Life + button")

func _check_drag_on_guide_card_scrolls() -> bool:
	return await _expect_drag_scrolls(main.allocation_stat_guide.get_parent() as Control, "the stat guide card")

func _check_drag_on_class_card_scrolls() -> bool:
	return await _expect_drag_scrolls(main.class_choice_container.get_node("KnightClassOption") as Control, "the Knight class card")

## A tap (press and release in place) on + still stages a point.
func _check_tap_still_stages_point() -> bool:
	var plus := _life_plus_button()
	await _scroll_to(plus)
	await _wait_input_cooldown()
	_push_button(_center(plus), true)
	_push_button(_center(plus), false)
	await _settle_layout()
	if int(main.staged_allocation.get("life", 0)) != 1:
		return _fail("Tapping + on Level Up should still stage a point.")
	return true
