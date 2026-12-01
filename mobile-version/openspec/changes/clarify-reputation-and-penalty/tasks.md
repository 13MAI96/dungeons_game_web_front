## 1. Implementation
- [x] 1.1 `CombatRules.DEATH_MAX_LIFE_PENALTY_PERCENT` and `get_death_life_penalty()` (integer maths); `apply_death_sequel()` uses it
- [x] 1.2 `StatHelp` fills the life help percentage from the constant
- [x] 1.3 `main.gd` fills `{penalty}` in the low-life warning and the death message
- [x] 1.4 EN/ES strings: `STAT_LIFE_HELP`, `STAT_REPUTATION_HELP`, `LOW_LIFE_MESSAGE`, `LOW_LIFE_MESSAGE_NO_EXPERIENCE`, `COMBAT_DEATH_SEQUEL`; no "secuela" / "permanent life" left

## 2. Verification
- [x] 2.1 New `tests/verify_help_wording.gd`: penalty rule values, no retired wording, same keys and no duplicate msgids in both .po files, reputation "coming soon", life help and penalty messages show the rule value
- [x] 2.2 Updated `verify_run_safety` (low-life message) and `verify_dungeon_failure_exit` (death notice)
- [x] 2.3 Full suite (`tools/run_tests.sh`) passing
- [ ] 2.4 `openspec validate clarify-reputation-and-penalty` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.5 Manual check on a phone that the longer texts fit the help popup and warning dialog
