## 1. Rule helpers
- [x] 1.1 `CombatRules.get_effective_max_life(player)` public (all callers renamed, no alias) with a doc comment
- [x] 1.2 `CombatRules.get_life_penalty(player)`: active death penalty, 0 when none

## 2. UI
- [x] 2.1 `main._get_max_stat()`: life uses the maximum after the penalty; `show_trained_life` keeps the trained stat for the Level Up preview rows
- [x] 2.2 `main._populate_stat_bars()`: `LifePenaltyHint` line under the life row while a penalty is active (hub, exploration, fight panel)
- [x] 2.3 Low-life warning (`_build_low_life_warning`) measures against the reduced maximum
- [x] 2.4 `LIFE_PENALTY_HINT` in `menu.en.po` / `menu.es.po` (no duplicate msgids)

## 3. Verification
- [x] 3.1 `tests/verify_life_penalty_display.gd`: bars read "6/6" after a death (exploration, hub, fight panel; monster unchanged), a sanctuary fills the bar, low-life threshold uses the reduced maximum, hint only with a penalty (EN/ES) and gone after a level up
- [x] 3.2 Full suite (`tools/run_tests.sh`) passing; debug APK exported
- [ ] 3.3 `openspec validate life-penalty-display` and archive (OpenSpec CLI not installed on this machine, DNG-24)
- [ ] 3.4 Manual check on a phone (S23): hint fits under the hub and fight life bars in EN/ES
