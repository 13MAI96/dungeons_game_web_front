extends VBoxContainer
## Attack choice of the monster encounter (DNG-25): one button per unlocked attack, above Flee.
##
## Each button shows the attack name and, under it, its damage and costs as icon + number pairs
## (the damage, energy and mana icons of the stat bars) plus an accuracy note when the attack has
## one ("-25% dodge") and an armour-piercing note when it has one ("-10 armor", DNG-39). While
## the attack cannot be paid the button is disabled and the cost line is replaced by the reason
## ("Needs 2 mana"), like the Rest button (DNG-36).
##
## Layout: two buttons per row; a single attack (or the last one of an odd count) fills its row,
## so with only Strike unlocked the screen keeps one wide Fight button. Every button has the fixed
## height BUTTON_HEIGHT and the reason takes the place of the cost line, so the encounter never
## changes size between rounds. The number of buttons only changes when the set of unlocked
## attacks does (level up or class choice), which happens outside fights.
##
## The owner passes one option dictionary per attack to set_options() and listens to
## attack_pressed. Option keys: "id", "name" (display name), "damage", "energy_cost",
## "mana_cost", "accuracy_text" ("" for none), "piercing_text" ("" for none), "reason" ("" when
## usable) and "disabled".

const UiTheme := preload("res://scripts/ui_theme.gd")

## Emitted with the attack id when an enabled attack button is pressed.
signal attack_pressed(attack_id: String)

## Height of every attack button: a name line and a cost line, at least UiTheme.BUTTON_HEIGHT.
const BUTTON_HEIGHT := UiTheme.PRIMARY_HEIGHT
## Attack buttons per row.
const COLUMNS := 2
## Space between rows and between the buttons of a row.
const SEPARATION := 8
## Font size of the attack name (the PrimaryButton bold font).
const NAME_FONT_SIZE := UiTheme.FONT_BUTTON
## Font size of the damage and cost numbers and of the accuracy note.
const DETAIL_FONT_SIZE := 13
## Smallest font the cost line may shrink to when it is wider than its button (DNG-48).
const DETAIL_MIN_FONT_SIZE := 10
## Space between the parts of the cost line, and the tighter space used before shrinking the font.
const DETAIL_SEPARATION := 8
const DETAIL_TIGHT_SEPARATION := 4
## Font size of the reason shown while the attack cannot be paid (same as the Rest reason).
const REASON_FONT_SIZE := UiTheme.FONT_STAT
## Side of the damage, energy and mana icons on the cost line.
const ICON_SIZE := 14
## Space between the content and the button border.
const CONTENT_MARGIN := 6
## Icons of the cost line, by value key (the same art as the stat bars).
const ICON_PATHS := {
	"damage": "res://assets/icons/damage.svg",
	"energy": "res://assets/icons/energy.svg",
	"mana": "res://assets/icons/mana.svg",
}

## Attack buttons in display order (index 0 is the encounter's original Fight button).
var buttons: Array[Button] = []
## Attack id of each button, same order as `buttons`.
var attack_ids: Array[String] = []

func _init() -> void:
	name = "AttackButtons"
	add_theme_constant_override("separation", SEPARATION)
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Takes the scene's Fight button as the first attack button, so code and tests that use
## `fight_button` keep working: it becomes the button of the first unlocked attack (Strike).
func adopt_first_button(button: Button) -> void:
	if button.get_parent() != null:
		button.get_parent().remove_child(button)
	_prepare_button(button)
	buttons.append(button)
	attack_ids.append("")
	_layout_rows()

## Shows one button per option (see the class comment for the keys), creating or removing
## buttons only when the number of attacks changed.
func set_options(options: Array[Dictionary]) -> void:
	var count := maxi(1, options.size())
	if count != buttons.size():
		while buttons.size() < count:
			var button := Button.new()
			_prepare_button(button)
			buttons.append(button)
			attack_ids.append("")
		while buttons.size() > count:
			var surplus: Button = buttons.pop_back()
			attack_ids.pop_back()
			surplus.get_parent().remove_child(surplus)
			surplus.queue_free()
		_layout_rows()
	for index in options.size():
		attack_ids[index] = String(options[index].get("id", ""))
		_apply_option(buttons[index], options[index])

## The button of `attack_id`, or null when that attack has no button.
func get_button(attack_id: String) -> Button:
	var index := attack_ids.find(attack_id)
	return buttons[index] if index >= 0 else null

