## Why

Since `3130134` (DNG-43, owner rule) a sanctuary restores life, energy and mana to 100 % on every entry, with unlimited uses. With the playtest bot walking back to sanctuaries, the default and balanced builds completed 96.3 % of their dungeons and 99 % at player levels 5–9, far above the DNG-28 target of about 70 %. Owner (2026-12-07): "we need to increase difficulty again." The sanctuary rule itself stays as it is.

Goals: about 70 % completed at levels 5–9 for the default build; levels 1–4 unchanged for new players; armored and tank builds not below their pre-DNG-43 numbers (11.7 % / 5.3 % completed); level 10 still at about 20 runs; no stuck runs.

## What Changes

- **Fewer sanctuaries from level 5:** a dungeon for a player of level 5 or more has a sanctuary with a 50 % chance (`DungeonGenerator.sanctuary_chance_percent`, from `SANCTUARY_CHANCE_FROM_LEVEL` = 5). Levels 1–4 always have one, and their dungeons are generated exactly as before (no extra random number is drawn). A sanctuary that is there still fully restores on every visit.
- **Stronger monsters of levels 5–9:** `DungeonGenerator.mid_monster_points_per_level` 2.75 → 3.5 (a level-5 monster gets 14 points instead of 11, level 9 gets 28 instead of 22). Levels up to 4 and from 10 keep 2 per level.
- **How to play:** the sanctuary page adds "From level 5, only about 50% of dungeons have one." / "Desde el nivel 5, solo alrededor del 50% de las mazmorras tiene uno.", with both numbers read from the generator.
- **Tools:** `tools/playtest.gd` accepts `sanctuary_chance=<percent>`.

Not changed (owner decisions): sanctuary rule (DNG-43), Armor +2 per point (DNG-27), treasure XP 12, fight energy costs (Armor does not lower them), Heavy Attack / Aimed Strike / Arcane Spark stats (DNG-25, 38–40).

## Balance impact (playtest bot, 400 runs per build)

`tools/playtest.gd -- runs=40 games=10 seed=1 allocation=<a>`. Bands = completed at player levels 1 / 2–4 / 5–9 / 10+. All candidates (monster points 3.0–4.0 alone, extra monsters, sanctuary placement, sanctuary chance 0–50 % alone and combined) are in `docs/balance-tuning-2026-12-07.md`.

| Build | Rules | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Retreated | Out of energy | Died | Bands completed (%) |
|---|---|---|---|---|---|---|---|---|
| default | pre-DNG-43 | 3.0 / 6.6 / 11.1 / 20.7 | 18.5 | 82.5 % | 14.8 % | 1.3 % | 1.5 % | 40 / 85 / 85 / 87 |
| default | before | 2.3 / 5.8 / 10.1 / 18.9 | 19.2 | 96.3 % | 1.8 % | 1.3 % | 0.8 % | 91 / 97 / 99 / 95 |
| default | **after** | 2.2 / 5.5 / 9.8 / 19.7 | 18.8 | **84.3 %** | 12.5 % | 1.0 % | 2.3 % | 95 / 99 / **72** / 84 |
| balanced | before | 2.7 / 6.3 / 10.6 / 19.4 | 19.2 | 96.3 % | 1.3 % | 1.8 % | 0.8 % | 78 / 95 / 99 / 98 |
| balanced | **after** | 2.5 / 5.5 / 10.4 / 21.4 | 18.2 | **80.5 %** | 14.2 % | 1.0 % | 4.3 % | 88 / 95 / **61** / 85 |
| armored | pre-DNG-43 | 3.5 / 8.2 / 17.0 / — | 8.7 | 11.7 % | 60.8 % | 27.5 % | 0.0 % | 29 / 23 / 3 / — |
| armored | before | 2.5 / 5.7 / 10.3 / 25.9 | 13.2 | 50.7 % | 23.5 % | 25.5 % | 0.3 % | 84 / 86 / 49 / 28 |
| armored | **after** | 2.5 / 5.8 / 11.3 / 36.3 | 9.2 | **31.5 %** | 33.8 % | 34.0 % | 0.8 % | 84 / 76 / 13 / 13 |
| tank | pre-DNG-43 | 3.8 / 10.9 / 27.6 / — | 5.5 | 5.3 % | 51.8 % | 43.0 % | 0.0 % | 18 / 6 / 0 / — |
| tank | before | 2.7 / 6.9 / 16.0 / — | 6.4 | 26.8 % | 15.5 % | 57.5 % | 0.3 % | 78 / 50 / 8 / — |
| tank | **after** | 2.7 / 7.0 / 16.2 / — | 6.0 | **24.8 %** | 18.5 % | 56.8 % | 0.0 % | 74 / 53 / 3 / — |

Reading: levels 5–9 go from 99 % to 72 % (default) and 61 % (balanced), 66 % together; levels 1–4 are unchanged within noise. Level 10 after 19.7 runs (18.9 before, 20.7 before DNG-43). Deaths rise a little (default 0.8 → 2.3 %, balanced 0.8 → 4.3 %). Armor builds lose part of their DNG-43 gain but stay well above their pre-DNG-43 numbers (armored 31.5 % vs 11.7 %, tank 24.8 % vs 5.3 %). No stuck run and no game over in any of the 1,600 runs. Neither change alone gets there: with a sanctuary in every dungeon, monster points up to 4.0 leave levels 5–9 at 91–99 %, and with no sanctuary at all from level 5 they stay at 86 %.

## Capabilities

### Modified Capabilities
- `monster-progression-rules`: monsters of levels 5–9 get 3.5 points per level.
- `dungeon-exploration`: from player level 5 a dungeon has a sanctuary with a 50 % chance; the how-to-play page states it.

## Impact

`scripts/dungeon_generator.gd`, `scripts/tutorial.gd`, `localization/menu.en.po`, `localization/menu.es.po`, `tools/playtest.gd`. Tests: `verify_balance_tuning.gd`. Docs: `docs/balance-tuning-2026-12-07.md`, `docs/release-readiness.md`, `INDEX.md`. Saves: no format change; a dungeon already generated (resumed run) keeps its sanctuary.
