extends VBoxContainer
## Fight log shown in the monster encounter, above the Fight and Flee buttons (DNG-13).
##
## Keeps the last MAX_ENTRIES attacks of the current encounter as short plain-language lines
## with numbers ("Your Strike: 3 damage to Kobold"). Each line starts with a coloured outcome tag
## ("Hit", "Critical!", "Dodged", "Blocked").
##
## Order: oldest at the top, newest at the bottom (chronological, like a chat). A round reads
## top-down in the order it happened (your attack, then the monster's reply), and the newest
## line is the one next to the Fight button the player just pressed. Older lines are dimmed.
##
## Entries are the dictionaries built by CombatFeedback (outcome, target, source, damage, text).
## The owner calls clear_entries() when a new encounter starts.
##
## Who attacked (DNG-49): every sentence names its attacker first ("Your Strike: ..." against
## "Kobold's Bite: ..."), and the sentence colour tells the two sides apart at a glance: the
## player's attacks use the normal text colour, the monster's attacks a warm red tint.
##
## Fixed height (DNG-36), full sentences (DNG-49): the log always reserves LOG_HEIGHT, so the
## encounter layout above never moves as the log fills. A sentence too long for one line wraps
## to a second line instead of being cut with an ellipsis (Spanish lines such as "Tu Golpe:
## rebotó en la armadura de Araña gigante" are longer than their English versions). When the
## wrapped entries no longer fit in LOG_HEIGHT, the oldest ones are hidden: the newest entry is
## always shown in full.
##
## No orphan words (DNG-55): when a sentence would wrap only its last word onto the second line
## ("Your Strike: Rat dodged / it"), _fit_rows() breaks it before the last two words instead
## ("... Rat / dodged it"), with TextWrap.avoid_orphan_word() at the real text width.

const UiTheme := preload("res://scripts/ui_theme.gd")
const CombatFeedback := preload("res://scripts/combat_feedback.gd")
const TextWrap := preload("res://scripts/text_wrap.gd")
## Row metadata key holding the entry's sentence as written, before any orphan-word line break.
const SENTENCE_META := &"sentence"

## How many attacks the log keeps. Two rounds of "player attack + monster reply".
const MAX_ENTRIES := 4
## Height of one text line: the line height of FONT_SIZE. An entry is one or two lines tall.
const ROW_HEIGHT := 20
## Most lines one entry may wrap to. Two lines fit every sentence of the game on the narrowest
## target phone; the label also stops at this many lines, so an entry can never grow taller.
const MAX_LINES_PER_ENTRY := 2
## Text lines the log reserves: room for every entry on one line plus one wrapped entry. When
## more entries wrap, the oldest are hidden (the newest always shows in full). One spare line
## instead of two keeps the fight screen inside the phone with the penalty hint, four attacks
## and a long monster name (DNG-48 + DNG-49).
const LOG_LINES := MAX_ENTRIES + 1
## Space between entries.
const ROW_SEPARATION := 0
## Fixed height of the whole log, empty or full.
const LOG_HEIGHT := ROW_HEIGHT * LOG_LINES
const FONT_SIZE := 14
const TAG_FONT_SIZE := 13
## Space between the outcome tag and the sentence.
const TAG_SEPARATION := 6
## Opacity of every entry except the newest one.
const OLDER_ENTRY_ALPHA := 0.6

## Tag colours: damage to the monster is good news (gold), damage to the player is bad news
## (red), and an attack that did no damage is neutral (blue-grey).
const COLOR_DAMAGE_TO_MONSTER := UiTheme.ACCENT_BRIGHT
const COLOR_DAMAGE_TO_PLAYER := Color("ff8a70")
const COLOR_NO_DAMAGE := Color("9fc3d6")
## Sentence colours by attacker (DNG-49): the player's own actions in the normal text colour,
## the monster's attacks in a warm red tint, so the two sides read apart even with no damage.
const COLOR_PLAYER_SENTENCE := UiTheme.TEXT
const COLOR_MONSTER_SENTENCE := Color("f6b8a6")

## Entries currently kept, oldest first (read by tests).
var entries: Array[Dictionary] = []

func _init() -> void:
	name = "FightLog"
	add_theme_constant_override("separation", ROW_SEPARATION)
	custom_minimum_size = Vector2(0, LOG_HEIGHT)
	# Never taller than LOG_HEIGHT: the parent box gives it exactly its minimum height, and
	# _fit_rows() keeps the visible rows inside it.
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Re-fits the rows when the log width changes (another phone size or orientation): a narrower
## log can wrap more sentences.
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit_rows()

## Appends entries (oldest first) and drops the oldest ones beyond MAX_ENTRIES.
func add_entries(new_entries: Array[Dictionary]) -> void:
	for entry: Dictionary in new_entries:
		entries.append(entry)
	while entries.size() > MAX_ENTRIES:
		entries.pop_front()
	_render()

## Empties the log (a new encounter starts).
func clear_entries() -> void:
	entries.clear()
	_render()

## Sentences of the kept entries, oldest first (used by tests and for debugging).
func get_entry_texts() -> Array[String]:
	var texts: Array[String] = []
	for entry: Dictionary in entries:
		texts.append(String(entry.get("text", "")))
	return texts

