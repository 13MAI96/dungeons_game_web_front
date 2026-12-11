## Why

Armour builds almost never die but end many runs out of energy (playtest bot, 480 runs: `armored` 29.6 %, `tank` 68.5 %). Every fight round costs 1 energy whether anything lands or not, and a high armour makes many rounds end with nothing landing at all, so armour turns life into longer fights paid in energy. Owner decision on Vikunja task DNG-37: option (b), give energy back when armour fully blocks a monster's attack, with a cap per fight.

## What Changes

- **Armor block refund:** when the player's armour fully blocks a monster's attack, the player recovers 1 energy (`CombatRules.ARMOR_BLOCK_ENERGY_REFUND`), never above maximum energy, at most 3 times per fight (`CombatRules.ARMOR_BLOCK_REFUNDS_PER_FIGHT`).
- **What a full block is:** the monster's attack roll did not beat the player's armour check (`get_required_attack_roll()`, the rules' "miss", already logged as "bounced off your armor") and it was not a critical; it took no life. A dodge (the attack beat the armour and the player's dodge roll avoided it) is not an armour block, and neither is an attack that beat the armour and dealt damage.
- **Where:** the monster's reply in a fight round and the monster's attack after a failed flee.
- **Per fight:** the count lives on the monster (`armor_block_refunds`) and is cleared by `CombatRules.start_fight()` when the player steps on a monster or fights a fled monster again. Resuming a saved fight keeps the count. A refund of 0 (energy already full) does not use the cap.
- **Fight log:** after the blocked attack, "Armor blocked the hit: +1 energy." / "La armadura bloqueó el golpe: +1 de energía." (tag "Energy" / "Energía", no floating number). No line once the fight's refunds are used up.
- **Help:** the Armor stat help and the tutorial energy page explain the refund with the real numbers.

## Capabilities

### Modified Capabilities
- `combat-rules`: armour blocks refund energy, with a cap per fight.
- `monster-encounter`: the fight log reports the refund.

## Impact

`scripts/combat_rules.gd` (constants, `start_fight()`, `is_armor_block()`, `apply_armor_block_refund()`, `armor_energy_refund` in the `attack_monster()` and `attempt_flee()` results), `scripts/main.gd` (`start_fight()` on a new encounter), `scripts/combat_feedback.gd` (`OUTCOME_ENERGY_REFUND` entry), `scripts/stat_help.gd`, `scripts/tutorial.gd`, `tools/playtest_bot.gd` (reads the round past the refund line, counts `armor_refunds`), `localization/menu.en.po`, `localization/menu.es.po`. Tests: new `tests/verify_armor_energy_refund.gd`; `verify_first_run_tutorial.gd`, `verify_combat_feedback.gd`, `verify_monster_encounter_transition.gd`, `verify_attack_selection.gd` and `verify_dungeon_failure_exit.gd` updated. Save format: the monster dictionary in a saved run may carry `armor_block_refunds` (absent means 0).
