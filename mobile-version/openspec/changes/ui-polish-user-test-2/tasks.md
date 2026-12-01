## 1. Implementation
- [x] 1.1 `main.gd`: monsters-left chip on the HUD card (`_add_monsters_left_counter()`, `get_monsters_left()`, `_update_monsters_left()`), refreshed by `_render_map()`, `_show_dungeon_explore_view()` and `_apply_menu_text()`
- [x] 1.2 `stat_help.gd`: help topics besides stats (`TOPIC_TEXT_KEYS`, `monsters_left`)
- [x] 1.3 `fight_log.gd`: one fixed-height line per entry, trimmed with an ellipsis; fixed `LOG_HEIGHT`
- [x] 1.4 `main.gd`: `SHOW_COMING_SOON_ACTIONS` and `_apply_coming_soon_visibility()` hide Challenge Dungeon and Shop
- [x] 1.5 `main.gd`: Rest reason caption inside the disabled Rest button (`_add_rest_hint()`, `_update_rest_hint()`); Rest reason removed from `_refresh_explore_feedback()`; Retreat caption untouched
- [x] 1.6 EN/ES strings (`HUD_MONSTERS_LEFT`, `HUD_MONSTERS_LEFT_HELP_TITLE`, `HUD_MONSTERS_LEFT_HELP`; `TUTORIAL_GRID_BODY` extended; `EXPLORE_REST_NEEDS_MANA`, `EXPLORE_REST_NOT_NEEDED` shortened)

## 2. Verification
- [x] 2.1 New `tests/verify_ui_polish.gd` (counter value, after a kill and after load, map cell size, tap help, tutorial; fight layout with 0-4 long log lines; hub; Rest caption placement)
- [x] 2.2 `verify_rest.gd`, `verify_map_interaction.gd`, `verify_retreat_feedback.gd`, `verify_settings.gd` moved to the new places; `verify_localization.gd` sweep extended
- [x] 2.3 Full suite passing (`tools/run_tests.sh`)
- [ ] 2.4 `openspec validate ui-polish-user-test-2` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.5 Manual check on a phone (English and Spanish)
