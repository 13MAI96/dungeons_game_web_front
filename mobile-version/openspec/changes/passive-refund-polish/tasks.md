## 1. Implementation
- [x] 1.1 Fight panel: player armor bar with Shield Wall (`get_fight_player_stat_source()`), help names the bonus
- [x] 1.2 Mage card wording (EN/ES): "after each round you attack"
- [x] 1.3 Armor help split (`STAT_ARMOR_HELP` + `STAT_ARMOR_REFUND_HELP`), monster bar without the refund sentence (`StatHelp` help context)
- [x] 1.4 Refund folded into the blocked monster attack line (`COMBAT_LOG_MONSTER_BLOCKED_REFUND`), separate refund entry removed
- [x] 1.5 Playtest bot counts refunds from the blocked entry

## 2. Verification
- [x] 2.1 `tests/verify_passive_refund_polish.gd`; `verify_armor_energy_refund.gd`, `verify_combat_feedback.gd`, `verify_monster_encounter_transition.gd`, `verify_class_passives.gd` updated; full suite passing
- [ ] 2.2 `openspec validate passive-refund-polish` and archive after `armor-block-energy-refund` and `class-passives` (OpenSpec CLI not installed on this machine)
- [ ] 2.3 Manual check on a phone (Knight fight armor, refund line in English and Spanish)
