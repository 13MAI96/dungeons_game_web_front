## 1. Implementation
- [x] 1.1 EN/ES `COMBAT_LOG_MONSTER_HIT` and `COMBAT_LOG_MONSTER_CRITICAL`: attack and damage first, monster last
- [x] 1.2 EN/ES `COMBAT_LOG_MONSTER_DODGED`, `COMBAT_LOG_MONSTER_BLOCKED`, `COMBAT_LOG_PLAYER_DODGED`, `COMBAT_LOG_PLAYER_BLOCKED` start with the attack
- [x] 1.3 Spanish without gender agreement to attack or monster names (no articles before names, no agreeing participles or pronouns)
- [x] 1.4 Doc comments in `combat_feedback.gd`, `fight_log.gd` and `main.gd` updated to the new line order

## 2. Verification
- [x] 2.1 `tests/verify_game_over_and_log_wording.gd` (EN and ES): exact monster hit, critical, dodged and blocked lines and player dodged and blocked lines; on a 1080x2220 phone with the longest monster name, every monster attack's name and damage stay visible in the one-line log (and some Spanish line is long enough to be cut)
- [x] 2.2 Expected log lines updated in `verify_combat_feedback`, `verify_attack_selection`, `verify_monster_encounter_transition`
- [x] 2.3 Same keys in both .po files, no duplicate msgid (`verify_help_wording`, `verify_localization`)
- [x] 2.4 Full suite (`tools/run_tests.sh`) passing
- [ ] 2.5 `openspec validate monster-log-wording` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.6 Manual check on the S23 that monster hit lines show the damage
