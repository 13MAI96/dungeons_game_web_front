## 1. Map and fight
- [x] 1.1 (a) Walk passes through the entrance unless it is the target
- [x] 1.2 (c) Flee message `EXPLORE_FLED_MESSAGE`; tap on the own cell re-engages a living monster

## 2. Hub
- [x] 2.1 (b) `_request_explore` + `get_unspent_level_points`; confirmation with Spend / Explore anyway (`cancel_key`, `cancel_action`)
- [x] 2.2 (e) `hub_last_life_warning_label` (`HUB_LAST_LIFE_WARNING`)
- [x] 2.3 (f) `get_stat_value_font_size`: shrink wide values to fit `STAT_VALUE_MIN_WIDTH`

## 3. Tutorial and rules
- [x] 3.1 (d) `TUTORIAL_PREVIOUS`, `previous_page()`, two-button row, `_fit_card_to_tallest_page()` (refit on body width change)
- [x] 3.2 (g) `_clear_life_sequel` raises current life by the regained maximum (capped)

## 4. Verification
- [x] 4.1 `tests/verify_ux_gaps.gd` (b-g) and `verify_map_tap_to_walk.gd` (a); full suite passing
- [ ] 4.2 `openspec validate ux-gaps-dng-53` and archive (OpenSpec CLI not installed on this machine, DNG-24)
- [ ] 4.3 Manual check on a phone (S23): dialogs, tutorial paging, hub warning line in EN/ES
