## Why

The DNG-15 progression check (`docs/progression-check-2026-11-26.md`) and later user tests found four balance problems. The owner approved one change for each:

- **DNG-26:** level 1 is the slowest of the first ten levels (about 4.7 runs to level 2), so the first level-up, the one that teaches the loop, comes late.
- **DNG-27:** Armor is the weakest stat per point. One point does nothing until it crosses an even number, and an Armor-heavy (tank) build stalls around level 5 with many runs ending out of energy.
- **DNG-28:** player levels 5–9 are too easy (about 87–92 % of dungeons completed).
- **DNG-32:** a treasure gives only 5 run XP for a 45 % trap risk. A tester hit 3 traps in a row and said she would stop opening treasures. The trap message did not say what it cost.

## What Changes

- **Faster first level:** level 1 ends at 70 XP instead of 100. Later thresholds stay as they are (level 2 ends at 200, level 10 at 1000). Saves recompute the threshold when loaded, so an old level-1 save shows 70.
- **Armor +2 per point:** each Armor point gives +2 armor before a class is chosen (was +1). Class growth keeps the same proportion to the base: Mage 1 (half), Thief 2 (same), Knight 4 (double). The Knight's automatic armor increment uses the base growth, so it becomes +2 every 2 levels. Monster armor scaling stays at +1 per point, so the player's attacks are not blocked more often. Measured: this does not bring the pure tank build up to the balanced one (its runs end out of energy, which Armor cannot fix); design.md lists the alternatives for an owner decision.
- **Harder monster levels 5–9:** monsters of levels 5–9 get 2.75 random stat points per level above 1 instead of 2. Levels up to 4 and from 10 keep 2. The owner proposed 2.5; measured together with the other three changes it left levels 5–9 at about 80 % completed, so the rate was tuned to 2.75 (see design.md).
- **Treasures worth the risk:** the trap chance is unchanged (a d20 roll of 10 or more succeeds). A success now gives 12 run XP (was 5, about two monster kills) and restores 10 % of maximum energy. A level-scaled reward (10 + 2 × level) was measured first and dropped: it nearly doubled XP per run from level 10 (see design.md). The messages state the numbers: "Treasure! +12 run XP, +3 energy" and "It was a trap: −2 life" (Spanish: "¡Tesoro! +12 de XP de expedición, +3 de energía", "Era una trampa: −2 de vida"). The how-to-play page states the new reward.
- **Balance bot:** `tools/playtest_bot.gd` also reports blocked fight rounds (player's attack, monster's attack, both) and treasure traps, overall and per level band. `tools/playtest.gd` accepts `mid_monster_points=<rate>`.

Every value was measured with the balance bot before and after, one change at a time and all together. The numbers are in `docs/balance-tuning-2026-12-01.md` and summarized in design.md.

## Capabilities

### Modified Capabilities
- `player-progression-rules`: level 1 requires 70 XP; saved thresholds follow the current rule.
- `level-up-allocation`: each Armor point gives +2 armor.
- `player-classes`: class armor growth scales with the base growth (Mage 1, Thief 2, Knight 4).
- `monster-progression-rules`: monsters of levels 5–9 get 2.75 points per level.
- `combat-rules`: a treasure success gives 12 XP and some energy; the trap takes 2 life.
- `dungeon-exploration`: treasure results state their numbers in English and Spanish.

## Impact

`scripts/combat_rules.gd` (`FIRST_LEVEL_EXPERIENCE_THRESHOLD`, `EXPERIENCE_PER_LEVEL_THROUGH_TEN`, `STAT_GROWTH["armor"]`, `QUEST_REWARD_EXPERIENCE` 5 → 12, new `QUEST_REWARD_ENERGY_PERCENT`, new `sync_experience_threshold()`, `resolve_quest()` reports the amounts), `scripts/dungeon_generator.gd` (`MID_MONSTER_LEVEL_MIN/MAX`, `mid_monster_points_per_level`, `get_monster_scaling_points()`), `data/player_classes.json`, `scripts/main.gd` (treasure message, threshold sync on load), `scripts/tutorial.gd`, `localization/menu.en.po`, `localization/menu.es.po`, `tools/playtest.gd`, `tools/playtest_bot.gd`. Tests: new `tests/verify_balance_tuning.gd`; `verify_combat_rules.gd` and `verify_location_effects.gd` updated. No save-format change.