## Reason shown on the button of `attack_id` ("" when the attack can be used or has no button).
func get_reason(attack_id: String) -> String:
	var button := get_button(attack_id)
	if button == null:
		return ""
	var reason_label := button.get_node("Content/ReasonLabel") as Label
	return reason_label.text if reason_label.visible else ""

## Texts of the cost line of `attack_id` in display order (e.g. ["3", "1"] for damage and energy,
## then mana and the accuracy note when shown); [] when the attack has no button.
func get_detail_texts(attack_id: String) -> Array[String]:
	var texts: Array[String] = []
	var button := get_button(attack_id)
	if button == null:
		return texts
	for child: Node in button.get_node("Content/Details").get_children():
		if not (child as Control).visible:
			continue
		var label := child as Label if child is Label else child.get_node("Value") as Label
		texts.append(label.text)
	return texts

## Gives a button the attack look: no own text, a fixed height, and the name / cost line /
## reason labels inside it. The labels ignore the mouse so a tap anywhere presses the button.
func _prepare_button(button: Button) -> void:
	button.text = ""
	button.theme_type_variation = &"PrimaryButton"
	button.custom_minimum_size = Vector2(0, BUTTON_HEIGHT)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.clip_contents = true
	var index := buttons.size()
	button.pressed.connect(func() -> void: _on_button_pressed(index))
	button.resized.connect(func() -> void: _fit_details(button))

	var content := VBoxContainer.new()
	content.name = "Content"
	content.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.offset_left = CONTENT_MARGIN
	content.offset_right = -CONTENT_MARGIN
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 1)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(content)

	var name_label := _create_line_label("NameLabel", NAME_FONT_SIZE)
	content.add_child(name_label)

	var details := HBoxContainer.new()
	details.name = "Details"
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.add_theme_constant_override("separation", DETAIL_SEPARATION)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for value_key: String in ICON_PATHS:
		details.add_child(_create_icon_value(value_key))
	var accuracy_label := _create_line_label("AccuracyLabel", DETAIL_FONT_SIZE)
	_size_to_text(accuracy_label)
	details.add_child(accuracy_label)
	# Armour-piercing note of Heavy Attack and Arcane Spark ("-10 armor"), after the accuracy note.
	var piercing_label := _create_line_label("PiercingLabel", DETAIL_FONT_SIZE)
	_size_to_text(piercing_label)
	details.add_child(piercing_label)
	content.add_child(details)

	var reason_label := _create_line_label("ReasonLabel", REASON_FONT_SIZE)
	reason_label.custom_minimum_size = Vector2(0, ICON_SIZE)
	reason_label.visible = false
	content.add_child(reason_label)

