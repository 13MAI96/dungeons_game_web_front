## Why

User test 2 (2026-11-26, a casual player in Spanish on an S23-size phone) found four small UI problems:

- The player did not know that a dungeon ends when every monster is defeated, so they did not know how far they were from finishing (Vikunja DNG-34).
- Long monster names ("Escorpión gigante") made fight log lines wrap, and the growing log pushed the encounter up and cut off the monster name (DNG-36a).
- The hub showed "Desafiar Mazmorra — Próximamente" and "Tienda — Próximamente": they take space and cannot be used (DNG-36b).
- The Rest reason ("Para descansar necesitás 5 de maná") was a line of the exploration feedback and stayed there while walking, so it read like a stale message (DNG-36c).

## What Changes

- **Monsters left (DNG-34):** the exploration HUD shows a chip "Monsters left: N" / "Monstruos restantes: N" on the top edge of the stats card. N is counted like the completion rule (every monster minus the defeated ones), so it drops after each kill and is right after loading a saved run. Tapping it opens the shared help popup: the dungeon is complete when every monster is defeated. The first tutorial page also names the counter. The chip adds no height: the map cells keep their size.
- **Fixed fight log (DNG-36a):** each fight log entry is one fixed-height line; a sentence too long for it ends in an ellipsis. The log always reserves its four lines, so the encounter layout never moves as it fills.
- **Coming Soon actions hidden (DNG-36b):** Challenge Dungeon and Shop are hidden on the hub until they are ready. The buttons and their Coming Soon text stay in the code behind the `SHOW_COMING_SOON_ACTIONS` flag.
- **Rest reason in the Rest button (DNG-36c):** why Rest is disabled is a small caption inside the bottom of the disabled Rest button, under its label. The feedback line keeps only action messages. The Retreat caption under the Rest/Retreat row is unchanged (it now also shows the way back to the entrance, DNG-29). To fit inside the half-width button the Rest reasons are shorter: "Needs 5 mana" / "Necesitás 5 de maná", "Life and energy full" / "Vida y energía llenas".

## Capabilities

### Modified Capabilities
- `dungeon-exploration`: monsters-left counter in the HUD; the Rest reason is shown inside the Rest button.
- `monster-encounter`: the fight log keeps a fixed height.
- `new-game-view`: deferred actions are hidden until ready.

## Impact

`scripts/main.gd` (`_add_monsters_left_counter()`, `get_monsters_left()`, `_update_monsters_left()`, `_apply_coming_soon_visibility()`, `_add_rest_hint()`, `_update_rest_hint()`; `_refresh_explore_feedback()`, `_render_map()`, `_show_dungeon_explore_view()`, `_update_exploration_actions()` and `_apply_menu_text()` updated), `scripts/fight_log.gd` (fixed rows), `scripts/stat_help.gd` (help topics besides stats), `localization/menu.en.po`, `localization/menu.es.po`. Tests: new `tests/verify_ui_polish.gd`; `verify_rest.gd`, `verify_map_interaction.gd`, `verify_retreat_feedback.gd`, `verify_settings.gd` and `verify_localization.gd` updated. No rule or save-format change.
