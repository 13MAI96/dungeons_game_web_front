## 1. Implementation
- [x] 1.1 `scripts/dungeon_paths.gd`: `find_walk_path()` (BFS returning the cells to step on) and `is_walk_destination()`; `steps_to_entrance()` built on it
- [x] 1.2 `scripts/main.gd`: map taps resolve any cell (neighbours first, with their 48 px targets) and call `_on_map_cell_tapped()`
- [x] 1.3 Walk step by step through `move_player()`, paced by `MapWalkTimer` (`map_walk_step_seconds`), stopping on events and cancelled by any other move or action
- [x] 1.4 Wall and unreachable feedback on the exploration feedback line; EN/ES strings `MAP_TAP_WALL`, `MAP_TAP_UNREACHABLE`
- [x] 1.5 Seen walls drawn with a slate background, light edge and brick pattern (code only, no new image)

## 2. Verification
- [x] 2.1 New `tests/verify_map_tap_to_walk.gd`: far and diagonal walks, paced walk, D-pad cancel, stops on sanctuary / treasure / warning / entrance, wall and unreachable feedback (EN/ES), unseen targets, input cooldown, wall look, map size on 1440x3088
- [x] 2.2 `tests/verify_map_interaction.gd`: the "other cells do nothing" check becomes "own cell does nothing"
- [x] 2.3 Full suite (`tools/run_tests.sh`) passing
- [ ] 2.4 `openspec validate map-tap-to-walk` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.5 Manual check on a phone (step pace, wall look)
