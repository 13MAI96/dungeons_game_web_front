# Balance tuning — 2026-12-07 (difficulty retune after unlimited sanctuaries)

Measurements behind the OpenSpec change `difficulty-retune`. Since `3130134` (DNG-43, owner rule, unchanged here) a sanctuary restores life, energy and mana to 100 % on every entry, with unlimited uses. With the playtest bot walking back to sanctuaries, the mixed builds completed about 96 % of their dungeons and levels 5–9 about 99 %. Owner: "we need to increase difficulty again". Target (DNG-28): about 70 % completed at player levels 5–9 for the default build, levels 1–4 still approachable, armored/tank not below their pre-DNG-43 numbers (11.7 % / 5.3 % completed), level 10 at about 20 runs, no stuck runs.

Method and noise as in `docs/balance-tuning-2026-12-02.md`: `tools/playtest.gd -- runs=40 games=10 seed=1 allocation=<a>` (400 runs per row). The level-5–9 band holds only 85–115 of the default build's 400 runs, so it moves by **±8–10 points** from noise alone; read it together with the balanced row.

## Final values

| Rule | Before | After |
|---|---|---|
| `DungeonGenerator.mid_monster_points_per_level` (monster levels 5–9) | 2.75 | **3.5** |
| Chance of a sanctuary in a dungeon, player levels 1–4 | 100 % | 100 % (unchanged) |
| Chance of a sanctuary in a dungeon, player level 5+ (`sanctuary_chance_percent`, from `SANCTUARY_CHANCE_FROM_LEVEL` = 5) | 100 % | **50 %** |

Unchanged: the sanctuary rule itself (100 %, unlimited, DNG-43), Armor +2 per point (DNG-27), treasure XP 12, fight energy costs (Armor does not lower them), all attack stats (DNG-25/38–40), monster counts, map sizes.

A level-5 monster now gets floor(4 × 3.5) = 14 random stat points (11 before), level 7 gets 21 (16), level 9 gets 28 (22). Levels up to 4 and from 10 keep 2 per level. When the chance is 100 % the generator draws no extra random number, so dungeons for levels 1–4 are generated exactly as before.

## 1. Candidates (default build unless stated)

"L1–4" and "L5–9" = completed share of runs played at those player levels. Bands = completed at levels 1 / 2–4 / 5–9 / 10+. `sanctuary 50 % L5+` = a dungeon for a player of level 5 or more has a sanctuary with that chance (levels 1–4 always). Monster points = `mid_monster_points_per_level`.

