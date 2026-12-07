## 1. Investigation (DNG-42)
- [x] 1.1 Reproduce `no_path@L1` with `tools/playtest.gd -- runs=40 games=10 seed=1 allocation=tank` and dump the map when the bot stops
- [x] 1.2 Root cause: playtest bot, not the generator. The bot fled from the monster beside the entrance, stepped past it into a dead end, and its home search never crosses living monsters
- [x] 1.3 Measure generator reachability: 0 of 4 500 dungeons (levels 1–15 × 300 seeds) with an unreachable objective

## 2. Fix
- [x] 2.1 `tools/playtest_bot.gd`: `_step_toward(predicate, through_monsters)`; when no monster-free path leads home, step toward home through living monsters (fight or flee through them)

## 3. Verification
- [x] 3.1 New `tests/verify_dungeon_reachability.gd`: reachability over levels 1–15 × 300 seeds, deterministic generation, regression on the exact 2026-12-02 failing map and position (fails with the old bot)
- [x] 3.2 Tank playtest at seed 1 again: no `no_path`
- [x] 3.3 Default 400-run playtest within noise of `docs/balance-tuning-2026-12-02.md`
- [x] 3.4 `tests/verify_balance.gd` passes with its current thresholds
- [x] 3.5 Full suite (`tools/run_tests.sh`) passing
- [ ] 3.6 `openspec validate dungeon-reachability` and archive (OpenSpec CLI not installed on this machine)
