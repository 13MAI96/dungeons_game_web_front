## Decisions

1. **One code path for movement.** A cell tap works out a direction ("left", "right", "up" or "down") and calls `move_player(direction)`, the same function the D-pad buttons call. It does not have its own movement code. `move_player()` already rejects blocked cells, out-of-bounds cells and moves while the run is ending, so a tap can do nothing the D-pad cannot. `DIRECTION_OFFSETS` replaces the offset table that was local to `get_valid_directions()`, so the D-pad and the taps use the same offsets.

2. **The map frame takes the taps.** The cells and everything drawn on them (tile, icon, entrance ring, entrance arrow, player ring) keep `MOUSE_FILTER_IGNORE`. Only `MapFrame` (set to `MOUSE_FILTER_STOP`) handles taps, through `gui_input`. Overlays added later cannot block taps by mistake, and tap targets can be larger than the drawn cell. Each rendered cell stores its dungeon coordinates as metadata (`map_coordinates`), so the handler does not need to work out the window maths again.

3. **Press and release on the same cell.** The handler uses the left mouse button events, which is what a touch on Android emulates (the D-pad buttons use the same events). The press records the neighbour direction under the finger, and the release moves only if it lands on the same neighbour. Buttons work the same way. It also means that when the input cooldown swallows the press, the release after the cooldown cannot move the player by itself. The cooldown needs no new code: `_input()` handles the events before any GUI control sees them.

4. **Tap target of at least 48 px.** Only the four orthogonal neighbours are hit-tested. Each one's rect is grown around its centre to at least `UiTheme.TOUCH_MIN` in both directions (`_get_map_cell_tap_target()`). Where two grown targets overlap (near a diagonal corner), the cell whose centre is nearer wins. Taps elsewhere do nothing and give no extra feedback: "nothing happens" is clear enough for a cell you cannot walk to, and it adds no text to translate.

5. **Messages (part 2): no code change.** DNG-16 already clears `explore_message` at the start of `move_player()`. The new location's own message (a sanctuary) is set after that, and the Rest reason is added again by `_refresh_explore_feedback()`. The behaviour is specified in the unarchived `rest-rework` change ("Exploration messages clear on the next move"). This change only adds tests for the Sanctuary and treasure messages and for a Rest message cleared by a cell tap.

6. **Collect Treasure on top of the feedback line.** Options considered:
   - A third column in the Rest / Retreat row: at about 360 px of usable width each column is about 115 px. "Recolectar Tesoro" does not fit, and Rest and Retreat would be narrow all the time.
   - A spot inside the D-pad: there is no free space without changing the D-pad shape.
   - A separate, always-reserved full-width row: tried first, but it cost one row (52 px plus spacing) of map height. In user test 2 (2026-11-26, S23 size) the map shrank to about half the screen width, so it was dropped.

   The chosen option puts the button on top of the exploration feedback line, anchored to fill it, and raises that line's minimum height from 44 to `BUTTON_HEIGHT` (52 px), costing only 8 px of map height. The layout never changes when the button appears, so the D-pad, Rest and Retreat stay put. While the button is visible it covers the feedback text (for example a Rest result on a treasure cell); that text shows again once the treasure is collected, and the treasure is then the only thing to act on. The label is trimmed with an ellipsis instead of wrapping, and the test checks that the whole EN and ES labels fit.

7. **Bot and balance.** `tools/playtest_bot.gd` calls `move_player()` and `_collect_treasure()` directly, and the rules are unchanged, so `verify_balance.gd` and the bot need no change.
