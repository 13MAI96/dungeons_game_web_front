extends ColorRect
## Reusable stat help popup (DNG-7).
##
## One instance lives on the root `Main` node. Any stat bar (hub, exploration HUD, Level Up,
## fight panel) is wired to it with `attach(row, stat_key)`: tapping the bar shows the stat's
## name and a short description, and a tap anywhere closes it. The texts are also exposed as
## static helpers (`get_stat_name`, `get_stat_description`) so other screens, such as the
## Level Up stat guide, show exactly the same wording.
##
## Help context (DNG-58): a bar may pass a context dictionary to `attach()` when the same stat
## means something else on it. A monster's bar (HELP_CONTEXT_MONSTER) leaves out the sentences
## that only apply to the player, such as the armour energy refund; the player's armour bar in a
## fight names the class passive bonus it already counts (HELP_CONTEXT_FIGHT_ARMOR_BONUS).

const UiTheme := preload("res://scripts/ui_theme.gd")
const CombatRules := preload("res://scripts/combat_rules.gd")
const TextWrap := preload("res://scripts/text_wrap.gd")
const LocalizedNames := preload("res://scripts/localized_names.gd")

## Translation keys for each stat: display name and short description.
const STAT_TEXT_KEYS := {
	"life": {"name": "STAT_LIFE", "description": "STAT_LIFE_HELP"},
	"energy": {"name": "STAT_ENERGY", "description": "STAT_ENERGY_HELP"},
	"mana": {"name": "STAT_MANA", "description": "STAT_MANA_HELP"},
	"armor": {"name": "STAT_ARMOR", "description": "STAT_ARMOR_HELP"},
	"strength": {"name": "STAT_STRENGTH", "description": "STAT_STRENGTH_HELP"},
	"speed": {"name": "STAT_SPEED", "description": "STAT_SPEED_HELP"},
	"reputation": {"name": "STAT_REPUTATION", "description": "STAT_REPUTATION_HELP"},
	"experience": {"name": "STAT_EXPERIENCE", "description": "STAT_EXPERIENCE_HELP"},
	"dungeon_experience": {"name": "STAT_DUNGEON_EXPERIENCE", "description": "STAT_DUNGEON_EXPERIENCE_HELP"},
}
## Help topics that are not stat bars but share this popup: translation keys and the icon.
## "monsters_left" is the exploration HUD counter (DNG-34): it explains how a dungeon ends.
const TOPIC_TEXT_KEYS := {
	"monsters_left": {"name": "HUD_MONSTERS_LEFT_HELP_TITLE", "description": "HUD_MONSTERS_LEFT_HELP", "icon": "res://assets/icons/monster.svg"},
}
const CLOSE_HINT_KEY := "STAT_HELP_CLOSE_HINT"
## Help context field (bool): the bar shows a monster's stat, so player-only sentences are left
## out (DNG-58).
const HELP_CONTEXT_MONSTER := "monster"
## Help context fields of the player's armour bar in a fight (DNG-58): the armour a class passive
## adds in fights (Shield Wall) and that passive's data name. The bar value already includes it.
const HELP_CONTEXT_FIGHT_ARMOR_BONUS := "fight_armor_bonus"
const HELP_CONTEXT_FIGHT_ARMOR_BONUS_NAME := "fight_armor_bonus_name"
## Armor help sentences added after STAT_ARMOR_HELP (DNG-58): the energy refund (player's armour
## only, DNG-37) and the fight bonus of a class passive (player's armour bar in a fight only).
const ARMOR_REFUND_HELP_KEY := "STAT_ARMOR_REFUND_HELP"
const ARMOR_FIGHT_BONUS_HELP_KEY := "STAT_ARMOR_FIGHT_BONUS_HELP"
## A press and release further apart than this (logical px) is a drag/scroll, not a tap.
const TAP_SLOP := 16.0
## Meta key used on a wired stat bar to remember where the current press started.
const PRESS_POSITION_META := &"stat_help_press_position"

