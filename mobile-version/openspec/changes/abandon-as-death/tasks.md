## 1. Death path
- [x] 1.1 `main._begin_death_exit(cause)`: the one death exit (apply_death_sequel, save or delete, notification, Defeat / Game over result), used by `_exit_dungeon_if_player_depleted` and `_abandon_expedition`
- [x] 1.2 `_abandon_expedition` cancels a running map walk and calls `_begin_death_exit(RESULT_ABANDONED_MESSAGE)`

## 2. Dialog and texts
- [x] 2.1 `_request_abandon_expedition`: normal or last-life message with `{experience}` / `{penalty}`, accept "Abandon"
- [x] 2.2 `_show_confirmation(..., options)` with `message_args` (formatted in `_refresh_confirmation_text`)
- [x] 2.3 EN/ES: `CONFIRM_ABANDON_MESSAGE`, `RESULT_ABANDONED_MESSAGE`, `TUTORIAL_RETREAT_BODY` updated; `CONFIRM_ABANDON_MESSAGE_LAST_LIFE`, `CONFIRM_ABANDON_ACCEPT` added (no duplicate msgids)

## 3. Verification
- [x] 3.1 `tests/verify_abandon_as_death.gd`: penalty and run XP lost, same state as a life-0 death, last life deletes the save (Game over), dialog warning EN/ES, blocked during a fight, app close still resumes
- [x] 3.2 `verify_release_fixes.gd`, `verify_stat_labels.gd`, `tools/playtest_bot.gd` updated; full suite passing; playtest (runs=20 games=5 seed=2) without stuck runs
- [ ] 3.3 `openspec validate abandon-as-death` and archive (OpenSpec CLI not installed on this machine, DNG-24)
- [ ] 3.4 Manual check on a phone (S23): back on the map, dialog text fits, Defeat result after abandoning
