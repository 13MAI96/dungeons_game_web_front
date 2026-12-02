## Why

Balance work the owner asked for after the attack-selection change (DNG-25). This change ships DNG-39 only; DNG-37 was measured and its options rejected.

- **DNG-37:** Armor builds almost never die, but 28–45 % of their runs end out of energy. Every fight round costs 1 energy whether the attacks land or not, and Armor only lowers the damage taken, not the length of the fight (measured in `docs/balance-tuning-2026-12-01.md`, section 4). The owner offered two options: (b) refund 1 energy when armour blocks a monster hit, with a per-fight cap, or (c) let Armor lower the fight energy cost. Both were measured (`docs/balance-tuning-2026-12-02.md`, section 1) and, on 2026-12-02, **rejected by the owner**: tying fight energy to armour does not make sense to them. Nothing from DNG-37 is in this change; the ticket stays open for another idea (perhaps armour lowering walking energy).
- **DNG-39:** Heavy Attack (5 damage, 2 energy, 3 mana, level 5) is never picked by the playtest bot: with one Strength bonus for two energy it is always worse per energy than Strike, and the bot never spends the mana it keeps for two Rests. Arcane Spark (4 damage, 1 energy, 3 mana, level-10 Mage) competes with Rest for mana. Each should be the best choice in some matchups.

## What Changes

- **Armour piercing (DNG-39, data-driven):** new optional attack field `armor_piercing`: the defender's armour counts that many points less on the armour roll (never below 0). Like `accuracy_bonus` it only changes one roll, and it does nothing against an unarmoured defender. The attack button shows it as "−10 armor" / "−10 armadura".
- **Strength bonus multiplier (DNG-39, data-driven):** new optional attack field `strength_bonus_multiplier` (default 1): the Strength damage bonus is added that many times.
- **Heavy Attack:** **4 damage** (was 5), 2 energy, **0 mana** (was 3), `strength_bonus_multiplier` **2**, `armor_piercing` **10**. It deals twice Strike's damage minus 2 at every Strength, and is the best attack against armoured monsters (Giant Scorpion from level 7, Golem from level 10). A 5-damage version was measured first and made the game easier than wanted (see design.md).
- **Arcane Spark:** **2 damage** (was 4), 1 energy, **2 mana** (was 3), `armor_piercing` **10**. The Mage's one-energy armour breaker: best against Golems and Giant Scorpions at levels 10–13, and a Rest still pays for two and a half Sparks.
- **Tools:** `tools/attack_matchups.gd` compares every unlocked attack (`class=mage`, `<attack id>.<field>=<n>` overrides, share of the best mix per attack).

## Capabilities

### Modified Capabilities
- `attack-resolution-rules`: the armour roll subtracts the attack's armour piercing; damage multiplies the Strength bonus by the attack's multiplier.
- `player-abilities`: optional `armor_piercing` and `strength_bonus_multiplier`; new Heavy Attack and Arcane Spark values.
- `monster-encounter`: buttons show the piercing note.

## Impact

`data/player_abilities.json`, `scripts/combat_rules.gd`, `scripts/main.gd`, `scripts/attack_buttons.gd`, `localization/menu.*.po` (`ENCOUNTER_ATTACK_PIERCING` added), `tools/attack_matchups.gd`, new `tests/verify_armor_and_attacks.gd`, `tests/verify_attack_selection.gd`, `tests/verify_combat_rules.gd`, new `docs/balance-tuning-2026-12-02.md`. Saves: nothing new. `combat_feedback.gd` and `fight_log.gd` are unchanged.
