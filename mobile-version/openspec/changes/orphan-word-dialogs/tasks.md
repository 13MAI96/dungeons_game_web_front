## 1. Helper
- [x] 1.1 `TextWrap.avoid_orphan_words()` / `avoid_orphan_word_in_paragraph()`: any number of lines, per paragraph, with the Label's own line breaks (`wrapped_lines()`)
- [x] 1.2 `TextWrap.set_label_text()`, `watch_label()`, `refresh_label()`, `source_text()`: source text in meta, re-layout on resize

## 2. Labels
- [x] 2.1 Confirmation, result (warnings and run results) and fight victory bodies
- [x] 2.2 Tutorial page body (before the tallest-page measurement)
- [x] 2.3 Stat help description, class cards and class choice hint, stat guide descriptions, hub and Level Up hints, monster attack list

## 3. Verification
- [x] 3.1 `tests/verify_orphan_word_dialogs.gd` (EN/ES at S23 width: confirmations, warnings, results, victory, tutorial pages, stat help, class cards; resize and language change); full suite passing
- [ ] 3.2 `openspec validate orphan-word-dialogs` and archive (OpenSpec CLI not installed on this machine, DNG-24)
- [ ] 3.3 Manual check on the S23 (exported build without ICU data): "Vida baja", "Energía baja", abandon, tutorial pages