## Colour of an entry's outcome tag (see the COLOR_* constants).
static func tag_color(entry: Dictionary) -> Color:
	if int(entry.get("damage", 0)) <= 0:
		return COLOR_NO_DAMAGE
	if String(entry.get("target", "")) == CombatFeedback.TARGET_PLAYER:
		return COLOR_DAMAGE_TO_PLAYER
	return COLOR_DAMAGE_TO_MONSTER

## Colour of an entry's sentence: who attacked (DNG-49). Entries without a source (older callers)
## fall back to the side that did not receive the attack.
static func sentence_color(entry: Dictionary) -> Color:
	var source := String(entry.get("source", ""))
	if source == "":
		var hit_player := String(entry.get("target", "")) == CombatFeedback.TARGET_PLAYER
		source = CombatFeedback.SOURCE_MONSTER if hit_player else CombatFeedback.SOURCE_PLAYER
	return COLOR_MONSTER_SENTENCE if source == CombatFeedback.SOURCE_MONSTER else COLOR_PLAYER_SENTENCE

## Rebuilds the rows from `entries`. At most MAX_ENTRIES small rows, so rebuilding is cheap.
func _render() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	for index in entries.size():
		var row := _create_row(entries[index])
		var is_newest := index == entries.size() - 1
		row.modulate.a = 1.0 if is_newest else OLDER_ENTRY_ALPHA
		add_child(row)
	_fit_rows()

## One log line: the outcome tag, then the sentence. The sentence wraps (never an ellipsis); its
## height is set by _fit_rows() from the real text width, so the log never grows.
func _create_row(entry: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "FightLogEntry"
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	row.add_theme_constant_override("separation", TAG_SEPARATION)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var tag := Label.new()
	tag.name = "Outcome"
	tag.text = CombatFeedback.outcome_label(String(entry.get("outcome", "")))
	tag.add_theme_font_size_override("font_size", TAG_FONT_SIZE)
	tag.add_theme_color_override("font_color", tag_color(entry))
	# The tag sits on the first line of a wrapped sentence.
	tag.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	tag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(tag)

	var sentence := Label.new()
	sentence.name = "Text"
	sentence.text = String(entry.get("text", ""))
	row.set_meta(SENTENCE_META, sentence.text)
	sentence.add_theme_font_size_override("font_size", FONT_SIZE)
	sentence.add_theme_color_override("font_color", sentence_color(entry))
	# No extra space between wrapped lines: a two-line entry is exactly two ROW_HEIGHT lines.
	sentence.add_theme_constant_override("line_spacing", 0)
	sentence.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sentence.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	sentence.max_lines_visible = MAX_LINES_PER_ENTRY
	sentence.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sentence.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sentence)
	return row

## Gives every row the height of its wrapped sentence (one or two ROW_HEIGHT lines) and hides
## the oldest rows that no longer fit in LOG_HEIGHT, so the newest entries are always shown in
## full and the log keeps its fixed height. Before the log has a width (not laid out yet) every
## sentence counts as one line; the RESIZED notification fits the rows again once it has one.
func _fit_rows() -> void:
	var used_height := 0
	var rows := get_children()
	for index in range(rows.size() - 1, -1, -1):
		var row := rows[index] as HBoxContainer
		if row == null or row.is_queued_for_deletion():
			continue
		var row_height := ROW_HEIGHT * _sentence_line_count(row)
		var fits := used_height + row_height <= LOG_HEIGHT
		row.custom_minimum_size = Vector2(0, row_height)
		row.visible = fits
		if fits:
			used_height += row_height + ROW_SEPARATION

## Lines (1 to MAX_LINES_PER_ENTRY) the sentence of `row` takes at the current log width,
## measured with the label's own font and word-wrapping rules. First lays the sentence out for
## that width without an orphan word on its second line (DNG-55, TextWrap.avoid_orphan_word()).
func _sentence_line_count(row: HBoxContainer) -> int:
	if size.x <= 0.0:
		return 1
	var tag := row.get_node("Outcome") as Label
	var sentence := row.get_node("Text") as Label
	var tag_font := tag.get_theme_font("font")
	var tag_width := tag_font.get_string_size(tag.text, HORIZONTAL_ALIGNMENT_LEFT, -1, TAG_FONT_SIZE).x
	var text_width := size.x - ceilf(tag_width) - TAG_SEPARATION
	if text_width <= 0.0:
		return MAX_LINES_PER_ENTRY
	var font := sentence.get_theme_font("font")
	sentence.text = TextWrap.avoid_orphan_word(String(row.get_meta(SENTENCE_META, sentence.text)), font, FONT_SIZE, text_width)
	var wrap_flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var text_height := font.get_multiline_string_size(sentence.text, HORIZONTAL_ALIGNMENT_LEFT, text_width, FONT_SIZE, -1, wrap_flags).y
	var lines := ceili(text_height / font.get_height(FONT_SIZE) - 0.01)
	return clampi(lines, 1, MAX_LINES_PER_ENTRY)
