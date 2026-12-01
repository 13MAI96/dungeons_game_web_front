## Why

User test 2 on 2026-11-26 (a casual player, playing in Spanish) showed two wording gaps (DNG-35):

- She did not know what reputation gives her. In code it gives nothing yet: completing a dungeon adds +1 per monster defeated in it, and filling the bar raises `reputation_level`, but nothing reads that level (no unlock, bonus or price).
- "Secuela permanente de vida" (life help, low-life warnings, death message) scared her, and it is not even accurate: dying takes 10 % of the current maximum life (rounded up, at least 1), the loss stacks over deaths, and it is **fully recovered on the next level up**. Only if maximum life reaches 0 is the save deleted.

## What Changes

- **Reputation help** says how it is earned, that it is never spent, that for now it gives nothing else, and "Coming soon: a use for your reputation level, in a future update" ("Próximamente: …"). No feature is promised beyond that.
- **Death penalty wording** states the real value and that it is temporary, everywhere:
  - Life help: "…you lose the run XP and 10% of your maximum life until you level up." The percentage comes from the new `CombatRules.DEATH_MAX_LIFE_PENALTY_PERCENT`.
  - Low-life warnings (`LOW_LIFE_MESSAGE`, `LOW_LIFE_MESSAGE_NO_EXPERIENCE`): "…and {penalty} maximum life until you level up", with the exact amount for the current maximum life.
  - Death message (`COMBAT_DEATH_SEQUEL`): "You lost {penalty} maximum life until you level up." with the amount just taken.
  - Spanish in voseo: "perdés … el 10% de tu vida máxima hasta que subas de nivel", "Perdiste {penalty} de vida máxima hasta que subas de nivel."
- New `CombatRules.get_death_life_penalty(player)`, used by `apply_death_sequel()` and by the warnings, so the text never drifts from the rule. It uses integer maths: the old `ceili(max_life * 0.10)` turned 30 max life into a loss of 4 (3.0000000000000004 rounded up); now it is 3.

## Capabilities

### Modified Capabilities
- `player-progression-rules`: the death penalty is defined by one constant, is described as lasting until the next level up, and is stated with its real value.
- `app-shell`: the reputation and life help texts.

## Impact

`scripts/combat_rules.gd`, `scripts/stat_help.gd`, `scripts/main.gd` (two format calls: low-life warning and death message), `localization/menu.en.po`, `localization/menu.es.po`, new `tests/verify_help_wording.gd`, updates to `tests/verify_run_safety.gd` and `tests/verify_dungeon_failure_exit.gd`. No save-format change.
