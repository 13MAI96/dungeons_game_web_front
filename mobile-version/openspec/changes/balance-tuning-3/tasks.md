## 1. DNG-37: Armor builds run out of energy (rejected)
- [x] 1.1 Measure option (b) (refund 1 energy when armour blocks a monster hit, cap 2 per fight) and option (c) (armour makes fight rounds cheaper) with `tools/playtest.gd`, 400 runs, allocations tank, armored, balanced, default
- [x] 1.2 Owner review (2026-12-02): both options rejected (fight energy tied to armour does not make sense to the owner); the armor guard (c) that had been implemented was removed. DNG-37 stays open for another idea (perhaps walking energy)

## 2. DNG-39: Heavy Attack and Arcane Spark
- [x] 2.1 `armor_piercing` and `strength_bonus_multiplier` fields in `CombatRules` (`get_required_attack_roll(attacker, defender, attack)`, `get_attack_damage()`, outcome odds)
- [x] 2.2 `data/player_abilities.json` and `FALLBACK_PLAYER_ABILITIES`: Heavy Attack 4 / 2 energy / 0 mana / ×2 Strength / pierce 10; Arcane Spark 2 / 1 energy / 2 mana / pierce 10
- [x] 2.3 Attack buttons show "−10 armor" / "−10 armadura" (`ENCOUNTER_ATTACK_PIERCING`)
- [x] 2.4 `tools/attack_matchups.gd`: all unlocked attacks, `class=`, field overrides, mix share

## 3. Verification
- [x] 3.1 New `tests/verify_armor_and_attacks.gd`: attack data, piercing rule, Heavy Attack damage scaling, matchup niches (default build and Mage), buttons fit half a phone width (EN/ES)
- [x] 3.2 `tests/verify_attack_selection.gd` and `tests/verify_combat_rules.gd` updated to the new Heavy Attack / Arcane Spark costs
- [x] 3.3 `tests/verify_balance.gd` passes with its current thresholds
- [x] 3.4 Full suite (`tools/run_tests.sh`) passing
- [x] 3.5 Before/after numbers in `docs/balance-tuning-2026-12-02.md`
- [ ] 3.6 `openspec validate balance-tuning-3` and archive (OpenSpec CLI not installed on this machine)
- [ ] 3.7 Manual check on a phone (piercing note on Heavy Attack / Arcane Spark)
