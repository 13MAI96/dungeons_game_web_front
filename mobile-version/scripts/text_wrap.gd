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
