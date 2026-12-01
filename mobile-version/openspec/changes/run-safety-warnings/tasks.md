## 1. Implementation
- [x] 1.1 `scripts/dungeon_paths.gd`: BFS `steps_to_entrance()` over known walkable cells and `return_energy_cost()`
- [x] 1.2 Retreat caption shows the way back ("Retreat at the green entrance: N steps · M energy"), in the warning colour within the 2-step margin
- [x] 1.3 `_warn_about_run_safety()`: turn back > low life > low energy, one per action, flags in the saved dungeon, waits for overlays and the victory result
- [x] 1.4 Low-life warning with the Rest / sanctuary / Retreat advice (Rest only when affordable)
- [x] 1.5 DNG-30 wording of the low-energy warning; EN/ES strings for every new key
- [x] 1.6 `tools/playtest_bot.gd` dismisses every in-run warning via `is_run_warning_visible()`

## 2. Verification
- [x] 2.1 New `tests/verify_run_safety.gd`: path cost with a wall and with unseen/monster cells, caption text and colour, fit and map cell size on 1080x2220 and 1440x3088 (EN/ES), one-time warnings and saved flags, old saves, priority, victory and run-end stacking, real tap after the input cooldown, wording
- [x] 2.2 Updated `verify_energy_warning`, `verify_fight_victory`, `verify_retreat_feedback`, `verify_localization` (warning sweep), `verify_stat_labels`
- [x] 2.3 Full suite (`tools/run_tests.sh`) passing, including `verify_balance`
- [ ] 2.4 `openspec validate run-safety-warnings` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.5 Manual check on a phone (not done: emulators were out of scope for this change)