## One-line centred label that ends in an ellipsis instead of wrapping (fixed button height).
func _create_line_label(node_name: String, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

## Makes a cost-line label as wide as its text: a label that may end in an ellipsis has almost
## no minimum width, so inside the centred row it would collapse and hide the numbers.
func _size_to_text(label: Label) -> void:
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	label.clip_text = false

## Icon + number pair of the cost line, named after `value_key` ("damage", "energy", "mana").
func _create_icon_value(value_key: String) -> HBoxContainer:
	var pair := HBoxContainer.new()
	pair.name = value_key.capitalize()
	pair.add_theme_constant_override("separation", 2)
	pair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = load(String(ICON_PATHS[value_key]))
	icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pair.add_child(icon)
	var value := _create_line_label("Value", DETAIL_FONT_SIZE)
	_size_to_text(value)
	pair.add_child(value)
	return pair

## Puts the buttons in rows of COLUMNS, in order; a row with fewer buttons is filled by them.
func _layout_rows() -> void:
	for row: Node in get_children():
		for button: Node in row.get_children():
			row.remove_child(button)
		remove_child(row)
		row.queue_free()
	var row: HBoxContainer = null
	for index in buttons.size():
		if index % COLUMNS == 0:
			row = HBoxContainer.new()
			row.name = "Row%d" % (index / COLUMNS)
			row.add_theme_constant_override("separation", SEPARATION)
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(row)
		row.add_child(buttons[index])

## Writes one option into its button: name, cost line or reason, disabled state and colours.
func _apply_option(button: Button, option: Dictionary) -> void:
	var content := button.get_node("Content")
	var reason := String(option.get("reason", ""))
	button.disabled = bool(option.get("disabled", false)) or reason != ""
	(content.get_node("NameLabel") as Label).text = String(option.get("name", ""))
	var details := content.get_node("Details") as HBoxContainer
	(details.get_node("Damage/Value") as Label).text = str(int(option.get("damage", 0)))
	(details.get_node("Energy/Value") as Label).text = str(int(option.get("energy_cost", 0)))
	(details.get_node("Mana/Value") as Label).text = str(int(option.get("mana_cost", 0)))
	details.get_node("Mana").visible = int(option.get("mana_cost", 0)) > 0
	var accuracy_label := details.get_node("AccuracyLabel") as Label
	accuracy_label.text = String(option.get("accuracy_text", ""))
	accuracy_label.visible = accuracy_label.text != ""
	var piercing_label := details.get_node("PiercingLabel") as Label
	piercing_label.text = String(option.get("piercing_text", ""))
	piercing_label.visible = piercing_label.text != ""
	var reason_label := content.get_node("ReasonLabel") as Label
	reason_label.text = reason
	reason_label.visible = reason != ""
	details.visible = reason == ""
	_fit_details(button)
	_apply_colors(button)

## Makes the cost line fit inside `button` (DNG-48): a long line such as Arcane Spark's
## damage, energy, mana and "−10 armadura" is wider than a half-width button on a phone and was
## cut at the button edge. The parts first move closer together, then the font shrinks one step
## at a time down to DETAIL_MIN_FONT_SIZE. The width is measured from the texts (see
## _measure_details_width()) because a label's minimum size only follows a new font size later.
## Runs again whenever the button is resized.
func _fit_details(button: Button) -> void:
	var available_width := button.size.x - CONTENT_MARGIN * 2
	if available_width <= 0.0:
		return  # Not laid out yet; the resized signal calls this again.
	var details := button.get_node("Content/Details") as HBoxContainer
	var separation := DETAIL_SEPARATION
	var font_size := DETAIL_FONT_SIZE
	if _measure_details_width(details, font_size, separation) > available_width:
		separation = DETAIL_TIGHT_SEPARATION
	while font_size > DETAIL_MIN_FONT_SIZE and _measure_details_width(details, font_size, separation) > available_width:
		font_size -= 1
	details.add_theme_constant_override("separation", separation)
	_set_detail_font_size(details, font_size)

## Width the visible parts of the cost line `details` take with `font_size` and `separation`
## between them: each icon + number pair and each note, measured with the label font.
func _measure_details_width(details: HBoxContainer, font_size: int, separation: int) -> float:
	var width := 0.0
	var visible_parts := 0
	for child: Node in details.get_children():
		if not (child as Control).visible:
			continue
		var label := child as Label if child is Label else child.get_node("Value") as Label
		var font := label.get_theme_font("font")
		width += ceilf(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
		if not child is Label:
			width += ICON_SIZE + (child as HBoxContainer).get_theme_constant("separation")
		visible_parts += 1
	return width + separation * maxi(0, visible_parts - 1)

## Sets the font size of every text on the cost line `details` (numbers and notes).
func _set_detail_font_size(details: HBoxContainer, font_size: int) -> void:
	for child: Node in details.get_children():
		var label := child as Label if child is Label else child.get_node("Value") as Label
		label.add_theme_font_size_override("font_size", font_size)

## Colours the labels and icons like the button's own text in its current state (dark on the
## gold button, muted when disabled); the reason uses the caption colour of the Rest reason.
func _apply_colors(button: Button) -> void:
	if not button.is_inside_tree():
		return
	var color := button.get_theme_color("font_disabled_color" if button.disabled else "font_color")
	var content := button.get_node("Content")
	var name_label := content.get_node("NameLabel") as Label
	name_label.add_theme_font_override("font", button.get_theme_font("font"))
	name_label.add_theme_color_override("font_color", color)
	for child: Node in content.get_node("Details").get_children():
		if child is Label:
			(child as Label).add_theme_color_override("font_color", color)
			continue
		(child.get_node("Icon") as TextureRect).self_modulate = color
		(child.get_node("Value") as Label).add_theme_color_override("font_color", color)
	(content.get_node("ReasonLabel") as Label).add_theme_color_override("font_color", UiTheme.TEXT_MUTED)

## Emits attack_pressed for the attack shown on the button at `index`.
func _on_button_pressed(index: int) -> void:
	if index < attack_ids.size() and attack_ids[index] != "":
		attack_pressed.emit(attack_ids[index])