## Stat currently shown, or "" when the popup is closed (read by tests).
var shown_stat_key: String = ""
var icon: TextureRect
var name_label: Label
var description_label: Label
var close_hint_label: Label

func _init() -> void:
	name = "StatHelpPopup"
	color = Color(UiTheme.SCRIM, 0.7)
	visible = false
	# The scrim takes every tap: one tap anywhere closes the popup and never reaches the screen.
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_card()

## Localized display name of a stat (for example "Life" / "Vida").
static func get_stat_name(stat_key: String) -> String:
	var keys := _get_text_keys(stat_key)
	return TranslationServer.translate(String(keys.get("name", stat_key)))

## Localized short description of a stat, with the real rule numbers from CombatRules filled in.
## `help_context` tells whose bar it is (see the header); the default is the player's own stat.
static func get_stat_description(stat_key: String, help_context: Dictionary = {}) -> String:
	var keys := _get_text_keys(stat_key)
	if keys.is_empty():
		return ""
	var text := TranslationServer.translate(String(keys["description"]))
	var arguments := _get_description_arguments(stat_key)
	text = text % arguments if not arguments.is_empty() else text
	if stat_key == "armor":
		text += _get_armor_extra_sentences(help_context)
	return text

## Sentences appended to the Armor help (DNG-58), each with a leading space: the energy refund for
## the player's armour (not a monster's: the refund is the player's), then the class passive bonus
## when the bar is the player's armour in a fight and counts one ("Shield Wall adds +2 armor in
## fights; this bar already counts it.").
static func _get_armor_extra_sentences(help_context: Dictionary) -> String:
	if bool(help_context.get(HELP_CONTEXT_MONSTER, false)):
		return ""
	var sentences := " " + TranslationServer.translate(ARMOR_REFUND_HELP_KEY) % [
		str(CombatRules.ARMOR_BLOCK_ENERGY_REFUND), str(CombatRules.ARMOR_BLOCK_REFUNDS_PER_FIGHT)]
	var fight_bonus := int(help_context.get(HELP_CONTEXT_FIGHT_ARMOR_BONUS, 0))
	if fight_bonus > 0:
		sentences += " " + TranslationServer.translate(ARMOR_FIGHT_BONUS_HELP_KEY).format({
			"ability": LocalizedNames.ability(String(help_context.get(HELP_CONTEXT_FIGHT_ARMOR_BONUS_NAME, ""))),
			"amount": fight_bonus,
		})
	return sentences

## Translation keys of a stat or of a help topic (TOPIC_TEXT_KEYS); {} when unknown.
static func _get_text_keys(stat_key: String) -> Dictionary:
	if STAT_TEXT_KEYS.has(stat_key):
		return STAT_TEXT_KEYS[stat_key]
	return TOPIC_TEXT_KEYS.get(stat_key, {})

## Values substituted into each description, so the help never drifts from the rules.
static func _get_description_arguments(stat_key: String) -> Array:
	match stat_key:
		"life":
			return [str(CombatRules.DEATH_MAX_LIFE_PENALTY_PERCENT)]
		"energy":
			return [str(CombatRules.ENERGY_MOVE_COST), str(CombatRules.ENERGY_ATTACK_COST)]
		"mana":
			return [str(CombatRules.REST_MANA_COST)]
		"strength":
			return [str(CombatRules.STRENGTH_DAMAGE_BASELINE)]
		"experience":
			return [str(CombatRules.LEVEL_UP_POINTS)]
		"monsters_left":
			# Level XP bonus per monster when the dungeon is completed (DNG-52).
			return [str(CombatRules.DUNGEON_COMPLETION_XP_PER_MONSTER)]
	return []

## Makes `target` (a stat bar row) open this popup for `stat_key` when tapped; `icon_color` tints
## the popup icon like the bar, `help_context` says whose bar it is (see the header). Children stop
## intercepting input so a tap on the icon, label or bar all count.
func attach(target: Control, stat_key: String, icon_color: Color = UiTheme.TEXT, help_context: Dictionary = {}) -> void:
	# PASS keeps scroll containers (Level Up screen) able to scroll when the drag starts on a bar.
	target.mouse_filter = Control.MOUSE_FILTER_PASS
	_ignore_input_recursive(target)
	target.gui_input.connect(Callable(self, "_on_target_gui_input").bind(target, stat_key, icon_color, help_context))

