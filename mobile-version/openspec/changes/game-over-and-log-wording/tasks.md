## 1. Implementation
- [x] 1.1 EN/ES `COMBAT_SAVE_DELETED` states the cause (maximum life reached 0, the hero is lost)
- [x] 1.2 `main.next_death_deletes_save()` (dry run of `CombatRules.apply_death_sequel()` on a copy) and `LOW_LIFE_MESSAGE_LAST_LIFE` in the low-life warning when it is true
- [x] 1.3 EN/ES `COMBAT_LOG_PLAYER_HIT` and `COMBAT_LOG_PLAYER_CRITICAL` name the attack, with attack and damage before the monster
- [x] 1.4 Doc comments in `combat_feedback.gd` and `fight_log.gd` updated to the new line order

## 2. Verification
- [x] 2.1 New `tests/verify_game_over_and_log_wording.gd` (EN and ES): game-over notice and result state the cause and the save is gone; the last-life phrase appears exactly when the rule deletes the save (maximum life 1 to 10); hit and critical lines name the attack; on a 1080x2220 phone with the longest monster name, every player attack's name and damage stay visible in the one-line log
- [x] 2.2 Expected log lines updated in `verify_combat_feedback`, `verify_attack_selection`, `verify_monster_encounter_transition`
- [x] 2.3 Same keys in both .po files, no duplicate msgid (`verify_help_wording`, `verify_localization`)
- [x] 2.4 Full suite (`tools/run_tests.sh`) passing
- [ ] 2.5 `openspec validate game-over-and-log-wording` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.6 Manual check on a phone that the longer game-over text and last-life warning fit their dialogs
