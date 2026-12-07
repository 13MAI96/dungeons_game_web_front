## Why

Owner requirement (2026-12-07): "When there is a sanctuary, the sanctuary must fully recover the user any number of times." Until now a sanctuary restored a random 50–100 % of maximum life, energy and mana and worked once per run (re-entering showed "This sanctuary has already been used."). That single-use rule was itself a fix from the 2026-11-14 release review (`release-gameplay-fixes`, `docs/release-readiness.md` row 1.1); the owner now reverses it on purpose.

## What Changes

- **Full restore, unlimited:** every entry into a sanctuary sets current life, energy and mana to their maximum (life after any death penalty). No random roll and no per-run limit. `CombatRules.SANCTUARY_RESTORE_PERCENT` (100) replaces `SANCTUARY_PERCENT_MIN/MAX`; `apply_sanctuary(player)` drops the location and percent arguments.
- **Never visited:** a sanctuary is no longer marked `visited`. Nothing else needs the flag for sanctuaries: the generator, reachability and bot target checks only read it for monsters and treasures, and save/resume stores the dungeon as-is. Keeping the cell unvisited lets `main.move_player()` apply the effect on every entry and keeps the map cell blue. A run saved before this change may hold a visited sanctuary: it still heals (the effect is applied by type) and is still drawn blue.
- **Message every time:** "Sanctuary: life, energy and mana fully restored" / "Santuario: vida, energía y maná restaurados al máximo" on every entry, so a tap-to-walk still stops there. `COMBAT_SANCTUARY_USED` is removed.
- **How to play:** the sanctuary and treasure page says a sanctuary restores 100 % of life, energy and mana every time you enter it, as many times as you want (the percent comes from the rule constant; the treasure numbers are unchanged).
- **Tools:** the playtest bot heads to a known sanctuary when hurt (life < 70 %) or tired (energy < 50 %), and walks to a reachable one instead of going home to retreat; `tools/analyze_balance.gd` reports the share of dungeons with a sanctuary.

## Balance impact (playtest bot, 400 runs per allocation)

`tools/playtest.gd -- runs=40 games=10 seed=1 allocation=<a>`, same settings as `docs/balance-tuning-2026-12-02.md`. "before" ran from a copy of HEAD `76b77fa`; "after" includes both the rule and the bot change. Bands = completed at player levels 1 / 2–4 / 5–9 / 10+.

| Allocation | Rules | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Retreated | Out of energy | Died | Bands completed (%) |
|---|---|---|---|---|---|---|---|---|
| default | before | 3.0 / 6.6 / 11.1 / 20.7 | 18.5 | 82.5 % | 14.8 % | 1.3 % | 1.5 % | 40 / 85 / 85 / 87 |
| default | after | 2.3 / 5.8 / 10.1 / 18.9 | 19.2 | **96.3 %** | 1.8 % | 1.3 % | 0.8 % | 91 / 97 / 99 / 95 |
| balanced | before | 2.9 / 6.4 / 11.0 / 20.9 | 18.6 | 83.5 % | 13.5 % | 0.8 % | 2.3 % | 41 / 85 / 82 / 90 |
| balanced | after | 2.7 / 6.3 / 10.6 / 19.4 | 19.2 | **96.3 %** | 1.3 % | 1.8 % | 0.8 % | 78 / 95 / 99 / 98 |
| armored | before | 3.5 / 8.2 / 17.0 / — | 8.7 | 11.7 % | 60.8 % | 27.5 % | 0.0 % | 29 / 23 / 3 / — |
| armored | after | 2.5 / 5.7 / 10.3 / 25.9 | 13.2 | **50.7 %** | 23.5 % | 25.5 % | 0.3 % | 84 / 86 / 49 / 28 |
| tank | before | 3.8 / 10.9 / 27.6 / — | 5.5 | 5.3 % | 51.8 % | 43.0 % | 0.0 % | 18 / 6 / 0 / — |
| tank | after | 2.7 / 6.9 / 16.0 / — | 6.4 | **26.8 %** | 15.5 % | 57.5 % | 0.3 % | 78 / 50 / 8 / — |

Reading: a big buff, as expected. The mixed builds complete almost every dungeon (96 %) and almost never retreat; levels 5–9 go from 82–85 % to 99 %, far above the DNG-28 target of about 70 %. Armor builds benefit most (armored 11.7 → 50.7 %), but still run out of energy in a quarter of their runs (DNG-37); `tank` runs out of energy more often (43 → 57.5 %) because it now pushes deeper instead of retreating. No stuck runs and no game over. If the owner wants the old difficulty back, the knobs are monster strength (`DungeonGenerator.mid_monster_points_per_level`) or the number of sanctuaries per dungeon, not measured here.

## Capabilities

### Modified Capabilities
- `combat-rules`: a sanctuary fully restores life, energy and mana on every entry, with no per-run limit.
- `dungeon-exploration`: the sanctuary effect and message apply on every entry, the sanctuary keeps its colour, and the how-to-play text describes the new rule.

## Impact

`scripts/combat_rules.gd`, `scripts/main.gd`, `scripts/tutorial.gd`, `localization/menu.en.po`, `localization/menu.es.po`, `tools/playtest_bot.gd`, `tools/analyze_balance.gd`. Tests: `verify_combat_rules.gd`, `verify_location_effects.gd`, `verify_release_fixes.gd` (new `_check_sanctuary_reuse_heals_fully`). Docs: `INDEX.md`, `docs/release-readiness.md`. Saves: no format change; old saves with a visited sanctuary keep working.
