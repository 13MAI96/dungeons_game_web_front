## 1. Balance
- [x] 1.1 Baseline playtest (`tools/playtest.gd -- runs=80 games=6`, allocations default, tank, armored)
- [x] 1.2 Same playtest with the refund (cap 3); record the table in design.md
- [x] 1.3 Keep cap 3 (see design.md)

## 2. Implementation
- [x] 2.1 `CombatRules`: `ARMOR_BLOCK_ENERGY_REFUND`, `ARMOR_BLOCK_REFUNDS_PER_FIGHT`, `start_fight()`, `is_armor_block()`, `apply_armor_block_refund()`; `armor_energy_refund` in the `attack_monster()` and `attempt_flee()` results
- [x] 2.2 `main.gd`: `start_fight()` when stepping on a monster and when fighting a fled monster again
- [x] 2.3 `CombatFeedback`: refund log entry (`OUTCOME_ENERGY_REFUND`), no float
- [x] 2.4 Armor help and tutorial energy page; EN/ES strings (`COMBAT_OUTCOME_ENERGY_REFUND`, `COMBAT_LOG_ARMOR_ENERGY_REFUND`, `STAT_ARMOR_HELP`, `TUTORIAL_ENERGY_BODY`)
- [x] 2.5 Playtest bot reads the round past the refund line and counts `armor_refunds`

## 3. Verification
- [x] 3.1 `tests/verify_armor_energy_refund.gd`; `verify_first_run_tutorial.gd`, `verify_combat_feedback.gd`, `verify_monster_encounter_transition.gd`, `verify_attack_selection.gd`, `verify_dungeon_failure_exit.gd` updated; full suite passing
- [ ] 3.2 `openspec validate armor-block-energy-refund` and archive (OpenSpec CLI not installed on this machine, DNG-24)
- [ ] 3.3 Manual check on a phone (English and Spanish fight log line)
