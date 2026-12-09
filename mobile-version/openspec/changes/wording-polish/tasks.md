## 1. Implementation
- [x] 1.1 Fight log entries wrap to at most two lines inside a fixed-height log; oldest hidden when they do not fit (DNG-49)
- [x] 1.2 Log sentences name the attacker ("Your"/"Tu", "{monster}'s"/"de {monster}"), entries carry `source`, per-side sentence colour (DNG-49)
- [x] 1.3 Spanish hit tag "Impacto" (DNG-49)
- [x] 1.4 Singular "Te queda 1 de vida/energía." opening sentence for the warnings (DNG-52)
- [x] 1.5 Full stops on the depletion lines; "room"/"sala" on the unreachable tap; hub dialog "Back to the main menu?" (DNG-52)
- [x] 1.6 Endonyms on the language buttons; Rest result without zero parts; Collect Treasure energy cost (DNG-52)
- [x] 1.7 Completion result explains run XP + completion bonus; tutorial and Monsters left help mention it (DNG-52)

## 2. Verification
- [x] 2.1 New `tests/verify_wording_polish.gd` (EN and ES) covers every item above
- [x] 2.2 `verify_ui_polish` and `verify_game_over_and_log_wording` check full (wrapped) lines instead of the ellipsis
- [x] 2.3 Same keys in both .po files, no duplicate msgid
- [x] 2.4 Full suite (`tools/run_tests.sh`) passing
- [ ] 2.5 Manual check on the S23 that two-line Spanish log entries read well and the Fight button does not move