## Shows the popup with the stat's (or help topic's) icon (tinted `icon_color`), name and
## description for `help_context` (see the header).
func show_stat(stat_key: String, icon_color: Color = UiTheme.TEXT, help_context: Dictionary = {}) -> void:
	if _get_text_keys(stat_key).is_empty():
		return
	shown_stat_key = stat_key
	icon.texture = _load_stat_icon(stat_key)
	icon.modulate = icon_color
	name_label.text = get_stat_name(stat_key)
	# No single word alone on the last line (DNG-57), also after a resize.
	TextWrap.set_label_text(description_label, get_stat_description(stat_key, help_context))
	close_hint_label.text = tr(CLOSE_HINT_KEY)
	visible = true

## Hides the popup (tap anywhere, Android back, or a screen change).
func close() -> void:
	visible = false
	shown_stat_key = ""

## True while the popup is showing.
func is_open() -> bool:
	return visible

## A tap anywhere on the popup closes it. Closing on press (not release) means the matching
## release is captured by this popup and cannot trigger a button underneath.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		close()
		accept_event()

## Opens the popup on a tap (press and release close together) over a wired stat bar.
func _on_target_gui_input(event: InputEvent, target: Control, stat_key: String, icon_color: Color, help_context: Dictionary) -> void:
	if not event is InputEventMouseButton:
		return
	var button_event := event as InputEventMouseButton
	if button_event.button_index != MOUSE_BUTTON_LEFT:
		return
	if button_event.pressed:
		target.set_meta(PRESS_POSITION_META, button_event.position)
		return
	if not target.has_meta(PRESS_POSITION_META):
		return
	var press_position: Vector2 = target.get_meta(PRESS_POSITION_META)
	target.remove_meta(PRESS_POSITION_META)
	if press_position.distance_to(button_event.position) <= TAP_SLOP:
		show_stat(stat_key, icon_color, help_context)

## Centred dialog card: icon and name on one row, the description, then a "tap to close" hint.
func _build_card() -> void:
	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_%s" % side, UiTheme.SCREEN_GUTTER)
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_%s" % side, 24)
	add_child(margin)
	var card := PanelContainer.new()
	card.name = "Card"
	card.theme_type_variation = &"DialogPanel"
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	margin.add_child(card)
	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 12)
	card.add_child(content)

	var header := HBoxContainer.new()
	header.name = "Header"
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_theme_constant_override("separation", 10)
	content.add_child(header)
	icon = TextureRect.new()
	icon.name = "Icon"
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(32, 32)
	header.add_child(icon)
	name_label = Label.new()
	name_label.name = "StatName"
	name_label.theme_type_variation = &"HeaderLabel"
	header.add_child(name_label)

	description_label = Label.new()
	description_label.name = "Description"
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.custom_minimum_size = Vector2(200, 0)
	content.add_child(description_label)

	close_hint_label = Label.new()
	close_hint_label.name = "CloseHint"
	close_hint_label.theme_type_variation = &"CaptionLabel"
	close_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(close_hint_label)
	# Only the scrim handles input; the card is purely visual.
	_ignore_input_recursive(self)

## Sets every descendant of `node` to ignore mouse input, so the parent receives the taps.
func _ignore_input_recursive(node: Node) -> void:
	for child: Node in node.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ignore_input_recursive(child)

## Icon of a stat (every stat key has a matching SVG in assets/icons) or of a help topic.
func _load_stat_icon(stat_key: String) -> Texture2D:
	if TOPIC_TEXT_KEYS.has(stat_key):
		return load(String(TOPIC_TEXT_KEYS[stat_key]["icon"])) as Texture2D
	return load("res://assets/icons/%s.svg" % stat_key) as Texture2D

