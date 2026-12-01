## Why

In the user test, players tried to tap the map to walk, but only the D-pad moved them. When a treasure cell offered "Collect Treasure", the button was added to the Rest / Retreat row, so Rest and Retreat shrank and moved, and on narrow phones the row grew taller and pushed the D-pad up. Players hit the wrong button as a result. The test also asked that the Rest, Sanctuary and treasure messages go away after a move. Vikunja task DNG-20.

## What Changes

- **Tap a neighbour cell to move:** a tap on a map cell next to the player (up, down, left or right) moves there through `move_player()`, the same code the D-pad uses. Energy, location events, encounters, saves and the low-energy warning work the same way, and the screen-change input cooldown (DNG-9) still blocks taps. Taps on any other cell (the player's own cell, diagonals, cells further away, blocked cells) do nothing. Each neighbour accepts taps in an area at least `UiTheme.TOUCH_MIN` (48 px) around its centre, even when the cells are drawn smaller. The entrance ring, the arrow to the entrance and the player ring ignore the mouse, so they never block a tap.
- **Messages clear on the next move:** already done by DNG-16 (`move_player()` clears `explore_message`). It was only tested for Rest; tests now cover the Sanctuary and treasure messages too, and a Rest message cleared by a cell tap.
- **Fixed action layout:** Collect Treasure moves out of the Rest / Retreat row and is drawn on top of the exploration feedback line, which always keeps one button height. Showing or hiding it never moves the D-pad, Rest or Retreat, and the map keeps its size. The label is trimmed if it is ever too long.
- No new text, so the translations do not change.

## Capabilities

### Modified Capabilities
- `dungeon-exploration`: adjacent map cells can be tapped to move; the exploration action buttons keep a fixed layout.

## Impact

`scripts/main.gd`:
- New: `DIRECTION_OFFSETS`, `MAP_CELL_COORDINATES_META`, `MAP_CELL_TAP_TARGET_MIN`, `map_tap_pressed_direction`, `_enable_map_cell_taps()`, `_on_map_frame_gui_input()`, `_get_tapped_neighbour_direction()`, `_get_direction_to()`, `_get_map_cell_tap_target()` and `_add_collect_treasure_slot()`.
- Updated: `get_valid_directions()` now uses `DIRECTION_OFFSETS`, `_render_map()` tags every cell with its coordinates, and `_build_runtime_ui()` places the treasure button on the feedback line and turns on map taps.

Tests: new `tests/verify_map_interaction.gd`.

No rule, balance or save-format change. The feedback line grows from 44 to 52 px, so map cells lose about 1 px; the 48 px tap target keeps neighbour cells easy to tap.
