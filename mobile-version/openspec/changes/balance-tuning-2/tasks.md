## 1. Measurement
- [x] 1.1 Balance bot reports blocked fight rounds (player, monster, both) and treasure traps, overall and per level band; `armored` allocation and `mid_monster_points=` option added
- [x] 1.2 Baseline: `tools/playtest.gd -- runs=40 games=10 seed=1` for the default, balanced, strength, tank and armored allocations
- [x] 1.3 Each change measured alone with the same seeds, then all four together
- [x] 1.4 Comparison table in `docs/balance-tuning-2026-12-01.md`, summary in design.md

## 2. Implementation
- [x] 2.1 DNG-26: `FIRST_LEVEL_EXPERIENCE_THRESHOLD` = 70 in `get_experience_threshold()`; `sync_experience_threshold()` on load
- [x] 2.2 DNG-27: `STAT_GROWTH["armor"]` = 2; class armor growth Mage 1, Thief 2, Knight 4 (`data/player_classes.json` and the fallback); monster armor growth stays 1
- [x] 2.3 DNG-28: `get_monster_scaling_points()` with 2.75 points per level for monster levels 5–9 (2.5 measured, tuned up)
- [x] 2.4 DNG-32: treasure success gives 12 run XP (level-scaled 10 + 2 × level measured and dropped) and 10 % energy; result lines with numbers (EN/ES); how-to-play treasure text

## 3. Verification
- [x] 3.1 New `tests/verify_balance_tuning.gd`; `verify_combat_rules.gd` and `verify_location_effects.gd` updated
- [x] 3.2 `tests/verify_balance.gd` passes with unchanged thresholds; full suite passing
- [ ] 3.3 `openspec validate balance-tuning-2` and archive (OpenSpec CLI not installed on this machine)
- [ ] 3.4 Manual check on a phone (English and Spanish): treasure messages, Level Up guide "+2 per point"