| Candidate | Build | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Retreated | Out of energy | Died | L1–4 | L5–9 | Bands | Stuck |
|---|---|---|---|---|---|---|---|---|---|---|---|
| baseline (HEAD `a0418db`) | default | 2.3 / 5.8 / 10.1 / 18.9 | 19.2 | 96.3 % | 1.8 % | 1.3 % | 0.8 % | 96 % | 99 % | 91 / 97 / 99 / 95 | 0 |
| monster points 3.0 | default | 2.3 / 5.5 / 9.9 / 18.6 | 19.6 | 96.8 % | 1.8 % | 0.3 % | 1.3 % | 96 % | 97 % | 91 / 97 / 97 / 97 | 0 |
| monster points 3.25 | default | 2.3 / 5.7 / 10.2 / 18.9 | 19.4 | 95.8 % | 2.0 % | 0.3 % | 2.0 % | 96 % | 99 % | 91 / 97 / 99 / 94 | 0 |
| monster points 3.5 | default | 2.2 / 5.3 / 9.7 / 18.9 | 19.1 | 94.5 % | 3.3 % | 0.8 % | 1.5 % | 96 % | 95 % | 100 / 95 / 95 / 94 | 0 |
| monster points 4.0 | default | 2.2 / 5.4 / 9.6 / 19.1 | 19.1 | 95.3 % | 2.0 % | 0.3 % | 2.5 % | 98 % | 91 % | 95 / 99 / 91 / 96 | 0 |
| +2 monsters at levels 5–9 | default | 2.4 / 5.6 / 9.9 / 17.1 | 20.0 | 96.5 % | 1.5 % | 0.8 % | 1.3 % | 96 % | 97 % | 92 / 97 / 97 / 96 | 0 |
| monster points 3.5 + 1 monster at levels 5–9 | default | 2.2 / 5.2 / 9.8 / 18.3 | 19.3 | 95.5 % | 1.5 % | 0.0 % | 3.0 % | 98 % | 93 % | 95 / 99 / 93 / 95 | 0 |
| sanctuary on the cell farthest from the entrance | default | 2.3 / 5.4 / 10.3 / 19.1 | 19.2 | 93.3 % | 5.3 % | 0.8 % | 0.8 % | 89 % | 100 % | 83 / 91 / 100 / 92 | 0 |
| sanctuary 50 % L5+ | default | 2.1 / 5.5 / 10.1 / 19.8 | 18.7 | 89.5 % | 7.5 % | 0.8 % | 2.3 % | 96 % | 84 % | 100 / 95 / 84 / 89 | 0 |
| sanctuary 25 % L5+ | default | 2.3 / 5.7 / 10.0 / 19.3 | 18.7 | 87.5 % | 9.5 % | 1.5 % | 1.5 % | 97 % | 86 % | 96 / 97 / 86 / 84 | 0 |
| no sanctuary L5+ | default | 2.2 / 5.3 / 9.6 / 18.7 | 18.9 | 82.0 % | 15.5 % | 1.5 % | 1.0 % | 98 % | 86 % | 100 / 97 / 86 / 73 | 0 |
| sanctuary 50 % L5+ & +2 monsters at 5–9 | default | 2.3 / 5.5 / 9.7 / 17.5 | 19.6 | 89.5 % | 8.5 % | 0.3 % | 1.8 % | 97 % | 83 % | 91 / 99 / 83 / 88 | 0 |
| sanctuary 50 % L5+ & points 3.25 | default | 2.2 / 5.6 / 9.9 / 19.5 | 18.7 | 86.0 % | 11.7 % | 0.5 % | 1.8 % | 96 % | 82 % | 91 / 97 / 82 / 83 | 0 |
| **sanctuary 50 % L5+ & points 3.5 (chosen)** | default | 2.2 / 5.5 / 9.8 / 19.7 | 18.8 | **84.3 %** | 12.5 % | 1.0 % | 2.3 % | **98 %** | **72 %** | 95 / 99 / 72 / 84 | 0 |
| sanctuary 50 % L5+ & points 3.75 | default | 2.5 / 6.0 / 10.2 / 21.5 | 18.2 | 80.8 % | 14.0 % | 1.0 % | 4.3 % | 95 % | 62 % | 88 / 97 / 62 / 84 | 0 |
| sanctuary 40 % L5+ & points 3.5 | default | 2.2 / 5.8 / 10.2 / 20.6 | 18.7 | 82.8 % | 13.8 % | 0.5 % | 3.0 % | 96 % | 69 % | 95 / 96 / 69 / 83 | 0 |
| sanctuary 25 % L5+ & points 3.5 | default | 2.3 / 5.4 / 9.9 / 21.4 | 18.0 | 77.8 % | 15.0 % | 1.5 % | 5.8 % | 97 % | 56 % | 100 / 96 / 56 / 81 | 0 |
| no sanctuary L5+ & points 3.25 | default | 2.2 / 5.3 / 9.8 / 20.4 | 18.3 | 76.2 % | 20.3 % | 0.8 % | 2.8 % | 97 % | 58 % | 100 / 96 / 58 / 76 | 0 |

Other builds, for the finalists:

| Candidate | Build | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Retreated | Out of energy | Died | L1–4 | L5–9 | Bands | Stuck |
|---|---|---|---|---|---|---|---|---|---|---|---|
| baseline | balanced | 2.7 / 6.3 / 10.6 / 19.4 | 19.2 | 96.3 % | 1.3 % | 1.8 % | 0.8 % | — | 99 % | 78 / 95 / 99 / 98 | 0 |
| monster points 3.0 | balanced | 2.5 / 5.9 / 10.2 / 19.6 | 19.1 | 94.3 % | 2.0 % | 1.0 % | 2.8 % | 94 % | 90 % | 84 / 97 / 90 / 96 | 0 |
| sanctuary 50 % L5+ | balanced | 2.8 / 5.9 / 10.7 / 19.6 | 19.0 | 89.0 % | 7.3 % | 1.3 % | 2.5 % | 93 % | 91 % | 82 / 97 / 91 / 86 | 0 |
| **chosen** | balanced | 2.5 / 5.5 / 10.4 / 21.4 | 18.2 | **80.5 %** | 14.2 % | 1.0 % | 4.3 % | 93 % | 61 % | 88 / 95 / 61 / 85 | 0 |
| sanctuary 50 % L5+ & points 3.75 | balanced | 2.4 / 5.8 / 10.4 / 21.6 | 18.4 | 80.8 % | 15.5 % | 1.0 % | 2.8 % | 89 % | 60 % | 79 / 92 / 60 / 89 | 0 |
| pre-DNG-43 (`76b77fa`) | armored | 3.5 / 8.2 / 17.0 / — | 8.7 | 11.7 % | 60.8 % | 27.5 % | 0.0 % | — | 3 % | 29 / 23 / 3 / — | 0 |
| baseline | armored | 2.5 / 5.7 / 10.3 / 25.9 | 13.2 | 50.7 % | 23.5 % | 25.5 % | 0.3 % | — | 49 % | 84 / 86 / 49 / 28 | 0 |
| monster points 3.0 | armored | 2.6 / 6.0 / 10.9 / 29.4 | 13.0 | 50.0 % | 21.5 % | 27.5 % | 0.8 % | 82 % | 42 % | 77 / 83 / 42 / 32 | **1** |
| sanctuary 50 % L5+ | armored | 2.6 / 6.1 / 11.3 / 29.5 | 12.0 | 41.8 % | 32.8 % | 25.3 % | 0.3 % | 82 % | 29 % | 85 / 82 / 29 / 20 | 0 |
| **chosen** | armored | 2.5 / 5.8 / 11.3 / 36.3 | 9.2 | **31.5 %** | 33.8 % | 34.0 % | 0.8 % | 78 % | 13 % | 84 / 76 / 13 / 13 | 0 |
| sanctuary 50 % L5+ & points 3.75 | armored | 2.9 / 6.6 / 11.7 / 36.3 | 9.4 | 33.3 % | 30.3 % | 36.0 % | 0.5 % | 76 % | 15 % | 69 / 78 / 15 / 27 | 0 |
| pre-DNG-43 (`76b77fa`) | tank | 3.8 / 10.9 / 27.6 / — | 5.5 | 5.3 % | 51.8 % | 43.0 % | 0.0 % | — | 0 % | 18 / 6 / 0 / — | 0 |
| baseline | tank | 2.7 / 6.9 / 16.0 / — | 6.4 | 26.8 % | 15.5 % | 57.5 % | 0.3 % | — | 8 % | 78 / 50 / 8 / — | 0 |
| monster points 3.0 | tank | 2.8 / 7.1 / 17.5 / — | 6.1 | 26.0 % | 12.8 % | 60.8 % | 0.5 % | 50 % | 7 % | 68 / 47 / 7 / — | 0 |
| sanctuary 50 % L5+ | tank | 2.6 / 6.8 / 15.9 / — | 6.3 | 25.0 % | 20.5 % | 54.5 % | 0.0 % | 57 % | 4 % | 81 / 52 / 4 / — | 0 |
| **chosen** | tank | 2.7 / 7.0 / 16.2 / — | 6.0 | **24.8 %** | 18.5 % | 56.8 % | 0.0 % | 57 % | 3 % | 74 / 53 / 3 / — | 0 |
| sanctuary 50 % L5+ & points 3.75 | tank | 2.6 / 7.1 / 17.4 / — | 6.1 | 24.5 % | 20.0 % | 55.5 % | 0.0 % | 51 % | 4 % | 73 / 47 / 4 / — | 0 |

Baseline and pre-DNG-43 rows for balanced, armored and tank are copied from `openspec/changes/sanctuary-full-restore/proposal.md` (same seed and settings; the runs are deterministic, the default baseline was re-run here and matched to the digit). "—" in L1–4 = not reported there.

## 2. Reading

