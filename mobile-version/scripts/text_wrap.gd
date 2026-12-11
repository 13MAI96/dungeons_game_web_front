extends RefCounted
## Line breaking helpers for short wrapping labels (DNG-55).
##
## A sentence a little wider than its label wraps one word onto the second line ("…dodged / it",
## "…restaurados al / máximo."). avoid_orphan_word() moves the last two words to the second line
## together by inserting an explicit line break.
##
## Why not a non-breaking space: the exported game has no ICU line-breaking data (the project
## does not set internationalization/locale/include_text_server_data, about 4 MB), so on the
## phone the text server breaks at every whitespace, U+00A0 included. The editor and headless
## runs have that data, so a non-breaking space looked right there and not on the S23. This
## helper only measures single lines with Font.get_string_size(), which needs no break rules, so
## it gives the same result everywhere.

## `text` laid out for a label `width` px wide with `font` at `font_size`, without a single orphan
## word on the second line. When the whole text fits on one line, or the text without its last
## word does not fit on one line (the orphan case is the only one handled), `text` is returned
## unchanged. Otherwise a line break replaces the space before the second-to-last word, as long
## as the first line still fits; if it would not, `text` is returned unchanged.
static func avoid_orphan_word(text: String, font: Font, font_size: int, width: float) -> String:
	if font == null or width <= 0.0 or text.contains("\n"):
		return text
	var words := text.split(" ", false)
	if words.size() < 3:
		return text
	if _line_width(text, font, font_size) <= width:
		return text
	var without_last_word := " ".join(words.slice(0, words.size() - 1))
	if _line_width(without_last_word, font, font_size) > width:
		return text  # More than one word goes to the second line anyway: no orphan.
	var first_line := " ".join(words.slice(0, words.size() - 2))
	var second_line := " ".join(words.slice(words.size() - 2))
	if _line_width(first_line, font, font_size) > width or _line_width(second_line, font, font_size) > width:
		return text
	return first_line + "\n" + second_line

