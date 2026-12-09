## Why

DNG-46 (found while fixing the playtest bot, DNG-45). After a death, maximum life is `life − life_sequel_penalty` until the next level up (DNG-35), and every heal is capped there. The UI still drew the life bar as current / raw `life`: a fully healed hero read "6/10", a sanctuary that says "fully restored" left the bar at 60 %, and the low-life warning measured 30 % of the raw `life`, so it fired too early (3 of 6 life looked like 30 %).

## What Changes

- **One maximum:** `CombatRules.get_effective_max_life(player)` (was the private `_get_effective_max_life`) is the maximum life everywhere the game shows or reasons about it; new `CombatRules.get_life_penalty(player)` returns the active penalty (0 when none).
- **Life bars:** the life row of the hub, the exploration view and the fight panel uses the reduced maximum: a healed hero reads "6/6" with a full track. Monster bars are unchanged (monsters have no penalty).
- **Penalty hint:** while a penalty is active, a small line under the life row says how much is missing and when it comes back: "(max −4 until level up)" / "(máx. −4 hasta subir de nivel)" (`LIFE_PENALTY_HINT`). It wraps instead of being cut on the narrow hub and fight columns and disappears after the next level up.
- **Low-life warning:** compares current life against the reduced maximum.
- **Unchanged on purpose:** the Level Up rows keep the trained `life` stat as the maximum (they preview trained values; the level up that opens them clears the penalty anyway), and the save data keeps the raw `life` plus the penalty.

## Capabilities

### Modified Capabilities
- `new-game-view`: the hub life bar shows the maximum after the death penalty, with the penalty hint.
- `dungeon-exploration`: the exploration and fight life bars show the reduced maximum with the hint; the low-life warning uses the reduced maximum.

## Impact

`scripts/combat_rules.gd`, `scripts/main.gd`, `localization/menu.en.po`, `localization/menu.es.po`, `tools/playtest_bot.gd` (rename only). Tests: new `verify_life_penalty_display.gd`; `verify_location_effects.gd` and `verify_release_fixes.gd` use the public name. No rule, balance or save format change.
