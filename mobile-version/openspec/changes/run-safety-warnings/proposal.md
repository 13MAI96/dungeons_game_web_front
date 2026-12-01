## Why

User test 2 on 2026-11-26 (a casual player, playing in Spanish) found three gaps in how the game warns about losing a run:

- The low-energy warning said "perdés 20 de XP de expedición", but she lost 24: XP earned after the warning is lost too (DNG-30).
- At 6/20 life there was no warning at all, unlike energy (DNG-31).
- She ran out of energy a few squares from the exit and lost the whole run. Nothing showed how far the exit was or that the energy was barely enough to get back (DNG-29).

## What Changes

- **DNG-30:** the low-energy warning says that **all** the run XP is lost, with its current amount: "If it reaches 0, the expedition ends and you lose all your run XP (now 20)." The variant without run XP says that any run XP earned from now on is lost.
- **DNG-31:** a one-time-per-run **low-life warning** when life drops to 30% of maximum or below (at least 1). It states the life left and the run XP at risk, and suggests Rest (only when it can be used now), a sanctuary or going back to Retreat.
- **DNG-29:** the **way back** is shown on the exploration screen: away from the entrance, the Retreat caption reads "Retreat at the green entrance: 6 steps · 7 energy". The steps are the shortest path over cells the player has seen and could walk (BFS in the new `scripts/dungeon_paths.gd`); the energy is the walk plus Retreat's own cost. The caption turns to a warning colour when the energy left is within 2 steps of that cost.
- **DNG-29:** a one-time **"Turn back now"** warning when the energy left is within that margin. It replaces the low-energy warning for the run (its message already states the energy and the run XP at risk).
- One action shows **at most one** of the three warnings (turn back > low life > low energy). Run results (completion, death, energy depletion) always win, and the fight victory result is shown first.
- New flags `turn_back_warned` and `low_life_warned` in the saved dungeon, read with a false default so older saves still load.
- New EN/ES strings: `LOW_LIFE_*`, `TURN_BACK_*`, `EXPLORE_RETURN_COST`, `EXPLORE_RETURN_COST_ONE_STEP`. Updated: `LOW_ENERGY_MESSAGE`, `LOW_ENERGY_MESSAGE_NO_EXPERIENCE`.

Rules are unchanged: costs, thresholds of depletion and experience handling stay as they are.

## Capabilities

### Modified Capabilities
- `dungeon-exploration`: return cost on the exploration screen, turn-back and low-life warnings, warning priority, run XP wording of the low-energy warning.

## Impact

`scripts/main.gd`, new `scripts/dungeon_paths.gd`, `localization/menu.en.po`, `localization/menu.es.po`, `tools/playtest_bot.gd` (dismisses every in-run warning), new `tests/verify_run_safety.gd`, and updates to `tests/verify_energy_warning.gd`, `tests/verify_fight_victory.gd`, `tests/verify_retreat_feedback.gd`, `tests/verify_localization.gd` and `tests/verify_stat_labels.gd`. No save-format version change: the flags live inside the saved dungeon.
