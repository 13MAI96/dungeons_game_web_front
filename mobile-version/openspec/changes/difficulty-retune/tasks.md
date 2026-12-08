## 1. Rules
- [x] 1.1 `DungeonGenerator.mid_monster_points_per_level`: 2.75 → 3.5 (monster levels 5–9)
- [x] 1.2 `DungeonGenerator`: `SANCTUARY_CHANCE_FROM_LEVEL` (5), `sanctuary_chance_percent` (50), `get_sanctuary_chance_percent(level)` and `_rolls_sanctuary()`; no random number is drawn below level 5, so those dungeons are generated as before
- [x] 1.3 Sanctuary rule unchanged (100 %, unlimited, DNG-43); Armor, treasure XP, energy costs and attack stats unchanged

## 2. Texts
- [x] 2.1 `TUTORIAL_SANCTUARY_BODY` (EN/ES, voseo) states the level and the chance; `tutorial.gd` passes them from the generator
- [x] 2.2 No duplicate msgids in `menu.en.po` / `menu.es.po`
- [x] 2.3 `INDEX.md` glossary and `docs/release-readiness.md` balance note updated

## 3. Tools and measurements
- [x] 3.1 `tools/playtest.gd`: `sanctuary_chance=<percent>` override
- [x] 3.2 Candidates measured, 400 runs per build (`runs=40 games=10 seed=1`): `docs/balance-tuning-2026-12-07.md`

## 4. Verification
- [x] 4.1 `verify_balance_tuning.gd`: new monster points (14 / 21 / 28 at levels 5 / 7 / 9), sanctuary chance per level, generated sanctuary share (always at levels 1 and 4, 35–65 % at levels 5 and 9, never two), tutorial sentence in EN and ES
- [x] 4.2 Full suite (`tools/run_tests.sh`) passing; debug APK exported
- [ ] 4.3 `openspec validate difficulty-retune` and archive (OpenSpec CLI not installed on this machine, DNG-24)
- [ ] 4.4 Play levels 5–9 on a phone and confirm the difficulty with the owner