- **Monster strength alone does almost nothing while every dungeon has a sanctuary.** From 2.75 to 4.0 points per level the default build still completes 91–99 % of its level-5–9 dungeons. With an unlimited full restore a few steps away, the bot just walks back between fights; only a single fight can stop it, so stronger monsters show up as deaths (L5–9 deaths 7 % at 4.0) instead of failed dungeons. More monsters per dungeon (+1, +2) do nothing either, for the same reason, and they speed up levelling (level 10 after 17 runs).
- **Moving the sanctuary away from the entrance hurts the wrong players:** levels 1–4 drop from 96 % to 89 % while levels 5–9 stay at 100 %.
- **Fewer sanctuaries alone is not enough:** even with no sanctuary at all from level 5 the band stays at 86 %; that is the pre-DNG-43 level (85 %, after DNG-39 made Heavy Attack useful).
- **Together they bite.** Without a refill in half of the dungeons, the stronger level-5–9 monsters wear the player down across a dungeon again: 50 % / 3.5 gives 72 % at levels 5–9 for the default build (balanced 61 %; the two builds together 66 % over 209 runs), deaths 2.3 % (0.8 % before; pre-DNG-43 1.5 %; balanced 4.3 %), level 10 after 19.7 runs (balanced 21.4). 3.75 or 25 % overshoot (56–62 %) and push deaths to 4–6 %; 40 % / 3.5 (69 %) is the same within noise, and 50 % is easier to explain ("about half").
- **Levels 1–4 untouched:** no rule changes there (98 % / 95 % / 99 % bands within noise of the baseline).
- **Level-10 pace:** 19.7 runs (18.9 now, 20.7 before DNG-43). Level after 40 runs 18.8 (19.2).
- **Armor builds stay viable** and above their pre-DNG-43 numbers: armored 31.5 % completed (11.7 % before DNG-43, 50.7 % after), tank 24.8 % (5.3 %, 26.8 %). Armored reaches level 10 after 36.3 runs (never before DNG-43, 25.9 after) and loses most of its DNG-43 gain at levels 5–9 (49 % → 13 %; 3 % before DNG-43). Out of energy: armored 34.0 % (25.5 %), tank 56.8 % (57.5 %); DNG-37 stays open.
- **No stuck runs and no game over** in the chosen rows. One candidate (points 3.0, armored) had one run stopped by the bot's action limit at level 14 (`action_limit@L14(12x9,9 monsters)`); it is a bot limit on a large map, not a soft-lock, and did not occur with the chosen values.

The final code (constants, no overrides) reproduced the "sanctuary 50 % L5+ & points 3.5" rows run for run.

## 3. Regression gate (`tests/verify_balance.gd`)

12 runs × 6 games, seed 11, default allocation; thresholds unchanged. It plays levels 1–4 almost only, so the retune does not move it. Passing in the full suite.

## 4. Player-visible texts

The how-to-play sanctuary page now states the new rule, with numbers from the constants (`DungeonGenerator.SANCTUARY_CHANCE_FROM_LEVEL`, `get_sanctuary_chance_percent()`):

| Language | Added sentence |
|---|---|
| English | From level 5, only about 50% of dungeons have one. |
| Spanish (voseo) | Desde el nivel 5, solo alrededor del 50% de las mazmorras tiene uno. |

Monster points are not shown anywhere in the game.

## 5. Notes and limits

- One bot personality. A real player may use sanctuaries less cleverly than the bot (which remembers the path), so real completion at levels 5–9 may be lower than 72 %.
- Side effect, larger than before: a level-9 monster (28 points) is now much stronger than a level-10 one (18), and players of levels 10–12 meet both. The L10+ band (84 %) shows no wall, but the gap is worth watching in play; smoothing it (for example a rate for levels 10+) was not measured.
- Both values are vars, so they can be tried without code changes: `tools/playtest.gd mid_monster_points=<rate> sanctuary_chance=<percent>`.

## Reproduce

```bash
G=~/.local/opt/godot/Godot_v4.7.2-stable_linux.x86_64
for a in default balanced armored tank; do
  $G --headless --path . -s res://tools/playtest.gd -- runs=40 games=10 seed=1 dir=user://rt_$a allocation=$a
done
# Candidates: mid_monster_points=3.0 sanctuary_chance=100 (baseline values: 2.75 and 100)
```

The "sanctuary on the farthest cell" and "extra monsters" candidates were measured with temporary generator switches that were removed afterwards.
