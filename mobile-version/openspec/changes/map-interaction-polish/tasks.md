## 1. Implementation
- [x] 1.1 `main.gd`: `DIRECTION_OFFSETS` shared by `get_valid_directions()` and the map taps
- [x] 1.2 `main.gd`: map cells tagged with their coordinates in `_render_map()`; `MapFrame` handles taps (`_enable_map_cell_taps()`, `_on_map_frame_gui_input()`, `_get_tapped_neighbour_direction()`, `_get_direction_to()`, `_get_map_cell_tap_target()`) and moves through `move_player()`
- [x] 1.3 Checked that DNG-16 already clears the Rest, Sanctuary and treasure messages on the next move (no code change)
- [x] 1.4 `main.gd`: Collect Treasure drawn on top of the feedback line, which always keeps one button height (`_add_collect_treasure_button()`); replaces the first always-reserved row after user test 2

## 2. Verification
- [x] 2.1 `tests/verify_map_interaction.gd`: real cell taps (move like the D-pad, all four neighbours, other cells and blocked cells ignored, input cooldown, markers do not swallow taps, 48 px tap target), messages clear on the next move, and the D-pad, Rest and Retreat rects do not change with Collect Treasure at 1080x2220 and 1440x3088 in EN and ES
- [x] 2.2 Full suite passing (`tools/run_tests.sh`)
- [ ] 2.3 `openspec validate map-interaction-polish` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.4 Manual check on a phone (tap to move, treasure layout, English and Spanish)