## Width in px of `text` drawn on one line with `font` at `font_size`.
static func _line_width(text: String, font: Font, font_size: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x

# --- Any wrapping label, any number of lines (DNG-57) ---------------------------------------

## Label meta: the text the code asked for, before any line break was inserted.
const SOURCE_TEXT_META := &"orphan_word_source_text"
## Label meta: the text last written by refresh_label(); a different label.text means the code
## set a new text directly, which then becomes the source.
const SHOWN_TEXT_META := &"orphan_word_shown_text"
## Label meta: true once the label re-lays its text out on every resize.
const WATCHED_META := &"orphan_word_watched"

## `text` laid out for a label `width` px wide without a single word alone on the last line of
## any paragraph. Each paragraph (the text between explicit "\n") is handled on its own by
## avoid_orphan_word_in_paragraph(), so texts built from several lines keep their lines.
static func avoid_orphan_words(text: String, font: Font, font_size: int, width: float) -> String:
	if font == null or width <= 0.0:
		return text
	var paragraphs := text.split("\n")
	for index in paragraphs.size():
		paragraphs[index] = avoid_orphan_word_in_paragraph(paragraphs[index], font, font_size, width)
	return "\n".join(paragraphs)

## One paragraph (no "\n") laid out for `width` px without a single word on its last line, for
## any number of lines. The paragraph is broken into lines by the text server exactly as a
## word-wrapping Label breaks it (wrapped_lines()), so the result follows the platform's own
## break rules (on the phone, without ICU data, that is every space). When the last line holds
## one word, a line break goes before the last word of the line above, so the last line holds
## two words. The result is laid out again and kept only when it takes the same number of lines
## and the two words fit on the last line; otherwise, and when the paragraph fits on one line,
## the paragraph is returned unchanged.
static func avoid_orphan_word_in_paragraph(paragraph: String, font: Font, font_size: int, width: float) -> String:
	if font == null or width <= 0.0 or paragraph.contains("\n"):
		return paragraph
	var lines := wrapped_lines(paragraph, font, font_size, width)
	if lines.size() < 2 or lines[lines.size() - 1].split(" ", false).size() != 1:
		return paragraph
	var previous_line_words := lines[lines.size() - 2].split(" ", false)
	if previous_line_words.size() < 2:
		return paragraph  # Moving the only word of the line above would just move the orphan.
	var words := paragraph.split(" ", false)
	var break_before := words.size() - 2
	var head := " ".join(words.slice(0, break_before))
	var tail := " ".join(words.slice(break_before))
	if wrapped_lines(tail, font, font_size, width).size() != 1:
		return paragraph
	if wrapped_lines(head, font, font_size, width).size() != lines.size() - 1:
		return paragraph
	return head + "\n" + tail

## Lines (without edge spaces) of `paragraph` when a Label `width` px wide with `font` at
## `font_size` word-wraps it (AUTOWRAP_WORD_SMART and the Label's default edge-space trimming),
## computed by the same text server call the Label uses.
static func wrapped_lines(paragraph: String, font: Font, font_size: int, width: float) -> PackedStringArray:
	var text_server := TextServerManager.get_primary_interface()
	var shaped := text_server.create_shaped_text()
	text_server.shaped_text_add_string(shaped, paragraph, font.get_rids(), font_size, font.get_opentype_features())
	var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE \
		| TextServer.BREAK_TRIM_START_EDGE_SPACES | TextServer.BREAK_TRIM_END_EDGE_SPACES
	var breaks := text_server.shaped_text_get_line_breaks(shaped, width, 0, flags)
	text_server.free_rid(shaped)
	var lines := PackedStringArray()
	for index in range(0, breaks.size(), 2):
		lines.append(paragraph.substr(breaks[index], breaks[index + 1] - breaks[index]).strip_edges())
	return lines

## Shows `text` in the wrapping `label` without a single word on the last line of a paragraph,
## and keeps it so: the label lays the text out again whenever its width changes (screen resize,
## first layout after the label is built or shown). Use it instead of `label.text = text`; a
## language change simply calls it again with the translated text. Text set directly on the
## label later is picked up on its next resize.
static func set_label_text(label: Label, text: String) -> void:
	label.set_meta(SOURCE_TEXT_META, text)
	label.set_meta(SHOWN_TEXT_META, text)
	label.text = text
	watch_label(label)
	refresh_label(label)

## Makes `label` re-lay its text out on every resize (connected once per label).
static func watch_label(label: Label) -> void:
	if label.has_meta(WATCHED_META):
		return
	label.set_meta(WATCHED_META, true)
	label.resized.connect(refresh_label.bind(label))

## Lays the label's source text out again at the label's current text width (its width minus
## the stylebox margins) with its own font. Does nothing visible before the label has a width;
## its first resize calls this again. Only writes the text when it changes, so the resize that
## a new text can cause does not loop.
static func refresh_label(label: Label) -> void:
	if not is_instance_valid(label):
		return
	if label.text != String(label.get_meta(SHOWN_TEXT_META, label.text)):
		label.set_meta(SOURCE_TEXT_META, label.text)  # Set directly on the label: the new source.
	var source := String(label.get_meta(SOURCE_TEXT_META, label.text))
	var style := label.get_theme_stylebox("normal")
	var margins := style.get_minimum_size().x if style != null else 0.0
	var shown := avoid_orphan_words(source, label.get_theme_font("font"), label.get_theme_font_size("font_size"), label.size.x - margins)
	label.set_meta(SHOWN_TEXT_META, shown)
	if label.text != shown:
		label.text = shown

## The text the code gave the label (without inserted line breaks); label.text when the label
## never went through set_label_text().
static func source_text(label: Label) -> String:
	if label.text != String(label.get_meta(SHOWN_TEXT_META, label.text)):
		return label.text
	return String(label.get_meta(SOURCE_TEXT_META, label.text))
