## Why

DNG-53: small UX gaps found in user tests: a tap-to-walk stopped silently on the green entrance, new heroes started expeditions with their 5 starting points unspent, fleeing left the player on the monster's cell with no hint, the tutorial had no way back and its Next button moved, the last-life warning only appeared inside a dungeon, wide XP numbers squeezed the hub, and a level up that cleared the death penalty left current life short (18/20).

## What Changes

- **a) Walk through the entrance:** `_map_walk_step_raised_event` no longer stops on the entrance; a walk ends there only when it is the tapped cell.
- **b) Unspent points:** Explore with unspent level points (reserve plus levels ready to convert, `get_unspent_level_points()`) asks "You have N unspent points. Spend them in Progression first?" with Spend (opens Progression) and Explore anyway (starts the run); back only closes. `_show_confirmation` gains `cancel_key` / `cancel_action` options (the Cancel button runs the action; system back never does).
- **c) After fleeing:** the feedback line says "You fled. Tap your square to fight again." and a tap on the player's own cell with a living monster starts that fight again (`_reengage_fled_monster`).
- **d) Tutorial:** Previous button (takes Skip's place after the first page; back still closes the tutorial). The card height is fitted to the tallest page for the current width and language, and the row always holds two equal buttons, so Next / Done do not move.
- **e) Last life in the hub:** a red line under the level, "Last life: one more death, or abandoning a dungeon, deletes this hero.", while `next_death_deletes_save()` is true.
- **f) Wide stat values:** a stat value shrinks its font (down to `STAT_VALUE_MIN_FONT_SIZE`, 10) to fit the fixed `STAT_VALUE_MIN_WIDTH` column, so "5000/5328" no longer widens the stats column or moves the portrait and buttons.
- **g) Level up refill:** `CombatRules._clear_life_sequel` raises current life by the maximum life regained, capped at the new maximum (18/18 with a 2 point penalty becomes 20/20).

## Capabilities

### Modified Capabilities
- `dungeon-exploration`: walk passes through the entrance; flee hint and re-engage by tapping the own cell.
- `new-game-view`: unspent points confirmation on Explore; last-life warning; stable stat value column.
- `game-settings`: tutorial Previous button and fixed card height.
- `player-progression-rules`: the level up that clears the death penalty refills the regained life.

## Impact

`scripts/main.gd`, `scripts/tutorial.gd`, `scripts/combat_rules.gd`, `localization/menu.en.po`, `localization/menu.es.po`. Tests: new `tests/verify_ux_gaps.gd`; `verify_map_tap_to_walk.gd` (entrance checks) and `verify_first_run_tutorial.gd` (Previous in the on-screen check) updated. No save format change.
