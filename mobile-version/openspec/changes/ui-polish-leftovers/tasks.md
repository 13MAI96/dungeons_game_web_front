## 1. Wording
- [x] 1.1 Punctuation rule (message lines end with a full stop, labels do not); full stops on the treasure, trap, sanctuary, wall, unreachable, victory and dungeon-complete lines (EN/ES)
- [x] 1.2 `CONFIRM_ABANDON_MESSAGE_WITH_TOTAL` and `_abandon_message_key()`: the total only when a penalty is already active

## 2. Layout
- [x] 2.1 `RESULT_SCRIM_COLOR` / `RUN_WARNING_SCRIM_COLOR`; `_show_game_result()` takes the backdrop, run-safety warnings dim the map
- [x] 2.2 Level Up `ScrollbarGutter` (`ALLOCATION_SCROLLBAR_GAP`)
- [x] 2.3 Map refit: `_queue_map_refit()` after every `_render_map()` and on HUD, action area and map area resizes
- [x] 2.4 No orphan words: `TextWrap.avoid_orphan_word()` in the fight log (`_fit_rows()`) and the map message (`_refresh_explore_feedback()`); the non-breaking space version was dropped (no ICU break data in the export)

## 3. S23 retest fixes
- [x] 3.1 Penalty hint built with its column width (`_create_life_penalty_hint(source, width)`)
- [x] 3.2 `_restore_screen_rects()`: a screen left larger than the safe area is put back once its content fits
- [x] 3.3 `LOW_LIFE_MESSAGE_WITH_TOTAL` / `LOW_LIFE_MESSAGE_NO_EXPERIENCE_WITH_TOTAL` and `_low_life_message_key()`

## 4. Verification
- [x] 4.1 `tests/verify_ui_polish_leftovers.gd`; `verify_map_entry_size.gd` and `verify_abandon_as_death.gd` extended; string updates in `verify_balance_tuning.gd`, `verify_wording_polish.gd`, `verify_map_tap_to_walk.gd`; full suite passing
- [ ] 4.2 `openspec validate ui-polish-leftovers` and archive (OpenSpec CLI not installed on this machine, DNG-24)
- [ ] 4.3 Manual check on the S23: low-life warning after Load game with and without a penalty (HUD and controls after Continue), fight log line breaks in EN, Spanish sanctuary message
