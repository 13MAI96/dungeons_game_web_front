## Why

DNG-57: the DNG-55 fix `TextWrap.avoid_orphan_word()` only covers the fight log and the map message. Every other wrapping text can still leave a single word alone on its last line: confirmation and warning dialog bodies ("Vida baja", "Energía baja", abandon, back to menu, choose class), run results and the fight victory, the tutorial pages, the stat help popup and the class cards, in English and Spanish.

## What Changes

- **Any number of lines, per paragraph.** New `TextWrap.avoid_orphan_words(text, font, font_size, width)`: each paragraph (text between explicit "\n") is handled on its own by `avoid_orphan_word_in_paragraph()`. The paragraph is broken into lines by the text server with the flags a word-wrapping Label uses (`TextWrap.wrapped_lines()`, `TextServer.shaped_text_get_line_breaks()`), so it follows the platform's own break rules (the exported Android build has no ICU data and breaks at every space; the Label does the same). When the last line holds one word, a line break goes before the last word of the line above. The result is kept only when it takes the same number of lines and both words fit on the last line; a paragraph that fits on one line is never touched. A first version modelled the wrap greedily with `Font.get_string_size()`: on a long tutorial page it disagreed with the Label (which counts the space at the end of a line) and added a line.
- **Labels keep it on resize and language change.** `TextWrap.set_label_text(label, text)` replaces `label.text = text`: it keeps the original text as the label's source (meta), lays it out at the label's text width (width minus the `normal` stylebox margins) with the label's own font and size, and connects the label's `resized` signal once (`watch_label()`), so a new width (first layout after the dialog is built or shown, a window resize, a narrower phone) lays the source out again. A language change already sets the texts again (`_apply_menu_text()`, `Tutorial.refresh_texts()`), which goes through the same call. Text set directly on a watched label becomes the new source on its next resize. `TextWrap.source_text(label)` returns the text without inserted breaks.
- **Labels that use it.** Confirmation dialog body (every confirmation, `_refresh_confirmation_text()`), result modal body (run-safety warnings and run results, `_show_game_result()`), fight victory body, tutorial page body (`Tutorial._fill_page_texts()`, so the tallest-page measurement includes it), stat help description (also monsters-left help), Level Up class card descriptions and class choice hint, Level Up stat guide descriptions and hints, hub progression hint and last-life warning, monster attack list.
- The fight log and the map message keep `avoid_orphan_word()` (DNG-55) unchanged.

## Capabilities

### Modified Capabilities
- `playable-feedback`: no orphan word in dialog bodies, tutorial pages and other multi-line wrapping texts.

## Impact

`scripts/text_wrap.gd`, `scripts/main.gd`, `scripts/tutorial.gd`, `scripts/stat_help.gd`. New test `tests/verify_orphan_word_dialogs.gd`. No text, save or layout change apart from the inserted line breaks.
